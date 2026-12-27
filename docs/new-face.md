# Put a character of your own on a Garmin watch

For an agent on the user's computer, a Mac or a Windows PC. The result is a watch face with the user's own character, which their Muse plays. You write one file, the picture and its movements. Talking, pairing, long presses, saving power and the relay are already done.

Speak the user's language and ask for one thing at a time. Do not use Jolly, Lulu or another character that the user has no right to: see [art.md](art.md).

To see the character in the simulator you need Git, Python, Java, OpenSSL and the Connect IQ SDK with the user's watch: section 2 of [self-host.md](self-host.md). On Windows, use `py` for `python3`.

To wear it, the user also needs a relay of their own, because the shared one knows only Jolly and Lulu, and Meta Muse, or the character never talks. Tell them so at the start. The rules and section 1 of [self-host.md](self-host.md) say what that takes.

## 1. Start

If `WristTools.py` is already in this folder, the clone belongs to a relay of the user's own, and `configure.py` changes the address for every face in it. Then use their address below in place of the example: the one in `watchface/source/Config.mc`, without `/lulu`.

In a clone of this repository, with a name in plain letters:

```sh
python3 new_face.py Cactus
python3 configure.py https://relay.example.com
python3 build.py <device name> cactus
```

This makes `cactus/watchface/` with a round blob as the character, points it at the relay, or at a placeholder until there is one, and compiles `CACTUS.PRG`. Do it before you change anything, so that you know the tools work. `<device name>` is in [watches.md](watches.md). To start over, delete the folder `cactus/` and its entry in `cloudflare/faces.mjs`.

The first build makes a signing key and prints where it is. If the user already has a key for Connect IQ, set `SIGNING_KEY` to the path of that file first. Every update needs the same key, so tell the user to keep a copy.

## 2. Look at it

The simulator comes with the Connect IQ SDK. The folder of the SDK is the one line in `current-sdk.cfg`, in `~/Library/Application Support/Garmin/ConnectIQ` on a Mac and in `%APPDATA%\Garmin\ConnectIQ` on Windows. In its `bin` folder:

```sh
./connectiq
./monkeydo <path to>/CACTUS.PRG <device name>
```

On Windows these are `connectiq.bat` and `monkeydo.bat`. You see the time, the character and "Hey. Hold to pair.". That line stays until the face is paired.

Set `PREVIEW` to `true` in `Face.mc` and build again to see everything without a relay: each action in turn with its name, then all of them again under a question with two answers. Set it back to `false` before the face goes on a watch.

Look at the user's watch and at one of each size they care about. Download the device in the SDK Manager first:

| Pixels | For example |
|---|---|
| 360 | `fr265s` |
| 390 | `vivoactive6` |
| 416 | `fr265` |
| 454 | `fr965` |
| 466 | `fenix9pro51mm` |

Look at the dark screen too: in the menu of the simulator, Settings > Display Mode > Always-On.

## 3. Make it yours

Ask the user for a picture of the character, or for what it looks like, and for what it does when it is happy, bored, proud or tired. Show them the everyday pose before you draw the other actions.

Change two files, and keep the names in them the same.

**`cactus/watchface/source/Face.mc`** draws and moves. Change `ACTIONS`, `GESTURES` and `drawCharacter()`. All lengths are for a screen of 454 pixels, and `px()` turns them into those of this watch. The character has x 142 to 312 and y 200 to 385 for itself. Outside of that the message, the answers or the date can cover it.

Simple characters are drawn with circles, lines and polygons. For pictures, put PNG files with a transparent background in `resources/`, 170 pixels wide or less, and name each one in `resources/drawables.xml`. Load a picture with `WatchUi.loadResource(Rez.Drawables.Name)` when its action begins, not in every `onUpdate`, and draw it with `dc.drawScaledBitmap(x,y,px(width),px(height),picture)`. A watch face has 128 KB of memory, and the start uses about 40 of them.

**`cloudflare/faces.mjs`** tells Muse what the character can do. In the entry `cactus`, change these and leave the other keys:

| Key | What to write |
|---|---|
| `label` | The name the user sees, in any language |
| `actions` | Each action with one English sentence about what one sees. Muse picks by this sentence and never sees the picture. The first action is how the character is when nothing happens |
| `gestures` | An action for each of `greet`, `tease`, `celebrate`, `relax` and `leave`. Five different ones |
| `text`, `choice` | The most characters in a line and in an answer: 20 to 32, and 3 to 12. Raise them only when the longest ones fit on the smallest watch |
| `letters` | Optional. Longer limits for words without any Chinese, Japanese, Korean or emoji, such as `{"text": 32, "choice": 8}`. Add it only when the longest ones fit on the smallest watch |

Run `python3 tests/quick.py` after every change. It stops when the two files name different actions, or when the tool for Muse would refuse the entry.

Leave these files as they are. They hold the rules and are the same on every face: `Sync.mc`, `Seal.mc`, `Qr.mc` and the ones that begin with `Wrist`.

What `Face.mc` may answer for itself, and what happens without it:

| Method | What it says or does | Without it |
|---|---|---|
| `zone(x,y)` | What is at this point: `:header`, `:character`, `:footerArea` or null | Long presses do nothing |
| `hitChoice(x,y)` | 0 or 1 on an answer, -2 on the character between them, -1 elsewhere | Nothing can be answered |
| `hitMore(x,y)`, `hitWords(x,y)` | Whether this point is on the message, or on the small bubble | No |
| `newPerformance()` | Your subclass of `WristPlan`, for the moods from Muse. Its `resolve()` runs every second: start nothing there | No moods |
| `react(free)` | What a long press on the character does at once | Nothing |
| `onChosen(index)` | What the character does when an answer was chosen | Nothing |
| `presentCue(item)` | Takes the action that comes with a message | It is ignored |
| `onMoment(moment)` | `:code` and `:welcome`, two steps of the pairing | Nothing |
| `busy()` | True while a long press must not interrupt | It may |
| `awake()`, `asleep()` | Start moving, and stop every timer | It stands still |

A method with the name of any other one in `WristController.mc` or `WristInteraction.mc` replaces a rule, and the compiler does not warn you. In `onUpdate` keep the order: `checkPower()` first, then `updateSession()`, then drawing, then `drewCue()`.

Things that go wrong:

- Start timers only with `startTimer()`, in `awake()`, and stop them in `asleep()`. The watch ends a face that runs a timer while it saves power.
- Show no animation and only a little light on the dark screen, and move what is shown there every minute.
- Keep the time, the message and the answers free of the character.
- An action that Muse names but `Face.mc` does not know has to show the everyday pose, never an empty screen.

## 4. Put it on the watch

```sh
python3 deploy.py <device name> cactus
```

This sets up the relay in the user's Cloudflare account and compiles again with its address. Section 3 of [self-host.md](self-host.md) says what to expect from it. Then go on there with section 4, with `cactus` as `<face>` and `CACTUS.PRG` as the file. Whenever `faces.mjs` has changed, deploy again: Muse reads the new actions within a day, and at once with a new `WristTools.py`.

It is done when the watch says "Paired with Muse!" and the user has answered the first question. Report what you have only seen in the simulator as just that.
