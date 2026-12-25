<div align="center">

<img src="docs/icon.png" width="96" alt="Murmur icon">

# Murmur

**Talk. It types.**

Tiny, private dictation for the Mac. Your voice never leaves your computer.

**[Download for Mac](https://github.com/sgaabdu4/murmur/releases/latest/download/Murmur.dmg)**<br>
macOS 15 or later, on a Mac with Apple silicon

<img src="docs/desktop.png" width="860" alt="The Murmur pill listening at the bottom of a Mac desktop, above the Dock, with a note open behind it">

</div>

## How it works

1. Tap **Right Option**.
2. Say what you want to write, out loud or in a whisper.
3. Tap it again. The text appears where your cursor is.

Murmur keeps listening for a moment after you stop, so your last word isn't cut off.

| Listening | Writing | Learning |
|:---:|:---:|:---:|
| <img src="docs/pill-listening.png" width="200" alt="Black pill with a white wave"> | <img src="docs/pill-writing.png" width="200" alt="Black pill with a row of dots"> | <img src="docs/pill-learned.png" width="240" alt="Black pill saying Learned kunafa, with an Undo button"> |

## What it does

- **Learns from you.** Correct a word where you typed it and Murmur remembers. You can also add your own words and names.
- **Tidies as it types.** "Um" and "uh" go. Repeated words go. Sentences get capitals, full stops and question marks.
- **Writes numbers properly.** "Three thirty pm" becomes 3:30 pm, and "two hundred and fifty pounds" becomes £250.
- **Knows Claude from cloud.** It uses the words around it to pick the right one.
- **Uses British spelling.** Colour, organise, centre.
- **Writes Muslim sayings in Arabic.** "Alhamdulillah" becomes الحمد لله.
- **Gives the same answer every time.** The same recording always gives the same text.

## Private and light

- Speech is turned into text on your Mac. The internet is only used to download the speech models and to look for updates.
- Recordings are kept for 24 hours so mistakes can be fixed, then deleted. You can turn this off in settings.
- A typical short clip takes about 0.2 seconds to write.
- It uses up to about 875 MB of memory while working, and frees most of it two minutes after you stop.

## Install

1. [Download Murmur](https://github.com/sgaabdu4/murmur/releases/latest/download/Murmur.dmg), open it and drag Murmur to Applications.
2. Open Murmur. It downloads its speech models once, about 610 MB.
3. Allow the microphone, and allow Accessibility, which lets Murmur see the key and type for you.

Murmur lives in the menu bar. It tells you when there is a new version.

## Working on it

You need Xcode and an Apple Development certificate. Builds from source do not update themselves.

| Command | What it does |
|---|---|
| `scripts/install.sh` | Builds Murmur, signs it and puts it in Applications |
| `swift test` | Checks the text rules |
| `scripts/replay.sh` | Runs your last 24 hours of dictations through the current code and shows what changed |
| `scripts/eval.sh dev` | Scores the rules on saved speech model output and lists the misses |
| `scripts/release.sh 1.0.0` | Makes the signed DMG. Pushing a tag such as `v1.0.0` does this on GitHub and publishes it |

To rebuild the test audio, run `python3 eval/make_audio.py`, then `murmur-bench hear build/eval-audio build/heard.json`. Cases marked `held` are for checking only. Do not tune rules on them.

## Thanks to

- [Cohere Transcribe 2.0 Nano](https://huggingface.co/FluidInference/cohere-transcribe-2.0-nano-coreml), the speech model (Apache 2.0)
- [Parakeet](https://huggingface.co/FluidInference/parakeet-tdt-0.6b-v2-coreml) by NVIDIA, the backup model and the name checker (CC BY 4.0)
- [FluidAudio](https://github.com/FluidInference/FluidAudio), which runs the models on the Mac
- [Sparkle](https://sparkle-project.org), which handles updates
