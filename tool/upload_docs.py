"""Uploads PDFs to Firestore, where the app reads them.

    python3 tool/upload_docs.py token.json FOLDER_WITH_PDFS

1. Get an uploader account: POST {"returnSecureToken": true} to
   https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=<apiKey from
   lib/firebase_options.dart> and save the answer as token.json (never commit
   it; it works for one hour).
2. In Firebase console > Firestore > Rules, put its localId and tomorrow's
   date in the `allow write` line of firebase/firestore.rules and publish.
3. Run this script, then add the names to firebase/docs.txt.
4. For a long PDF, run tool/pdf_index.py so the app can jump to its parts.

Never upload a corrected PDF under an old name: phones keep their first copy.
Shrink new PDFs before uploading.

Layout: docs/<name> {size, parts, sha256} and docs/<name>/parts/<n> {b}. A
Firestore document holds at most 1 MiB, so a PDF is cut into parts.
"""

import base64
import hashlib
import json
import pathlib
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

BASE = (
    "https://firestore.googleapis.com/v1/projects/kaushalya-e3e23"
    "/databases/(default)/documents/docs/"
)
PART = 900_000


def put(token, path, fields):
    body = json.dumps({"fields": fields}).encode()
    headers = {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}
    for attempt in range(6):
        req = urllib.request.Request(BASE + path, body, headers, method="PATCH")
        try:
            urllib.request.urlopen(req, timeout=60).read()
            return
        except urllib.error.HTTPError as e:
            if attempt == 5 or e.code == 400:
                sys.exit(f"{path}: {e.code} {e.read().decode()[:300]}")
        except OSError:
            if attempt == 5:
                raise
        time.sleep(5)


def upload(token, file):
    data = file.read_bytes()
    chunks = [data[i : i + PART] for i in range(0, len(data), PART)]
    for n, chunk in enumerate(chunks):
        value = base64.b64encode(chunk).decode()
        put(token, f"{file.name}/parts/{n}", {"b": {"bytesValue": value}})
    # Last, so a half-uploaded PDF is never found by the app.
    put(
        token,
        file.name,
        {
            "size": {"integerValue": str(len(data))},
            "parts": {"integerValue": str(len(chunks))},
            "sha256": {"stringValue": hashlib.sha256(data).hexdigest()},
        },
    )
    print(file.name, len(data), "bytes,", len(chunks), "parts", flush=True)


if __name__ == "__main__":
    token = json.load(open(sys.argv[1]))["idToken"]
    files = sorted(pathlib.Path(sys.argv[2]).glob("*.pdf"))
    with ThreadPoolExecutor(5) as pool:
        list(pool.map(lambda f: upload(token, f), files))
