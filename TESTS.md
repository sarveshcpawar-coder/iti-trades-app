# Test questions

Each trade has one question file, `assets/tests/<trade>.json`, and its pictures
in `assets/tests/img/`. The app downloads them from `online/`: after a change
run `python3 tool/build_online.py` and commit both. Once that is on the main
branch, phones get it the next time the app opens. No app update is needed.

The app builds the tests by itself:

- **NIMI Mock Test**: module-wise. Score and right answers at the end, no
  explanations.
- **PYQ**: module-wise. The exam years are shown on each question and the
  explanation opens after each answer.
- **Full mock test**: 75 questions in 2 hours on the DGT pattern (38 trade
  theory, 6 calculation, 6 drawing, 25 employability) from the PYQs. A trade
  without PYQs gets 50 theory questions in 60 minutes from the NIMI bank.
- **Question bank**: the same modules to read, with the answers shown.

A module with up to 50 questions is one set. A bigger one is shared into equal
sets of at most 50 (146 = 49 + 49 + 48), so every question is covered.

## Question format

```json
{
  "id": "fin1s1r2",
  "kind": "nimi",
  "year": 1,
  "sem": 1,
  "code": "M1",
  "chapter": "Safety",
  "chapter_mr": "सुरक्षा",
  "q": "Question in English?",
  "q_mr": "प्रश्न मराठीत?",
  "options": ["A", "B", "C", "D"],
  "options_mr": ["अ", "ब", "क", "ड"],
  "answer": 0
}
```

- `id` must be unique in the file. `answer` counts from 0 (A = 0).
- `kind` is `nimi` or `pyq`. Questions with the same `sem` and `chapter` make
  one module, in file order.
- PYQs also have `asked` (exam years), `section` (`TT`, `WCS`, `ED`, `ES`),
  `explain_mr`, and `old: true` for topics no longer in the syllabus, which
  stay out of the full mock test.
- `old: true` on a `nimi` question hides it everywhere. It stays in the file, so
  removing the line brings it back.
- `module_id` (optional, `nimi` only) fixes the id of the module's tests, so
  that saved scores survive when a module moves to another place or year.
- `image` is a file name in `assets/tests/img` without `.png`.
  `option_images` holds one per option, `""` where the option is text.
- `video` (a Bunny video id) and `video_at` ("2:15") add an explanation video.

`flutter test test/mock_test_test.dart` checks every file.
