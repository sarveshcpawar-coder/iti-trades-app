# How to add a Bunny video (no new APK needed)

The app reads the video list from **`videos.json`** in this repository
(main branch). Change that file and every app picks it up the next time it
opens. You never need to rebuild the APK for a new video.

## Steps

1. In Bunny, open the video and copy its **Video ID**
   (looks like `fb4051a0-c731-4d0b-8ced-ea27eb9d16ec`).
2. On GitHub open `videos.json` on the **main** branch, press the pencil
   (Edit), add one block like the one below, then press **Commit changes**.
3. Close and reopen the app. (GitHub can take up to 5 minutes to serve the
   new file.)

## One video entry

```json
{
  "trade": "plumber",
  "years": [1],
  "folder": "1.1 Trade introduction and bench fitting",
  "title": "PVC pipe joint",
  "id": "PASTE-BUNNY-VIDEO-ID-HERE",
  "chapters": ["0:00 Tools", "2:15 Cutting the pipe", "5:40 Joining"]
}
```

- `trade`: the trade's id in the app, `all` (shows in every trade, e.g. safety videos with folder `Safety`) or one of `plumber`, `fitter`, `electrician`, `welder`, `copa`, `employability`.
- `years`: course year(s): `[1]`, `[2]` or `[1, 2]`.
- `folder`: the syllabus module folder it goes in (same words for every video of that module).
- `title`: the name shown in the app.
- `id`: the Bunny video ID.
- `chapters`: optional timestamps, written `minutes:seconds Label`.

Put a comma between blocks. Do not leave a comma after the last block.
If the file is broken, apps keep the last good list, so nothing disappears.

## Taken out of the list

- Plumber, year 1, `1.4 Gas Welding`: "1.4 Gas welding for plumbers" (LO
  1.4.18–20), id `40a0c8b0-f154-4378-9082-34ab650227ff`. Gas welding is not in
  the August 2025 syllabus. The video is still on Bunny; add the block again to
  show it.

Easiest way: send Claude the trade, year, title, Bunny video ID and
timestamps, and ask it to add them to `videos.json`.

`assets/videos.json` is only the copy built into the app for the very first
start without internet; you do not need to edit it.
