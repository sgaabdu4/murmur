<div align="center">

<img src="docs/icon.png" width="96" alt="Murmur icon">

# Murmur

**Talk. It types.**

Tiny, private dictation for the Mac. Your voice never leaves your computer.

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

- Speech is turned into text on your Mac. The internet is only used to download a speech model.
- Recordings are kept for 24 hours so mistakes can be fixed, then deleted. You can turn this off in settings.
- A typical short clip takes about 0.2 seconds to write.
- It uses up to about 875 MB of memory while working, and frees most of it two minutes after you stop.

## Install

You need macOS 15 or later, Xcode, and an Apple Development certificate.

```bash
scripts/install.sh
```

This builds Murmur, signs it and puts it in Applications. The first time, macOS asks for the microphone and for Accessibility, which lets Murmur see the key and type for you.

Murmur listens with **Cohere Transcribe 2.0 Nano** when its files are in `~/Library/Application Support/FluidAudio/Models/cohere-transcribe-2.0-nano/q8`. They come from `FluidInference/cohere-transcribe-2.0-nano-coreml` on Hugging Face. Without them, Murmur downloads **Parakeet TDT v2** and uses that. A small second model, Parakeet CTC 110M, checks your own names against the sound.

## Working on it

| Command | What it does |
|---|---|
| `swift test` | Checks the text rules |
| `scripts/replay.sh` | Runs your last 24 hours of dictations through the current code and shows what changed |
| `scripts/eval.sh dev` | Scores the rules on saved speech model output and lists the misses |

To rebuild the test audio, run `python3 eval/make_audio.py`, then `murmur-bench hear build/eval-audio build/heard.json`. Cases marked `held` are for checking only. Do not tune rules on them.
