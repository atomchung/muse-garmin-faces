# Muse × Garmin watch faces: Jolly and Lulu

<a name="english"></a>**English** · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md)

Two Garmin watch faces with a character that lives in your watch. Your own Meta Muse does the talking: it says a line or asks a question with two answers, and you hold one on the watch to reply.

| Jolly | Lulu |
|---|---|
| <img src="docs/jolly.jpg" width="200" alt="Jolly leans on the big digits of the time, a coffee beside it"> <img src="docs/jolly-question-en.jpg" width="200" alt="Jolly asks: Sneak out with me? The answers are Go! and Nah"> <img src="docs/jolly-rest.jpg" width="200" alt="The watch has dimmed and Jolly sleeps on the time"> | <img src="docs/watch.jpg" width="200" alt="Lulu the capybara stands in the watch face"> <img src="docs/question-en.jpg" width="200" alt="Lulu asks: Moon walk tonight? The answers are Yes and Nah"> |
| Lives behind the time: leans on the digits, ducks, drinks coffee, works on a laptop, rolls a suitcase past. Sleeps on the time when the watch dims | A capybara that dozes until you raise your wrist |

Unofficial fan work. Not affiliated with the owners of the characters, Garmin or Meta.

## Install

There are two ways. **We recommend your own server.** The shared server is a demo only.

| | Your own server (recommended) | The demo |
|---|---|---|
| For | Wearing it every day | A quick try |
| Messages pass through | A relay in your own Cloudflare account | One relay that the author runs for everyone. It can be slow, lose messages or stop at any time |
| Who sets it up | Claude Code, Codex or another agent on your computer. It needs developer tools and about an hour | Your Muse, with a ready file for the watch |

For both you need:

- **A watch in the [list](docs/watches.md)**: 40 files for Jolly, 16 for Lulu. If yours is not there, do not install another watch's file.
- **A Mac or a Windows PC**, and a USB cable that carries data. A phone alone is not enough.
- **Garmin Connect** on a phone that is connected to the watch. The watch gets its messages through it, so keep the phone near.
- **Meta Muse**, in a region where it is available. Without it the characters move but do not talk. Ignore the hint to pair: it stops after about twenty raises.

### Your own server

Paste this to the agent on your computer. For Lulu, change the name.

```text
Clone https://github.com/atomchung/muse-garmin-faces and follow its docs/self-host.md to run Jolly on my own relay. When I have to do something myself, ask for one thing at a time.
```

It sets up the relay in your Cloudflare account, builds the file for your watch and tells you what to give to your Muse. The steps are in [docs/self-host.md](docs/self-host.md).

### The demo

Paste this to your Muse. For Lulu, change the name.

```text
Clone https://github.com/atomchung/muse-garmin-faces and follow its SKILL.md to put the demo of Jolly on my Garmin watch and pair it with you. When I have to do something myself, ask for one thing at a time.
```

You do three things yourself:

1. Download the [file for your watch](docs/watches.md) and copy it into `GARMIN/APPS` on the watch over USB. A Mac needs the free [OpenMTP](https://openmtp.ganeshrvel.com/) for this, Windows does not.
2. Choose it as the watch face.
3. Hold the speech bubble and tell Muse the six digits on the watch.

Within about five minutes the watch says "Paired with Muse!". Then it is done.

**Both faces.** Pair each one once, with the same Muse. When you switch faces, Muse follows the one you wear.

**From the demo to your own server.** Start with the message for your own server. The agent says when to remove the demo. Move both faces together: one Muse cannot use both servers at the same time.

**Remove the demo.** Ask Muse to delete everything of Jolly's (or Lulu's), switch to another watch face, then remove it from the list of faces on the watch.

## Languages

| What | Languages |
|---|---|
| The watch's own lines, such as pairing and hints | English, Simplified Chinese, Traditional Chinese. In any other language the watch shows English |
| What Muse says on the watch | Yours, as long as the watch has the letters. For Chinese, Japanese, Korean or Thai, set the watch itself to that language, or you may see empty boxes. Used so far only in English and Chinese |
| Guides for people | This page, in the three languages above |
| Guides for agents | English. The agent answers in your language |

A line has at most 20 characters and an answer at most 3, in every language. In English that is "Sneak out with me?" with "Go!" and "Nah".

## Status

Jolly 0.11.3 and Lulu 0.4.0, early.

- Worn only on a Forerunner 570 47 mm. Jolly also ran in the simulator at five screen sizes. The other watches compile and are untested on a wrist.
- The shared server is a demo only, with limited capacity and no promise that it keeps running. For everyday use, run your own.
- Stuck? [Open an issue](https://github.com/atomchung/muse-garmin-faces/issues) with your watch, the step and what you see. Leave out the six digits.

## Privacy

- With your own server, messages, answers and the pairing stay in your own Cloudflare account.
- With the demo, they pass through and stay on a Cloudflare service run by the author, who could technically read them. Do not talk about sensitive things on the watch.
- Steps, heart rate and battery are only shown on the watch and never leave it.
- The watch reports your answers, when a message was shown and hidden, whether you held it to mark it read, when you greeted the character, and how often you held it that day.
- Nothing is deleted by itself. In the demo, ask Muse to delete everything of a face, and its pairing and messages are removed from the service. Cloudflare's database backups can keep them up to 30 more days. Muse also keeps its own copy, in both ways: ask it to delete that too.

## For agents and developers

| You want to | Read |
|---|---|
| Know where to start as an agent | [AGENTS.md](AGENTS.md) |
| Run it on your own server | [docs/self-host.md](docs/self-host.md) |
| Install, pair, update or remove the demo as Muse | [SKILL.md](SKILL.md) |
| Put a character of your own on a watch | [docs/new-face.md](docs/new-face.md) |

## License

The code is [MIT](LICENSE). **The character art is not covered** and was made without permission from its owners. See [the note on art](docs/art.md).

The rules of the conversation, the tool for Muse and the relay are the same code as in the goldfish watch face Sidepal, and are MIT here too.

This project was called lulu-muse-garmin. If you already have Lulu, nothing changes for you.
