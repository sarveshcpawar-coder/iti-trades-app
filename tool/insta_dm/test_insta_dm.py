"""Runs the tool against a fake Instagram on this machine: python -m unittest -v"""
import contextlib
import io
import json
import tempfile
import threading
import unittest
from datetime import datetime, timedelta, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from unittest import mock
from urllib.parse import parse_qs, urlparse

import insta_dm


def comment(id, name, text="nice", days=1):
    at = datetime.now(timezone.utc) - timedelta(days=days)
    return {"id": id, "username": name, "text": text, "timestamp": at.strftime("%Y-%m-%dT%H:%M:%S+0000")}


class FakeInstagram(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def answer(self, body, status=200):
        self.send_response(status)
        self.end_headers()
        self.wfile.write(json.dumps(body).encode())

    def do_GET(self):
        url = urlparse(self.path)
        query = parse_qs(url.query)
        if url.path == "/refresh_access_token":
            return self.answer({"access_token": "NEW", "expires_in": 5184000})
        if self.headers["Authorization"] != "Bearer TOKEN":
            return self.answer({"error": {"code": 190, "message": "bad token"}}, 400)
        if url.path.endswith("/me"):
            return self.answer({"user_id": "1", "username": "owner"})
        if url.path.endswith("/me/media"):
            return self.answer({"data": [{"id": "R", "permalink": "https://www.instagram.com/reel/AbC-1/"}]})
        start = int(query.get("after", ["0"])[0])  # two comments a page
        page = {"data": self.server.comments[start:start + 2], "paging": {"cursors": {"after": str(start + 2)}}}
        if start + 2 < len(self.server.comments):
            page["paging"]["next"] = "more"
        self.answer(page)

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        self.server.posts.append((self.path, body))
        status, error = self.server.errors.get(body.get("recipient", {}).get("comment_id"), (200, None))
        self.answer({"error": error} if error else {"id": "ok"}, status)


class InstaDmTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.private = Path(folder.name)
        self.server = ThreadingHTTPServer(("127.0.0.1", 0), FakeInstagram)
        self.server.comments, self.server.posts, self.server.errors = [], [], {}
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)
        self.sleep = mock.Mock()
        for name, value in {"PRIVATE": self.private, "HOST": f"http://127.0.0.1:{self.server.server_port}"}.items():
            patch = mock.patch.object(insta_dm, name, value)
            patch.start()
            self.addCleanup(patch.stop)
        patch = mock.patch.object(insta_dm.time, "sleep", self.sleep)
        patch.start()
        self.addCleanup(patch.stop)
        (self.private / "token.txt").write_text("TOKEN\n")
        self.config()

    def config(self, **changes):
        settings = {"reel_url": "https://www.instagram.com/reel/AbC-1/?igsh=x", "message": "नमस्ते", **changes}
        (self.private / "config.json").write_text(json.dumps(settings), encoding="utf-8")

    def run_tool(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            insta_dm.main(list(args))
        return out.getvalue()

    def messaged(self):
        return [b["recipient"]["comment_id"] for p, b in self.server.posts if p.endswith("/1/messages")]

    def test_test_mode_sends_nothing(self):
        self.server.comments = [comment("a", "asha")]
        self.assertIn("would message @asha", self.run_tool("run"))
        self.assertEqual(self.server.posts, [])
        self.run_tool("run", "--send")
        self.assertEqual(self.messaged(), ["a"])

    def test_one_dm_per_person_across_pages_and_runs(self):
        self.server.comments = [comment("a", "asha", days=1), comment("b", "ravi", days=3),
                                comment("c", "Asha", days=2), comment("o", "owner"), comment("old", "late", days=8)]
        self.run_tool("run", "--send")
        self.assertEqual(self.messaged(), ["b", "a"])
        self.assertEqual(self.server.posts[0][1]["message"], {"text": "नमस्ते"})
        self.server.comments.append(comment("d", "asha", days=0))
        self.run_tool("run", "--send")
        self.assertEqual(self.messaged(), ["b", "a"])
        self.assertGreaterEqual(self.sleep.call_args[0][0], insta_dm.MIN_GAP_SECONDS)

    def test_keyword_skip_list_limit_and_public_reply(self):
        self.config(keyword="info", skip_usernames=["@friend"], max_messages_per_check=1, public_reply="Sent!")
        self.server.comments = [comment("a", "asha", "INFO please"), comment("b", "ravi", "information"),
                                comment("c", "friend", "info"), comment("d", "mina", "info", days=2)]
        self.run_tool("run", "--send")
        self.assertEqual(self.messaged(), ["d"])
        self.assertEqual(self.server.posts[1], ("/v23.0/d/replies", {"message": "Sent!"}))

    def test_unclear_answer_is_never_retried(self):
        self.server.comments = [comment("a", "asha")]
        self.server.errors = {"a": (500, {"code": 1, "message": "oops"})}
        self.run_tool("run", "--send")
        self.server.errors = {}
        self.run_tool("run", "--send", "--retry-failed")
        self.assertEqual(self.messaged(), ["a"])

    def test_refused_comment_does_not_block_others_and_can_be_retried(self):
        self.server.comments = [comment("a", "asha", days=2), comment("b", "ravi")]
        self.server.errors = {"a": (400, {"code": 100, "message": "gone"})}
        self.run_tool("run", "--send")
        self.run_tool("run", "--send")
        self.assertEqual(self.messaged(), ["a", "b"])
        self.server.errors = {}
        self.run_tool("run", "--send", "--retry-failed")
        self.assertEqual(self.messaged(), ["a", "b", "a"])

    def test_rate_limit_stops_and_person_is_kept_for_later(self):
        self.server.comments = [comment("a", "asha", days=2), comment("b", "ravi")]
        self.server.errors = {"a": (400, {"code": 613, "message": "slow down"})}
        with self.assertRaises(insta_dm.ApiError):
            self.run_tool("run", "--send")
        self.assertEqual(self.messaged(), ["a"])
        self.server.errors = {}
        self.run_tool("run", "--send")
        self.assertEqual(self.messaged(), ["a", "a", "b"])

    def test_stops_after_failures_in_a_row(self):
        self.server.comments = [comment(str(n), f"user{n}") for n in range(6)]
        self.server.errors = {str(n): (400, {"code": 10, "message": "no"}) for n in range(6)}
        with self.assertRaises(insta_dm.Stop):
            self.run_tool("run", "--send")
        self.assertEqual(len(self.messaged()), 3)

    def test_setup_mistakes_are_explained(self):
        for bad in ({"message": "WRITE YOUR DM HERE"}, {"message": "न" * 334}, {"reel_url": "hello"},
                    {"reel_url": "https://www.instagram.com/reel/Other/"}):
            self.config(**bad)
            with self.subTest(bad), self.assertRaises(insta_dm.Stop):
                self.run_tool("check")
        (self.private / "config.json").unlink()
        with self.assertRaises(insta_dm.Stop):
            self.run_tool("check")
        self.assertTrue((self.private / "config.json").exists())

    def test_refresh_token(self):
        self.assertIn("60 days", self.run_tool("refresh-token"))
        self.assertEqual((self.private / "token.txt").read_text(), "NEW")


if __name__ == "__main__":
    unittest.main()
