"""Makes the files in online/, which the app downloads when they are needed.

    python3 tool/build_online.py

Run it after any change in assets/content or assets/tests, and commit both.
Phones get the change when it is on the main branch; no app update is needed.
With --check nothing is written: it fails if this was forgotten.

- online/<page>.html: one lesson or lab page with its scripts and styles
  inside, so that a phone needs one download.
- online/tests-<trade>.json: a question file with its pictures inside.
- online/tests-employability.json: the employability questions of all trades.
- online/index.json: what there is, with a fingerprint of each file. Phones
  read it first and download only what changed. `latest_build` is kept as it
  is: set it by hand to the build number that is public on Google Play, and
  older apps then ask to be updated.
"""

import base64
import hashlib
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
CONTENT, TESTS = ROOT / "assets/content", ROOT / "assets/tests"
OUT = ROOT / "online"


def page(path):
    html = path.read_text("utf-8")
    html = re.sub(
        r'<link rel="stylesheet" href="(\w+\.css)">',
        lambda m: f"<style>\n{(CONTENT / m[1]).read_text('utf-8')}</style>",
        html,
    )

    def script(m):
        js = (CONTENT / m[1]).read_text("utf-8")
        assert "</script" not in js, m[1]
        return f"<script>\n{js}</script>"

    html = re.sub(r'<script src="(\w+\.js)"></script>', script, html)
    assert 'src="anim' not in html and 'src="lessons' not in html, path
    return html


def plain(s):
    return re.sub(r"[\W_]+", "", s.lower(), flags=re.ASCII)


def with_pictures(bank):
    names = {
        n
        for q in bank["questions"]
        for n in [q.get("image"), *q.get("option_images", [])]
        if n
    }
    bank["pictures"] = {
        n: base64.b64encode((TESTS / f"img/{n}.png").read_bytes()).decode()
        for n in sorted(names)
    }
    return bank


def dump(j):
    return json.dumps(j, ensure_ascii=False, separators=(",", ":"))


def main():
    files = {p.stem: (page(p), {}) for p in sorted(CONTENT.glob("*.html"))}
    shared, seen = [], set()
    for p in sorted(TESTS.glob("*.json")):
        bank = json.loads(p.read_text("utf-8"))
        qs = bank["questions"]
        files[f"tests-{p.stem}"] = (
            dump(with_pictures(bank)),
            {
                "shown": sum(
                    not (q.get("old") and q.get("kind") != "pyq") for q in qs
                ),
                "years": sorted({q["year"] for q in qs}),
            },
        )
        for q in qs:
            if (
                q.get("kind") == "pyq"
                and q.get("section") == "ES"
                and not q.get("old")
            ):
                key = (q["year"], plain(q["q"]), plain(q["options"][q["answer"]]))
                if key not in seen:
                    seen.add(key)
                    shared.append(q)
    files["tests-employability"] = (
        dump(with_pictures({"trade": "employability", "questions": shared})),
        {},
    )

    index_file = OUT / "index.json"
    old = json.loads(index_file.read_text()) if index_file.exists() else {}
    check = "--check" in sys.argv
    OUT.mkdir(exist_ok=True)
    entries = {}
    for name, (text, more) in files.items():
        data = text.encode("utf-8")
        ext = "json" if name.startswith("tests-") else "html"
        out = OUT / f"{name}.{ext}"
        if check:
            if not out.exists() or out.read_bytes() != data:
                sys.exit(f"{out.name} is old: run python3 tool/build_online.py")
        else:
            out.write_bytes(data)
        entries[name] = {
            "file": f"{name}.{ext}",
            "sha1": hashlib.sha1(data).hexdigest(),
            "size": len(data),
            **more,
        }
    if check:
        if old.get("files") != entries:
            sys.exit("index.json is old: run python3 tool/build_online.py")
        return
    index = {
        "format": 1,
        "serial": old.get("serial", 0) + (old.get("files") != entries),
        "latest_build": old.get("latest_build", 0),
        "files": entries,
    }
    index_file.write_text(json.dumps(index, indent=1) + "\n")
    for f in OUT.iterdir():
        if f.name != "index.json" and f.stem not in entries:
            f.unlink()
    print(f"serial {index['serial']}: {len(entries)} files, "
          f"{sum(e['size'] for e in entries.values()) // 1024} KB")


if __name__ == "__main__":
    main()
