# Run Lulu or Jolly on your own relay

The recommended way to use these watch faces: every message stays in the user's own Cloudflare account. This takes developer tools and about an hour. The ready files with the shared relay are a demo only, for a quick try: [AGENTS.md](../AGENTS.md).

You run on the user's computer, a Mac or a Windows PC. Take them from nothing to a character that talks on their Garmin watch. Speak the user's language, run the commands yourself, and ask for one thing at a time.

`<face>` is `jolly` or `lulu`, whichever the user wants, or the name of a character made with [new-face.md](new-face.md). `<FACE>.PRG` is its file, such as `JOLLY.PRG`. `<device name>` is the name of their watch in [watches.md](watches.md). One relay serves both faces, and the watch and the tool for Muse then talk only to that relay. The names `lulu-relay` and `WristTools.py` are the same for both.

## Rules

- The user signs in, accepts terms and approves access themselves. Never ask for a password, token or key in the chat.
- Ask before you install software or create anything in their Cloudflare account. Say what it is for.
- Do not show or publish `<FACE>.PRG`, `WristTools.py`, `Pair.txt`, any `Config.mc` or the signing key.
- On Windows, tell the user before you start that this path has not been tried from start to end with a real watch.
- Report only what you checked. A step that failed is not done.

Work in a clone (`git clone https://github.com/atomchung/muse-garmin-faces`), not a ZIP, so that updates work.

## 1. Check

1. The computer runs macOS or Windows. Garmin's SDK Manager and the scripts are not set up for Linux here: say so and stop. On Windows, use `py` where this guide says `python3`.
2. Ask which face and which watch they want, and find the watch in [watches.md](watches.md). If it is in no row, or the row has no file of that face, say so and stop.
3. They have Meta Muse, and it has a private Linux or macOS environment with Python 3.11 or later and can run a command on a schedule. Have them ask Muse if they are not sure. Without it the character still moves and tells the time, but never talks, and it stops asking to be paired after about twenty raises. Let them decide.

## 2. Tools

Check each one and install only what is missing: Git, Python 3.11 or later, Node.js 22.12 or later with `npm` and `npx`, OpenSSL, Java 17 or later. OpenSSL comes with macOS and with Git for Windows.

| | Mac | Windows |
|---|---|---|
| Java | `brew install openjdk` | `winget install EclipseAdoptium.Temurin.21.JDK` |
| Node.js | `brew install node` | `winget install OpenJS.NodeJS.LTS` |
| Python | `brew install python` | `winget install Python.Python.3.13` |
| Git | `brew install git` | `winget install Git.Git` |

On Windows, open a new terminal after installing, or the new commands are not found.

Then Garmin's Connect IQ SDK. The user downloads the SDK Manager from https://developer.garmin.com/connect-iq/sdk/ , signs in, installs the newest SDK and downloads the device they own. Check that the folder `Garmin/ConnectIQ/Devices/<device name>` exists, on a Mac in `~/Library/Application Support`, on Windows in `%APPDATA%`.

## 3. Relay and watch face

The relay passes messages between the watch and Muse. It is a Worker with a D1 database, both named `lulu-relay`, in the user's own Cloudflare account. The script stops without changes if the account already has a Worker or database with that name. Then ask the user what it is; do not delete or rename it yourself.

```sh
python3 deploy.py <device name> <face>
```

A browser opens for the Cloudflare sign-in. A new account may first have to confirm its email and choose a `workers.dev` name.

It ends with `<FACE>.PRG is ready`. These must now exist: `<FACE>.PRG`, `WristTools.py`, `Pair.txt`. The script is safe to run again and keeps the pairing.

The first build makes a signing key and prints where it is. Updates need the same key. Tell the user to keep a copy of it.

## 4. Onto the watch

If the user has the demo, it goes now, and both faces of it: one Muse cannot use the demo and their own relay at the same time. If they want to keep both, first run the script of section 3 for the other face too, so that both files are ready. Then they ask Muse to follow "Remove" in [SKILL.md](../SKILL.md#remove), for each face that they have tried. If Muse never had anything to do with the demo, taking it off the watch is enough.

On Windows the watch appears in File Explorer, under This PC. macOS cannot open these watches by itself: there the user needs an MTP app such as [OpenMTP](https://openmtp.ganeshrvel.com/).

1. Quit Garmin Express completely, also in the menu bar or the system tray. It can block other apps from the watch.
2. Connect the watch by USB. If the watch asks for a USB mode, choose MTP.
3. Copy `<FACE>.PRG` into `GARMIN/APPS`, then disconnect. The watch may hide the file afterwards. That is normal.
4. On the watch, choose the face whose file you have just copied. The digits of another face do not work for it.

Go on when the user says that they see the character.

## 5. Muse

1. The user gives Muse, in a private chat, the file `WristTools.py` and the whole text of `Pair.txt`. That text is in English, and Muse answers in the user's language.
2. Muse asks for six digits. The phone stays near the watch, with Garmin Connect open. The user holds the speech bubble below the time, or the time itself when there is no bubble, and the digits appear. They work for 10 minutes.
3. The user gives the digits to Muse, not to you.
4. Within about five minutes the watch says "Paired with Muse!" (「配對好了！」 on a watch in Chinese). If they missed it, the first question on the watch means the same. In quiet hours that question comes when they are over. Only when they have seen one of the two is it done.

## When something fails

| What happens | What to do |
|---|---|
| `Download the device ...` | The device file is missing. Open the SDK Manager again |
| The database `lulu-relay` already exists | A first run may have stopped halfway. Show the user `node node_modules/wrangler/bin/wrangler.js d1 list` from `cloudflare/`. Only if they confirm that it was made by that run, put its id in `database_id` in `cloudflare/wrangler.toml` and run the script again |
| `Java is missing` | Install Java, open a new terminal and run `python3 build.py <device name> <face>` |
| The relay does not answer after deploying | A new address can take a few minutes. Run the deploy script again |
| The watch does not show up on the computer | Garmin Express is still running, or the cable only charges |
| Cloudflare asks which account, or says `CLOUDFLARE_ACCOUNT_ID` | The user picks the account. Set that variable to its id and run the script again |
| Cloudflare asks for a `workers.dev` subdomain | The user opens the link in the message, chooses a name, and you run the script again |
| `running scripts is disabled` in PowerShell | Run `py deploy.py <device name> <face>` itself, not `npm` or `wrangler`. The script does not need the policy changed |
| The code has expired | Hold the bubble on the watch for a new one |
| Still not paired after 10 minutes | Check that the phone is connected in Garmin Connect, then pair again with a new code |

## Update

```sh
git pull --ff-only
python3 deploy.py <device name> <face>
```

`git pull` can stop at `cloudflare/wrangler.toml`, because it holds the id of the user's database. Keep that id. Copy the new `<FACE>.PRG` to the watch and give Muse the new `WristTools.py` and `Pair.txt`. The pairing stays, so no new digits are needed.

## Remove

**One face.** The other faces and the relay stay. Give Muse the file `muse/forget.py`, to put beside `WristTools.py`. After the user has confirmed that the pairing and the messages of this face will be deleted for good, Muse runs `python3 -B forget.py yes <face>`. It is deleted only when this prints Deleted. Then the user switches to another watch face and removes this one from the list of faces on the watch.

**Everything.** Confirm with the user first, and name every face that uses this relay: this deletes all their pairings and messages and cannot be undone. In `cloudflare/`:

```sh
node node_modules/wrangler/bin/wrangler.js delete --name lulu-relay
node node_modules/wrangler/bin/wrangler.js d1 delete lulu-relay
```

Muse keeps its own copy of the messages. The user asks Muse to stop the hook and the schedule of `WristTools.py` and to delete the tool with its pairings and messages. If the same Muse also runs other Sidepal watch faces, it must keep what they share, except `~/.config/wrist-assistant/faces/<face>.json`: that holds the address of this relay. The user switches to another watch face and removes this one from the list of faces on the watch.
