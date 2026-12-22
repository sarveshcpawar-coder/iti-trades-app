"""Generate photo-style pictures with the OpenAI Images API.

Usage: python3 tools/generate_photo_images.py OUT_DIR [CODE ...] [--quality medium] [--force]
                                              [--prompts FILE]
Reads a prompts JSON ({"_style": ..., CODE: prompt}; default tools/electrician_photo_prompts.json)
and saves OUT_DIR/<code>.jpg (1500x1000).
Needs OPENAI_API_KEY (any placeholder when a proxy injects the real key).
"""
import base64
import io
import json
import os
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

from PIL import Image

HERE = Path(__file__).parent
MODEL = os.environ.get("IMAGE_MODEL", "gpt-image-2")


def generate(prompt, quality):
    body = json.dumps({"model": MODEL, "prompt": prompt, "size": "1536x1024", "quality": quality, "n": 1}).encode()
    req = urllib.request.Request("https://api.openai.com/v1/images/generations", data=body, headers={
        "Authorization": "Bearer " + os.environ.get("OPENAI_API_KEY", "proxy-injected"),
        "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=300) as r:
        d = json.load(r)
    item = d["data"][0]
    if "b64_json" in item:
        raw = base64.b64decode(item["b64_json"])
    else:
        raw = urllib.request.urlopen(item["url"], timeout=120).read()
    return raw, d.get("usage")


def main():
    args = sys.argv[1:]
    quality = "medium"
    if "--quality" in args:
        i = args.index("--quality"); quality = args[i + 1]; del args[i:i + 2]
    pfile = HERE / "electrician_photo_prompts.json"
    if "--prompts" in args:
        i = args.index("--prompts"); pfile = Path(args[i + 1]); del args[i:i + 2]
    force = "--force" in args
    args = [a for a in args if a != "--force"]
    out, codes = Path(args[0]), args[1:]
    prompts = json.loads(pfile.read_text())
    style = prompts.pop("_style")
    out.mkdir(parents=True, exist_ok=True)
    for code in codes or sorted(prompts):
        dst = out / f"{code}.jpg"
        if dst.exists() and not force:
            print(code, "exists, skipped"); continue
        raw = usage = None
        for attempt in range(6):
            try:
                raw, usage = generate(style + prompts[code], quality)
                break
            except urllib.error.HTTPError as e:
                print(code, "HTTP", e.code, e.read().decode()[:300])
                if e.code in (401, 403):
                    sys.exit("Stopped: API key refused.")
                if e.code == 400:
                    break
                time.sleep(20 * (attempt + 1))
            except (urllib.error.URLError, TimeoutError, OSError) as e:
                print(code, "network error", e)
                time.sleep(20 * (attempt + 1))
        if raw is None:
            print(code, "FAILED")
            continue
        img = Image.open(io.BytesIO(raw)).convert("RGB").resize((1500, 1000), Image.LANCZOS)
        img.save(dst, quality=90)
        print(code, "saved", usage or "")


if __name__ == "__main__":
    main()
