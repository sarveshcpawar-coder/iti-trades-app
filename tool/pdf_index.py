"""Writes lib/models/pdf_index.dart: for every plan PDF, how many pages it has
and on which page each plan, week or chapter starts. The app uses it for the
page slider and "Go to plan".

Run it after adding a PDF, with the folder that holds all of them:
    python3 tool/pdf_index.py <folder>
Needs pdftotext (poppler).
"""
import glob
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'lib', 'models', 'pdf_index.dart')


def starts(name, pages):
    """(what it is divided into, pages where part 1, 2, 3 ... start)."""
    at = {}

    def found(n, page):
        at.setdefault(int(n), page)

    if 'Split_Up' in name:
        # A line closes each week; the next week starts there.
        found(1, 0)
        for i, text in enumerate(pages):
            for m in re.finditer(r'आठवडा\s+(\d+)\s+समा', text):
                found(int(m[1]) + 1, i)
        at.pop(max(at))
        word = 'week'
    elif 'PYQ' in name:
        for i, text in enumerate(pages):
            for m in re.finditer(r'^\s*Chapter (\d+)(?:\s{2,}|$)', text, re.M):
                found(m[1], i)
        word = 'chapter'
    else:
        for i, text in enumerate(pages):
            m = re.search(r'(?:Lesson|Demo) No\.\s+(\d+)', text)
            if m:
                found(m[1], i)
        word = 'plan'
    if sorted(at) != list(range(1, len(at) + 1)):
        sys.exit(f'{name}: numbers are not 1, 2, 3 ...: {sorted(at)}')
    return word, [at[n] for n in sorted(at)]


rows = []
for f in sorted(glob.glob(os.path.join(sys.argv[1], '*.pdf'))):
    name = os.path.basename(f)
    text = subprocess.run(
        ['pdftotext', '-layout', f, '-'], capture_output=True, check=True
    ).stdout.decode()
    pages = text.split('\f')[:-1]
    word, at = starts(name, pages)
    rows.append(
        f"  'docs/{name}': PdfIndex({len(pages)}, '{word}', {at}"
        f"{', wide: true' if 'Split_Up' in name else ''}),\n"
    )
    print(f'{name}: {len(pages)} pages, {len(at)} {word}s')

with open(OUT, 'w') as o:
    o.write(
        '// Made by tool/pdf_index.py. Do not edit by hand.\n'
        '// dart format off\n\n'
        '/// The pages of a PDF, and where each plan, week or chapter starts.\n'
        'class PdfIndex {\n'
        '  const PdfIndex(this.pages, this.part, this.starts, '
        '{this.wide = false});\n'
        '  final int pages;\n\n'
        '  /// What it is divided into: plan, week or chapter.\n'
        '  final String part;\n\n'
        '  /// The page (0 is the first) where part 1, 2, 3 ... starts.\n'
        '  final List<int> starts;\n\n'
        '  /// A4 on its side.\n'
        '  final bool wide;\n\n'
        '  double get aspect => wide ? 842 / 595 : 595 / 842;\n\n'
        '  /// The part that [page] belongs to, or 0 before the first.\n'
        '  int partAt(int page) => starts.where((s) => s <= page).length;\n'
        '}\n\n'
        'const pdfIndex = <String, PdfIndex>{\n' + ''.join(rows) + '};\n'
    )
