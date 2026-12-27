# For AI agents

Two Garmin watch faces, Jolly and Lulu the capybara. The user's own Meta Muse speaks through them. Three parts work together: a watch face, a relay on Cloudflare, and a tool that Muse runs.

The guides for agents are in English. Talk with the user in their own language, and ask for one thing at a time.

## Find your task

| The user wants | You are | Do this |
|---|---|---|
| Jolly or Lulu on their watch, with their own relay. **Recommended** | An agent on their computer | [docs/self-host.md](docs/self-host.md) |
| The demo of Jolly or Lulu, or to pair, update or remove it | Their Muse | [SKILL.md](SKILL.md), all of it |
| The demo | Another agent, on their computer | Section 1 of [SKILL.md](SKILL.md): the file for the watch. Then hand over, see below |
| A character of their own on a Garmin watch | An agent on their computer | [docs/new-face.md](docs/new-face.md) |
| A fix or a change in this repository | An agent with a clone | "Change this repository" below |

The demo uses ready files and one relay that the author runs for everyone. It is for a quick try only: it can be slow, lose messages or stop at any time. If the user has not said which way they want, tell them this, recommend their own relay, say that it needs developer tools and about an hour, and let them choose. A user who asks for the demo, or for `SKILL.md`, has chosen. You are Muse and they want their own relay: give them the message under "Your own server" in [README.md](README.md) for an agent on their computer.

**Hand over the demo.** Pairing belongs to the user's Muse, because the character is Muse. Give the user the message under "The demo" in [README.md](README.md) to paste there, in their language ([简体中文](README.zh-CN.md), [繁體中文](README.zh-TW.md)). If they already see the character on the watch, let them add that, so that Muse starts with the pairing. Do not ask for the six digits.

**Say so and stop** when the user has only a phone, or when their watch is not in [docs/watches.md](docs/watches.md). Never give out the file of another watch.

## What is where

| Path | What it is |
|---|---|
| `watchface/` | Lulu, in Monkey C |
| `jolly/watchface/` | Jolly |
| `starter/`, `new_face.py` | The start of a new character |
| `cloudflare/` | The relay: a Worker with a D1 database. `faces.mjs` lists every face and what it can do |
| `backend/` | The parts from which the tool for Muse is put together |
| `muse/lulu.py` | The finished tool, for both faces. `muse/forget.py` deletes a pairing |
| `docs/watches.md` | Every supported watch, its device name and its files |
| `deploy.py`, `configure.py`, `build.py` | Your own relay, the files that point to it, and one watch face for one watch |
| `release.py` | For the maintainer: what everyone downloads |

## Change this repository

Generated, do not edit:

- `SKILL.md` comes from `Skill.template`, `Words.template` and the section "Every turn" of `cloudflare/muse.md`.
- `muse/lulu.py` comes from `backend/`.

Make both again with `python3 release.py https://community-relay.wrist-1f7ed00740.workers.dev`. That contacts nobody.

Copies: the maintainer replaces `watchface/`, `jolly/watchface/`, `backend/`, and in `cloudflare/` the files `worker.mjs`, `schema.sql`, `faces.mjs`, `muse.md` and `core.json` with every update. In a fork, change them as you like. A change meant for this repository would be lost there: say so, and propose it as an issue. Of `cloudflare/muse.md` only the section "Every turn" is used, and the paths in the rest of it do not exist here.

When a text changes in one README, change it in all three.

Installed tools update themselves from `main` once a day: what is merged must work with the watch faces and relays that people already have.

Check before you finish:

```sh
python3 tests/quick.py             # Seconds, needs only Python: links, watches, languages, faces, generated files
python3 -X utf8 tests/check.py     # Minutes, needs Node.js, OpenSSL and a JDK: build, deploy, relay and pairing
```

Neither compiles a watch face. For that, install the Connect IQ SDK and run `python3 build.py <device name> <face>`.
