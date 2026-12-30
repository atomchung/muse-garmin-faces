# Muse × Garmin watch faces: Jolly and Lulu

<a name="english"></a>**English** · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md)

Two Garmin watch faces with a character that lives in your watch. Your own Meta Muse does the talking: it says a line or asks a question with two answers, and you hold one on the watch to reply.

| Jolly | Lulu |
|---|---|
| <img src="docs/jolly.jpg" width="200" alt="Jolly leans on the big digits of the time, a coffee beside it"> <img src="docs/jolly-question-en.jpg" width="200" alt="Jolly asks: Sneak out with me? The answers are Go! and Nah"> <img src="docs/jolly-rest.jpg" width="200" alt="The watch has dimmed and Jolly sleeps on the time"> | <img src="docs/watch.jpg" width="200" alt="Lulu the capybara stands in the watch face"> <img src="docs/question-en.jpg" width="200" alt="Lulu asks: Moon walk tonight? The answers are Yes and Nah"> |
| Lives behind the time: leans on the digits, ducks, drinks coffee, works on a laptop, rolls a suitcase past. Sleeps on the time when the watch dims | A capybara that dozes until you raise your wrist |

Unofficial fan work. Not affiliated with the owners of the characters, Garmin or Meta.

## How it works

Muse writes a line or a question and leaves it on a small server, the relay. About every five minutes the watch asks there for news, through Garmin Connect on your phone, and the character says it. Your answer goes back the same way, and Muse takes it from there.

The time and the movements run on the watch itself. For the details, read the code: `watchface/`, `cloudflare/` and `backend/`.

## Install

- **Your own server (recommended).** Messages stay in your own Cloudflare account. An agent on your computer sets it up with you in about an hour.
- **The demo.** One server that the author runs for everyone, for a quick try only. It can be slow, lose messages or stop at any time.

You need a watch in the [list](docs/watches.md) (40 files for Jolly, 16 for Lulu), a Mac or a Windows PC with a USB cable that carries data, Garmin Connect on a phone near the watch, and Meta Muse.

### Your own server

Paste this to Claude Code, Codex or another agent on your computer. For Lulu, change the name.

```text
Clone https://github.com/atomchung/muse-garmin-faces and follow its docs/self-host.md to run Jolly on my own relay. When I have to do something myself, ask for one thing at a time.
```

### The demo

On a Mac with Chrome, try the [Jolly USB installer](https://atomchung.github.io/muse-garmin-faces/) for compatible MTP watches. It checks your model before writing. If Jolly is already on the watch, tell Muse to start with pairing.

Paste this to your Muse. For Lulu, change the name.

```text
Clone https://github.com/atomchung/muse-garmin-faces and follow its SKILL.md to put the demo of Jolly on my Garmin watch and pair it with you. When I have to do something myself, ask for one thing at a time.
```

You copy the file for your watch onto it over USB, choose the watch face, hold the speech bubble and tell Muse the six digits. When the watch says "Paired with Muse!", it is done.

To remove it, ask Muse to delete everything of Jolly's (or Lulu's), then take the face off the watch.

## Good to know

- **Languages.** The watch's own lines are in English, Simplified or Traditional Chinese. Muse speaks yours. For Chinese, Japanese, Korean or Thai, set the watch to that language, or you may see empty boxes. A line has at most 32 characters and an answer at most 8. With any Chinese, Japanese, Korean or emoji in it, 20 and 3.
- **Early.** Jolly 0.11.4 and Lulu 0.4.1. Worn only on a Forerunner 570 47 mm. The other watches compile and are untested on a wrist.
- **Updates.** The tool on your Muse checks this repository once a day and updates itself. The face on the watch changes only when you copy a new file. If you update the same face on the same relay, keep your pairing. To check the connection, ask Muse to send a new question, reply on the watch and check that Muse received your answer.
- **Privacy.** The watch sends your answers, when a message was shown or read, and when you greet or hold the character. Steps, heart rate and battery never leave it. With the demo, the author could technically read what is said, so keep sensitive things off the watch. Messages stay until you ask Muse to delete them, and in database backups up to 30 days longer. Muse also keeps its own copy.
- **Stuck?** [Open an issue](https://github.com/atomchung/muse-garmin-faces/issues) with your watch, the step and what you see. Leave out the six digits.

Agents start at [AGENTS.md](AGENTS.md). To put a character of your own on a watch, see [docs/new-face.md](docs/new-face.md).

## License

The code is [MIT](LICENSE). **The character art is not covered** and was made without permission from its owners. See [the note on art](docs/art.md).
