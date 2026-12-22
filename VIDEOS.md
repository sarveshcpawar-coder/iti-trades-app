# How to add a Bunny video

The app reads the video list from **`assets/videos.json`**, which is built into
the app. The repository is private, so phones cannot read the list from GitHub:
a new video reaches them with the next app update.

## Steps

1. In Bunny, open the video and copy its **Video ID**
   (looks like `fb4051a0-c731-4d0b-8ced-ea27eb9d16ec`).
2. Add one block like the one below to `assets/videos.json` on the **main**
   branch. The app is then built again automatically.
3. Send that build out as an app update.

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
If the file is broken, the build's tests fail and no new app is made.

Easiest way: send Claude the trade, year, title, Bunny video ID and
timestamps, and ask it to add them to `assets/videos.json`.
