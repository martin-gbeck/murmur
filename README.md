# Murmur

A lightweight, open-source, pay-as-you-go alternative to premium dictation services. Press a hotkey, speak, press it again, and polished text lands in whatever app you're typing in.

The entire app is about half a megabyte of native Swift. Bring your own OpenAI API key and pay for what you actually dictate: $15, the price of one month's subscription elsewhere, buys roughly 53 hours or 450,000 words of dictation here. Ten minutes a day costs about $1.40 a month. No account, no server, no telemetry: your audio goes from your mic to OpenAI and the text lands at your cursor.

<!-- Hero GIF goes here: record `ctrl+option+space` → speak → text appears in the focused app. -->

## How it works

1. Press `ctrl+option+space` anywhere. The menu-bar mic turns red, a small pill appears at the bottom of the screen, and a cue plays.
2. Speak. While you talk, Murmur already transcribes the parts you've finished saying (it cuts at your natural pauses), so there's almost nothing left to do when you stop. Press the hotkey again when done (`Esc` cancels).
3. The transcript is cleaned up by a small LLM (fillers removed, self-corrections applied, punctuation added) and pasted at your cursor. Your previous clipboard is restored. If pasting isn't possible, an on-screen hint says so and the text waits on your clipboard.

The menu bar is the entire UI. No Dock icon, no settings window.

## Install

**Requirements:** Apple Silicon Mac, macOS 14+, an OpenAI API key (next section).

### Get an OpenAI API key

1. Sign up or log in at [platform.openai.com](https://platform.openai.com). OpenAI asks for a phone number before your first key.
2. Add credit on the [billing page](https://platform.openai.com/settings/organization/billing/overview). The smallest purchase is $5, and it expires after a year. A ChatGPT subscription is billed separately and does not pay for this.
3. Create a key on the [API keys page](https://platform.openai.com/api-keys) and copy it right away: it starts with `sk-` and is shown only once.

### Option 1: download a release

1. Download `Murmur.zip` from [Releases](../../releases), unzip it, and drag `Murmur.app` to `/Applications`.
2. Open it. macOS blocks the first launch because the app is not notarized by Apple. Close the warning, then either:
   - go to System Settings → Privacy & Security, scroll down and click **Open Anyway**, or
   - run `xattr -dr com.apple.quarantine /Applications/Murmur.app` in Terminal and open the app again.

### Option 2: build from source (no Gatekeeper warning)

Requires Swift 6 or newer, which comes with the Xcode Command Line Tools from version 16. Install them with `xcode-select --install`, and check with `swift --version`. You don't need Xcode itself.

```bash
git clone https://github.com/martin-gbeck/murmur.git
cd murmur
./packaging/build.sh
cp -r dist/Murmur.app /Applications/
open /Applications/Murmur.app
```

No git? Download the ZIP from the green **Code** button, unzip it, and run the last three lines from the unzipped folder.

`build.sh` compiles a release build and assembles `dist/Murmur.app`. An app you built yourself is not quarantined, so macOS opens it without a warning.

**Updating:** quit Murmur from its menu and delete the old `/Applications/Murmur.app` before you copy the new one in. The app is not signed with a fixed identity, so macOS treats each version as a new app: in System Settings → Privacy & Security → Accessibility, remove Murmur with the minus button, add it again, and relaunch. If macOS asks for your password so the new version can read the saved API key, enter it and click **Always Allow**.

## First launch

1. **API key**: Murmur asks for your OpenAI API key as soon as it opens. Paste it in and click Save. It is stored in the macOS Keychain, never on disk, never sent anywhere except `api.openai.com`.
2. **Accessibility**: macOS then prompts for Accessibility access (needed to paste text at your cursor). Grant it in System Settings, then **relaunch Murmur**: click the microphone in the menu bar, choose Quit, and open the app again. The grant only takes effect on relaunch.
3. **Microphone**: macOS asks automatically the first time you record.
4. **Try it**: click into any text field, press `ctrl+option+space`, say a sentence, and press it again.

Murmur reports errors as notifications, so allow those when macOS asks.

If something is missing later, a "Fix permissions…" item appears in the menu.

## Costs

OpenAI's [list prices](https://developers.openai.com/api/docs/pricing) on 26 December 2026. Formatting uses gpt-6-luna.

| Usage | STT (gpt-transcribe, $0.0045/min) | Formatting | Monthly |
|---|---|---|---|
| 10 min/day | $1.35 | ~$0.05 | **~$1.40** |
| 60 min/day | $8.10 | ~$0.30 | **~$8.40** |

What the $15 a subscription charges per month buys you here:

| Mode | Minutes | Hours | Words (~140 wpm) |
|---|---|---|---|
| With AI cleanup (default) | ~3,200 | ~53 | ~450,000 |
| Raw transcription (Format text off) | ~3,300 | ~55 | ~465,000 |

A quiet month costs cents.

## Configuration

Everything has a sensible default. The menu covers day-to-day options: format toggle, language, sounds, the recording indicator, launch at login, and both hotkeys — "Change dictation hotkey…" captures whatever chord you press next, and "Format-toggle hotkey…" sets an optional second shortcut that flips Format text on/off from anywhere.

Hidden knobs via `defaults write` (restart Murmur after changing):

```bash
# Hotkeys can also be set textually (modifiers: ctrl, alt/option, cmd, shift; keys: a-z, 0-9, space, f1-f19)
defaults write dev.martin.murmur hotkey "ctrl+alt+d"
defaults write dev.martin.murmur formatToggleHotkey "ctrl+alt+f"

# Clipboard restore delay in ms (increase if some app pastes the OLD clipboard)
defaults write dev.martin.murmur pasteRestoreDelayMs 500

# Models (these are the defaults). A replacement must accept the same request:
# languages[] for sttModel, reasoning_effort "none" for formatModel.
# Models that OpenAI shuts down in early 2027 are ignored.
defaults write dev.martin.murmur sttModel "gpt-transcribe"
defaults write dev.martin.murmur formatModel "gpt-6-luna"

# Incremental transcription (on by default): transcribe at speech pauses while
# you're still talking, so the wait when you stop is only the final chunk
# (~5s at most), no matter how long you spoke. Tuning, if ever needed:
defaults write dev.martin.murmur incrementalTranscription -bool false
defaults write dev.martin.murmur silenceMarginDb 8      # dB above the room's noise floor still counted as silence; lower it if whispering reads as silence
defaults write dev.martin.murmur silenceMinSeconds 0.7  # pause length that triggers a cut
defaults write dev.martin.murmur chunkMinSeconds 45     # min audio per chunk; larger = fewer API calls, slightly longer tail wait
```

Silence is detected relative to your room's noise floor, not a fixed level, so quiet or whispered speech still transcribes. Trailing silence is trimmed from each chunk before upload (you are billed per audio second), and stretches of pure silence are never sent at all.

## FAQ

**Why does Murmur need Accessibility access?**
To synthesize the Cmd+V keystroke that pastes the transcript into the focused app. Murmur uses a Carbon global hotkey, so it needs no Input Monitoring permission and never sees your other keystrokes.

**Where is my API key stored?**
In the macOS Keychain (service `dev.martin.murmur`). Never in a file, never in UserDefaults.

**Pasting does nothing in password fields or some terminals.**
Secure input fields silently swallow synthetic keystrokes and there is no reliable way to detect them. Your transcript is not lost: use "Copy last transcript" in the menu, or pick it from History.

**The transcription failed. Is my dictation gone?**
No. The recording is kept until you start the next one, and until then the menu has a "Retry last recording" item. The transcript history also lives in `~/Library/Application Support/Murmur/history.jsonl` (toggleable).

**It says "Transcription failed" with 401 or 429.**
401 means OpenAI refused the key: paste it again with "Set API key…" in the menu. 429 with `insufficient_quota` means the account has no credit: add some on the [billing page](https://platform.openai.com/settings/organization/billing/overview). "Retry last recording" then sends the same recording again.

**Nothing happens when I press the hotkey.**
Another app or a macOS shortcut may already use it. Pick a different one with "Change dictation hotkey…" in the menu.

**Nothing pastes after I granted Accessibility.**
Relaunch Murmur. macOS applies the grant only to newly launched processes. During development the grant attaches to whatever launches the binary (your terminal); the packaged .app gets its own grant.

## Development

```bash
swift build              # debug build
./test.sh                # unit tests (wraps `swift test`; needed for CLT-only machines)
swift run Murmur --cli   # record, transcribe, format, print to stdout. No permissions needed
swift run Murmur --cli --file some.wav   # same, from a file
swift run Murmur --cli-paste             # plus a 3-second countdown, then paste
swift run Murmur --cli-chunked --file some-16k-mono.wav  # exercise the silence-cut pipeline
swift run Murmur --overlay-test          # cycle the on-screen pills for 10 seconds
./packaging/build.sh     # release build → dist/Murmur.app (ad-hoc signed)
```

Zero dependencies: Foundation's URLSession talks to OpenAI directly. See [CONTRIBUTING.md](CONTRIBUTING.md) for contributing and [ARCHITECTURE.md](ARCHITECTURE.md) for how the app is structured and the design it's built on.

## Roadmap

- Personal dictionary (names and jargon, biased into transcription)
- Snippet library (voice cue → expanded text)
- Optional app-aware tone for the cleanup pass
- Other STT providers (Groq, Deepgram, local whisper.cpp) behind the existing client protocol
- Push-to-talk mode (hold instead of toggle)
- Notarized releases, then a Homebrew cask

## License

[MIT](LICENSE). Privacy details in [PRIVACY.md](PRIVACY.md).
