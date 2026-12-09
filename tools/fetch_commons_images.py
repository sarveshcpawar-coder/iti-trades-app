#!/usr/bin/env python3
"""Download candidate teaching pictures from Wikimedia Commons.

Usage:
  fetch_commons_images.py search  QUERIES.json CAND_DIR [--per-code 4]
  fetch_commons_images.py sheets  CAND_DIR SHEET_DIR
  fetch_commons_images.py final   CAND_DIR CHOICES.json OUT_DIR

search : for every picture code, run its Commons searches and save up to N
         freely licensed candidates as CAND_DIR/<code>_<n>.jpg, with their
         source and licence in CAND_DIR/meta.json.
sheets : build contact sheets (12 codes each) to compare candidates.
final  : copy the chosen candidate of each code to OUT_DIR/<code>.jpg
         (landscape 3:2 on white, 1500x1000) and write OUT_DIR/CREDITS.md.
         CHOICES.json maps code -> candidate number (0 = none suitable).
"""
import html
import json
import re
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

API = "https://commons.wikimedia.org/w/api.php"
UA = "ITI-teaching-pictures/1.0 (educational, low volume)"
FREE = re.compile(r"^(cc0|cc[- ]by|public domain|pd)", re.I)


def get(url, binary=False, tries=8):
    for i in range(tries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=60) as r:
                data = r.read()
            time.sleep(1.0)  # stay well under Wikimedia's rate limits
            return data if binary else json.loads(data)
        except urllib.error.HTTPError as e:
            if i == tries - 1 or e.code not in (429, 500, 502, 503, 504):
                raise
            wait = int(e.headers.get("Retry-After") or 0) or 20 * (i + 1)
            print(f"  HTTP {e.code}, waiting {wait}s", flush=True)
            time.sleep(min(wait, 180))
        except Exception as e:
            if "403" in str(e):  # proxy policy refusal: stop, don't hammer it
                sys.exit(f"STOPPED: network proxy refused {url.split('/')[2]} ({e})")
            if i == tries - 1:
                raise
            time.sleep(5 * (i + 1))


def strip_tags(s):
    return html.unescape(re.sub(r"<[^>]+>", "", s or "")).strip()


def search(query, limit=12):
    params = {
        "action": "query", "format": "json", "generator": "search",
        "gsrsearch": f"{query} filetype:bitmap|drawing", "gsrnamespace": 6,
        "gsrlimit": limit, "prop": "imageinfo",
        "iiprop": "url|extmetadata|size|mime", "iiurlwidth": 960,  # a standard Commons thumbnail size
    }
    data = get(API + "?" + urllib.parse.urlencode(params))
    pages = sorted(data.get("query", {}).get("pages", {}).values(),
                   key=lambda p: p.get("index", 99))
    out = []
    for p in pages:
        ii = (p.get("imageinfo") or [{}])[0]
        md = ii.get("extmetadata", {})
        lic = strip_tags(md.get("LicenseShortName", {}).get("value", ""))
        if not FREE.match(lic):
            continue
        if ii.get("width", 0) < 300 or ii.get("height", 0) < 200:
            continue
        out.append({
            "title": p["title"],
            "page": ii.get("descriptionurl"),
            "thumb": ii.get("thumburl") or ii.get("url"),
            "license": lic,
            "license_url": md.get("LicenseUrl", {}).get("value", ""),
            "author": strip_tags(md.get("Artist", {}).get("value", ""))[:200],
            "query": query,
        })
    return out


def cmd_search(queries_file, cand_dir, per_code=4):
    queries = json.loads(Path(queries_file).read_text())
    cand = Path(cand_dir)
    cand.mkdir(parents=True, exist_ok=True)
    meta_path = cand / "meta.json"
    meta = json.loads(meta_path.read_text()) if meta_path.exists() else {}
    for code, qs in queries.items():
        if meta.get(code):  # retry codes that got no candidates
            continue
        seen, picks = set(), []
        for q in qs:
            try:
                res = search(q)
            except Exception as e:
                print(code, "search failed:", e)
                res = []
            for r in res:
                if r["title"] not in seen and len(picks) < per_code:
                    seen.add(r["title"])
                    picks.append(r)
            # Take the first query's best two, then fill from the next query.
            if len(picks) >= per_code:
                break
            time.sleep(0.5)
        saved = []
        for n, r in enumerate(picks, 1):
            raw = cand / f"{code}_{n}.src"
            try:
                raw.write_bytes(get(r["thumb"], binary=True))
                jpg = cand / f"{code}_{n}.jpg"
                subprocess.run(["convert", str(raw) + "[0]", "-background", "white",
                                "-alpha", "remove", "-alpha", "off",
                                "-resize", "1280x1280>", "-quality", "88", str(jpg)],
                               check=True, capture_output=True)
                r["n"] = n
                saved.append(r)
            except Exception as e:
                print(code, n, "download failed:", e)
            finally:
                raw.unlink(missing_ok=True)
            time.sleep(0.3)
        meta[code] = saved
        meta_path.write_text(json.dumps(meta, indent=1, ensure_ascii=False))
        print(code, len(saved), "candidates", flush=True)


def cmd_sheets(cand_dir, sheet_dir, per_sheet=12):
    cand, out = Path(cand_dir), Path(sheet_dir)
    out.mkdir(parents=True, exist_ok=True)
    meta = json.loads((cand / "meta.json").read_text())
    codes = list(meta)
    for s in range(0, len(codes), per_sheet):
        group = codes[s:s + per_sheet]
        args = []
        for code in group:
            for n in range(1, 5):
                f = cand / f"{code}_{n}.jpg"
                args += ["-label", f"{code} #{n}", str(f) if f.exists() else "xc:#eeeeee"]
        name = out / f"sheet_{group[0]}_{group[-1]}.jpg"
        subprocess.run(["montage", *args, "-tile", "4x", "-geometry", "300x220+6+6",
                        "-pointsize", "20", "-quality", "80", str(name)], check=True)
        print(name)


def cmd_final(cand_dir, choices_file, out_dir):
    cand, out = Path(cand_dir), Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    meta = json.loads((cand / "meta.json").read_text())
    choices = json.loads(Path(choices_file).read_text())
    rows, missing = [], []
    for code, n in choices.items():
        if not n:
            missing.append(code)
            continue
        info = next(r for r in meta[code] if r["n"] == n)
        subprocess.run(["convert", str(cand / f"{code}_{n}.jpg"), "-resize", "1440x940",
                        "-background", "white", "-gravity", "center",
                        "-extent", "1500x1000", "-quality", "90", str(out / f"{code}.jpg")],
                       check=True)
        rows.append((code, info))
    lines = ["# Picture credits", "",
             "All pictures are from Wikimedia Commons under free licences. "
             "Keep the credit when you print or share them.", "",
             "| Code | Picture | Author | Licence |", "|---|---|---|---|"]
    for code, i in rows:
        title = i["title"].removeprefix("File:").replace("|", "/")
        author = (i["author"] or "unknown").replace("|", "/").replace("\n", " ")
        lic = f"[{i['license']}]({i['license_url']})" if i["license_url"] else i["license"]
        lines.append(f"| {code} | [{title}]({i['page']}) | {author} | {lic} |")
    if missing:
        lines += ["", "## Not found on Commons (draw or photograph these)", ""]
        lines += [f"- {c}" for c in missing]
    (out / "CREDITS.md").write_text("\n".join(lines) + "\n")
    print(len(rows), "pictures,", len(missing), "missing")


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a:
        sys.exit(__doc__)
    if a[0] == "search":
        per = int(a[a.index("--per-code") + 1]) if "--per-code" in a else 4
        cmd_search(a[1], a[2], per)
    elif a[0] == "sheets":
        cmd_sheets(a[1], a[2])
    elif a[0] == "final":
        cmd_final(a[1], a[2], a[3])
    else:
        sys.exit(__doc__)
