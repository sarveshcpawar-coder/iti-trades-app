# How to add mock test questions (no new APK needed)

Each trade has one question file: **`tests/<trade>.json`** on the main
branch (for example `tests/plumber.json`, `tests/fitter.json`). The app reads
it online, so a new or corrected question reaches every app the next time it
opens. GitHub can take up to 5 minutes to serve the new file.

The app makes the tests by itself:

- **Chapter tests**: one per `chapter`, with every question of that chapter,
  in file order. Time = questions x `minutes_per_question` (default 1.2).
- **Full-length test**: per course year, a fresh random set of
  `full_test.questions` (default 50) from all chapters, in
  `full_test.minutes` (default 60). If the file has fewer questions, it uses
  all of them and shortens the time to match.

## File shape

```json
{
  "trade": "plumber",
  "full_test": { "questions": 50, "minutes": 60 },
  "questions": [
    {
      "id": "pl-001",
      "year": 1,
      "chapter": "Safety",
      "q": "Which fire extinguisher should be used on an electrical fire?",
      "q_mr": "विद्युत आगीवर कोणते अग्निशामक वापरावे?",
      "options": ["Water", "Foam", "CO2", "Soda-acid"],
      "options_mr": ["पाणी", "फोम", "कार्बन डायऑक्साइड (CO2)", "सोडा-ॲसिड"],
      "answer": 2,
      "explain": "CO2 does not conduct electricity...",
      "explain_mr": "CO2 वीज वाहून नेत नाही...",
      "video": "BUNNY-VIDEO-ID",
      "video_at": "2:15",
      "image": "https://.../diagram.png",
      "source": "CBT 2023"
    }
  ]
}
```

Required for each question: `id` (unique, never reuse), `q`, `options`
(2 or more) and `answer`. **`answer` counts from 0**: 0 = A, 1 = B,
2 = C, 3 = D.

Optional: `year` (1 or 2, default 1), `chapter` (default "General"), the
Marathi `q_mr` / `options_mr` / `explain_mr`, `explain`, `source` (shown on
the question, like "CBT 2023"), `image` (an https picture for a diagram),
and `video` + `video_at` (a Bunny video ID that explains the answer, and
where in it to start). The video uses the same Bunny library as videos.json.

A question with a mistake (missing field, `answer` out of range, repeated
`id`) is skipped; the rest still work. If the whole file is broken, apps keep
the last good copy.

Easiest way: send Claude the PYQ file for a trade (Word, Excel or PDF) and ask
it to turn it into `tests/<trade>.json`.

`assets/tests/` holds the copies built into the app for the very first start
without internet. Keep them the same as `tests/` when you build a new APK.
