#!/usr/bin/env python3
"""Send one DM to each person who comments on your reel, through Instagram's official API.

    python insta_dm.py check             test the token and find the reel
    python insta_dm.py run               test mode: show who would get the DM
    python insta_dm.py run --send        send for real
    python insta_dm.py run --send --every 5    keep checking every 5 minutes
    python insta_dm.py refresh-token     renew the token

Needs only Python 3.9+. See README.md for the setup.
"""
import argparse
import contextlib
import json
import re
import shutil
import sqlite3
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timedelta, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
PRIVATE = HERE / "private"
HOST = "https://graph.instagram.com"
# Instagram allows 7 days; stop a little early so a slow run cannot cross the line.
REPLY_WINDOW = timedelta(days=7) - timedelta(minutes=10)
MAX_MESSAGE_BYTES = 1000
MIN_GAP_SECONDS = 5  # Instagram's limit is 750 private replies an hour
# Errors about one comment (deleted, already answered, too old). Others stop the run.
COMMENT_ERROR_CODES = {10, 100}
MAX_FAILURES_IN_A_ROW = 3


class Stop(Exception):
    """A problem the user has to fix. Shown without a traceback."""


class ApiError(Exception):
    """Instagram answered and refused the request."""

    def __init__(self, status, error):
        self.status = status
        self.code = error.get("code")
        super().__init__(f"{error.get('message', 'no details')} "
                         f"(HTTP {status}, code {self.code}, subcode {error.get('error_subcode')})")


class NoAnswer(Exception):
    """No clear answer, so a message may or may not have gone out."""


class Api:
    def __init__(self, token, version):
        self.token = token
        self.base = f"{HOST}/{version}"

    def call(self, path, params=None, body=None, base=None):
        url = f"{base or self.base}/{path}"
        if params:
            url += "?" + urllib.parse.urlencode(params)
        request = urllib.request.Request(
            url,
            data=None if body is None else json.dumps(body).encode(),
            headers={"Authorization": f"Bearer {self.token}", "Content-Type": "application/json"},
        )
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return json.loads(response.read())
        except urllib.error.HTTPError as e:
            try:
                error = json.loads(e.read())["error"]
                if not isinstance(error, dict):
                    raise ValueError
            except (ValueError, KeyError, TypeError, OSError):
                error = None
            if error is None or e.code >= 500:
                raise NoAnswer(f"HTTP {e.code} from Instagram") from None
            raise ApiError(e.code, error) from None
        except (OSError, ValueError) as e:
            raise NoAnswer(f"could not reach Instagram: {type(e).__name__}") from None

    def pages(self, path, params):
        params = dict(params)
        while True:
            page = self.call(path, params)
            yield from page.get("data", [])
            paging = page.get("paging", {})
            after = paging.get("cursors", {}).get("after")
            if not paging.get("next") or not after or after == params.get("after"):
                return
            params["after"] = after


class Record:
    """Who has been messaged. Claimed before sending, so nobody is messaged twice."""

    def __init__(self, path):
        self.db = sqlite3.connect(path, isolation_level=None, timeout=30)
        self.db.execute("CREATE TABLE IF NOT EXISTS people (reel TEXT, person TEXT, comment TEXT,"
                        " status TEXT, at TEXT, PRIMARY KEY (reel, person))")
        self.db.execute("CREATE TABLE IF NOT EXISTS failed (comment TEXT PRIMARY KEY, reason TEXT)")

    def close(self):
        self.db.close()

    def handled(self, reel, person):
        return self.db.execute("SELECT 1 FROM people WHERE reel=? AND person=?",
                               (reel, person)).fetchone() is not None

    def has_failed(self, comment):
        return self.db.execute("SELECT 1 FROM failed WHERE comment=?", (comment,)).fetchone() is not None

    def claim(self, reel, person, comment):
        return self.db.execute("INSERT OR IGNORE INTO people VALUES (?,?,?,'unconfirmed',?)",
                               (reel, person, comment, datetime.now(timezone.utc).isoformat())).rowcount == 1

    def sent(self, reel, person):
        self.db.execute("UPDATE people SET status='sent' WHERE reel=? AND person=?", (reel, person))

    def release(self, reel, person):
        self.db.execute("DELETE FROM people WHERE reel=? AND person=?", (reel, person))

    def fail(self, comment, reason):
        self.db.execute("INSERT OR REPLACE INTO failed VALUES (?,?)", (comment, reason))

    def forget_failures(self):
        self.db.execute("DELETE FROM failed")


def shortcode(url):
    match = re.search(r"instagram\.com/(?:[^/?#]+/)?(?:reels?|p|tv)/([\w-]+)", url or "")
    return match.group(1) if match else None


def load_config():
    path = PRIVATE / "config.json"
    if not path.exists():
        PRIVATE.mkdir(exist_ok=True)
        shutil.copy(HERE / "config.example.json", path)
        raise Stop(f"I created {path}\nFill in your reel link and message there, then run this again.")
    try:
        config = json.loads(path.read_text(encoding="utf-8-sig"))
    except ValueError as e:
        raise Stop(f"{path} is not valid JSON: {e}")
    code = shortcode(config.get("reel_url"))
    if not code or "PASTE_YOUR_REEL" in config["reel_url"]:
        raise Stop(f"Put your reel link in reel_url in {path}")
    message = config.get("message", "").strip()
    if not message or "WRITE YOUR DM" in message:
        raise Stop(f"Write your DM in message in {path}")
    size = len(message.encode())
    if size > MAX_MESSAGE_BYTES:
        raise Stop(f"Your DM is {size} bytes and Instagram allows {MAX_MESSAGE_BYTES}. "
                   "Hindi and Marathi letters take 3 bytes each. Please shorten it.")
    config["message"] = message
    config["shortcode"] = code
    return config


def load_token():
    path = PRIVATE / "token.txt"
    token = path.read_text(encoding="utf-8-sig").strip() if path.exists() else ""
    if not token:
        raise Stop(f"Save your Instagram access token in {path}")
    return token


def find_reel(api, code):
    for media in api.pages("me/media", {"fields": "id,permalink", "limit": 100}):
        if shortcode(media.get("permalink")) == code:
            return media["id"]
    raise Stop("That reel is not on the account this token belongs to. Check the link and the account.")


def waiting(comments, config, me, record, reel, now):
    """Return (comments to answer, reasons others were skipped). One comment per person."""
    skip = {name.lower().lstrip("@") for name in config.get("skip_usernames", [])} | {me.lower()}
    keyword = config.get("keyword", "").strip()
    pattern = re.compile(rf"(?<!\w){re.escape(keyword)}(?!\w)", re.IGNORECASE) if keyword else None
    chosen, skipped = {}, {}
    for comment in comments:
        sender = comment.get("from") or {}
        name = comment.get("username") or sender.get("username")
        posted = datetime.strptime(comment["timestamp"], "%Y-%m-%dT%H:%M:%S%z")
        reason = None
        if not name:
            reason = "Instagram did not say who wrote it"
        elif name.lower() in skip:
            reason = "you, or on your skip list"
        elif record.handled(reel, name.lower()):
            reason = "already messaged"
        elif now - posted > REPLY_WINDOW:
            reason = "older than 7 days"
        elif pattern and not pattern.search(comment.get("text", "")):
            reason = "no keyword"
        elif record.has_failed(comment["id"]):
            reason = "failed before (use --retry-failed)"
        elif name.lower() in chosen:
            reason = "another comment by the same person"
        if reason:
            skipped[reason] = skipped.get(reason, 0) + 1
        else:
            chosen[name.lower()] = {"id": comment["id"], "name": name, "posted": posted}
    # Oldest first: those run out of time soonest.
    return sorted(chosen.values(), key=lambda c: c["posted"]), skipped


def run_once(api, config, record, me, reel, send):
    comments = list(api.pages(f"{reel}/comments",
                              {"fields": "id,text,timestamp,username,from", "limit": 50}))
    people, skipped = waiting(comments, config, me["username"], record, reel, datetime.now(timezone.utc))
    print(f"\n{datetime.now():%d %b %H:%M}  {len(comments)} comments, {len(people)} people to message")
    for reason, count in skipped.items():
        print(f"  skipped {count}: {reason}")
    limit = int(config.get("max_messages_per_check", 50))
    if len(people) > limit:
        print(f"  doing {limit} now, the rest next time")
    if not send:
        for person in people[:limit]:
            print(f"  would message @{person['name']}")
        print(f"\nThe DM:\n{config['message']}\n\nTEST MODE: nothing was sent. Add --send to send.")
        return
    gap = max(MIN_GAP_SECONDS, float(config.get("seconds_between_messages", 6)))
    sent = failures = 0
    for index, person in enumerate(people[:limit]):
        if index:
            time.sleep(gap)
        key = person["name"].lower()
        if not record.claim(reel, key, person["id"]):
            continue
        try:
            api.call(f"{me['user_id']}/messages",
                     body={"recipient": {"comment_id": person["id"]}, "message": {"text": config["message"]}})
        except NoAnswer as e:
            # Stays claimed: a missed DM is better than a double one.
            print(f"  @{person['name']}: not confirmed, will not retry ({e})")
            failures += 1
        except ApiError as e:
            record.release(reel, key)
            if e.code not in COMMENT_ERROR_CODES:
                raise
            record.fail(person["id"], str(e))
            print(f"  @{person['name']}: failed, {e}")
            failures += 1
        else:
            record.sent(reel, key)
            sent += 1
            failures = 0
            print(f"  @{person['name']}: sent")
            public_reply(api, config, person)
        if failures >= MAX_FAILURES_IN_A_ROW:
            raise Stop(f"Stopped after {failures} failures in a row. Fix the cause shown above first.")
    print(f"  {sent} sent")


def public_reply(api, config, person):
    text = config.get("public_reply", "").strip()
    if not text:
        return
    try:
        api.call(f"{person['id']}/replies", body={"message": text})
    except (ApiError, NoAnswer) as e:
        print(f"    DM sent, but the public reply failed: {e}")


def refresh_token():
    token = load_token()
    answer = Api(token, "").call(
        "refresh_access_token", {"grant_type": "ig_refresh_token", "access_token": token}, base=HOST)
    new = PRIVATE / "token.new"
    new.write_text(answer["access_token"], encoding="utf-8")
    new.replace(PRIVATE / "token.txt")
    print(f"Token renewed for {int(answer['expires_in']) // 86400} days.")


def main(argv=None):
    parser = argparse.ArgumentParser(description="DM the people who comment on your reel.")
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("check", help="test the token and find the reel")
    commands.add_parser("refresh-token", help="renew the token")
    run = commands.add_parser("run", help="test mode unless --send is given")
    run.add_argument("--send", action="store_true", help="really send the messages")
    run.add_argument("--every", type=float, metavar="MINUTES", help="keep checking")
    run.add_argument("--retry-failed", action="store_true", help="try failed comments again")
    args = parser.parse_args(argv)
    if getattr(args, "every", None) is not None and not args.every >= 1:
        parser.error("--every must be 1 minute or more")

    if args.command == "refresh-token":
        return refresh_token()
    config = load_config()
    api = Api(load_token(), config.get("api_version", "v23.0"))
    me = api.call("me", {"fields": "user_id,username"})
    reel = find_reel(api, config["shortcode"])
    print(f"Connected as @{me['username']}. Reel found.")
    if args.command == "check":
        return
    with contextlib.closing(Record(PRIVATE / "sent.db")) as record:
        if args.retry_failed:
            record.forget_failures()
        while True:
            try:
                run_once(api, config, record, me, reel, args.send)
            except NoAnswer as e:
                if not args.every:
                    raise
                print(f"  {e}. Trying again at the next check.")
            if not args.every:
                return
            time.sleep(args.every * 60)


if __name__ == "__main__":
    sys.stdout.reconfigure(errors="replace", line_buffering=True)
    try:
        main()
    except (Stop, ApiError, NoAnswer) as e:
        sys.exit(f"\nStopped: {e}")
    except KeyboardInterrupt:
        sys.exit("\nStopped by you.")
