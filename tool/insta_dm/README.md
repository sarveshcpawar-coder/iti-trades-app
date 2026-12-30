# Reel comment DMs

Sends one DM to each person who comments on your reel, through Instagram's official API.
It cannot message people who only like the reel: Instagram does not say who they are.

This is separate from the Kaushalya app and is not part of any app build.

## 1. Set up Instagram and Meta (once)

Menu names on Meta's site change, so yours may differ a little.

1. In the Instagram app, switch to a **Business** or **Creator** account (Settings > Account type).
2. In Instagram's message settings, allow access to messages for connected tools.
3. At https://developers.facebook.com create an app and add the **Instagram** product. Choose
   **API setup with Instagram login**.
4. Give it the permissions `instagram_business_basic`, `instagram_business_manage_comments` and
   `instagram_business_manage_messages`.
5. Add your Instagram account there, accept any invitation in Instagram, and press **Generate token**.

The token works like a password. Do not send it to anyone or paste it in a chat.

## 2. Set up the tool (once)

Install Python 3.9 or newer from https://python.org. Then, in this folder:

```bash
python insta_dm.py check
```

The first run creates `private/config.json`. (On a Mac, type `python3` instead of `python`.)

- Save the token in `private/token.txt`.
- Fill in `private/config.json`:

| Setting | Meaning |
|---|---|
| `reel_url` | Link to your reel |
| `message` | The DM, up to 1000 bytes (about 330 Hindi or Marathi letters). Use `\n` for a new line |
| `public_reply` | Optional public reply under the comment, such as `Sent you a DM!` |
| `keyword` | Optional: only message comments with this word. Empty means everyone |
| `skip_usernames` | People never to message |
| `max_messages_per_check` | Most DMs sent in one check |

Run `check` again. It should show your account name and `Reel found`.

## 3. Use it

See who would get the DM. Nothing is sent:

```bash
python insta_dm.py run
```

For the first real try, set `max_messages_per_check` to 1:

```bash
python insta_dm.py run --send
```

Keep checking every 5 minutes, for as long as the computer is on. Ctrl+C stops it:

```bash
python insta_dm.py run --send --every 5
```

The token lasts about 60 days. Renew it before then:

```bash
python insta_dm.py refresh-token
```

## Good to know

- Comments older than 7 days cannot be answered with a DM.
- You get one DM per comment. You can write more only after the person replies.
- `private/sent.db` remembers who was messaged. Keep it, or people will be messaged again.
- If the connection drops during a send, that person is marked unconfirmed and not retried.
- Everything in `private/` stays out of git.
- If comments are missing, check in the Meta dashboard that the app is Live and has the permissions above.

Tests: `python -m unittest -v`
