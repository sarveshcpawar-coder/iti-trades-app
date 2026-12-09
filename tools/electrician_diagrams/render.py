#!/usr/bin/env python3
"""Draw the Electrician demo-plan pictures.

  python3 tools/electrician_diagrams/render.py OUT_DIR [CODE ...] [--sheets SHEET_DIR]

With no codes, draws every registered picture. --sheets also builds
contact sheets (9 pictures each) for a quick visual check.
"""
import importlib
import subprocess
import sys
import traceback
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from common import REG, new_fig, save  # noqa: E402

for mod in sorted(p.stem for p in HERE.glob("y[12]_*.py")):
    importlib.import_module(mod)


def main(argv):
    sheets = None
    if "--sheets" in argv:
        i = argv.index("--sheets")
        sheets = Path(argv[i + 1])
        argv = argv[:i] + argv[i + 2:]
    out = Path(argv[0])
    out.mkdir(parents=True, exist_ok=True)
    codes = argv[1:] or sorted(REG)
    done, failed = [], []
    for code in codes:
        title, fn = REG[code]
        try:
            fig = new_fig(code, title)
            fn(fig)
            save(fig, out / f"{code}.jpg")
            done.append(code)
        except Exception:
            failed.append(code)
            print(f"{code} FAILED\n{traceback.format_exc()}")
    print(f"{len(done)} drawn, {len(failed)} failed {failed if failed else ''}")
    if sheets:
        sheets.mkdir(parents=True, exist_ok=True)
        for s in range(0, len(done), 9):
            group = done[s:s + 9]
            subprocess.run(["montage", *[str(out / f"{c}.jpg") for c in group],
                            "-tile", "3x", "-geometry", "600x400+4+4", "-quality", "80",
                            str(sheets / f"sheet_{group[0]}_{group[-1]}.jpg")], check=True)


if __name__ == "__main__":
    main(sys.argv[1:])
