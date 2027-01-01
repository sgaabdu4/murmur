<div align="center">

<img src="docs/icon.png" width="96" alt="Murmur icon">

# Murmur

**Talk. It types. It learns.**

Tiny, private dictation for Mac and Windows. Fix a word where you typed it, and Murmur remembers it next time.<br>
Your voice never leaves your computer, unless you choose to add a Gemini key.

**[Download for Mac](https://github.com/sgaabdu4/murmur/releases/latest/download/Murmur.dmg)**<br>
macOS 15 or later, on a Mac with Apple silicon

**[Download for Windows](https://github.com/sgaabdu4/murmur/releases/latest/download/Murmur-Setup.exe)**<br>
Windows 10 (version 1809) or later, on a 64-bit PC

<img src="docs/desktop.png" width="860" alt="The Murmur pill listening at the bottom of a Mac desktop, above the Dock, with a note open behind it">

</div>

## How it works

1. Tap **Right Option** on a Mac, or **Right Ctrl** on Windows.
2. Say what you want to write, out loud or in a whisper.
3. Tap it again. The text appears where your cursor is.

Murmur keeps listening for a moment after you stop, so your last word isn't cut off. If you had already finished speaking, it stops almost at once.

| Listening | Writing | Learning |
|:---:|:---:|:---:|
| <img src="docs/pill-listening.png" width="200" alt="Black pill with a white wave"> | <img src="docs/pill-writing.png" width="200" alt="Black pill with a row of dots"> | <img src="docs/pill-learned.png" width="240" alt="Black pill saying Learned Kathryn, with an Undo button"> |

## It learns from your edits

Dictation apps often get the same name wrong again and again. With Murmur, you fix it like any other typo:

1. Murmur writes "Catherine". Your friend is "Kathryn".
2. Correct it right where you typed it.
3. The pill says **Learned Kathryn**. From then on, Murmur writes it your way.

There is nothing to train and no list to fill in. If it learned something you didn't mean, press **Undo**. You can see everything it has learned in settings, remove any of it, or add words and names yourself. It is more careful with everyday words, so one odd edit doesn't change how a common word is written. If you type a name over a very different word, the name joins your list and the other word is left alone. It all stays on your computer.

## What else it does

- **Tidies as it types.** "Um" and "uh" go. Repeated words go. Sentences get capitals, full stops and question marks.
- **Turns other sounds off while you talk.** A video or song playing from your speakers can be written down instead of you, so Murmur turns it off while you hold the key and back on after. Headphones are left alone. You can turn this off in settings.
- **Drops what you take back.** "Thursday, no, Friday" becomes "Friday", and "can I, can I use it" becomes "can I use it". Lists and words you mean twice stay.
- **Writes numbers properly.** "Three thirty pm" becomes 3:30 pm, and "two hundred and fifty pounds" becomes £250.
- **Writes email and web addresses.** "Sam at example dot com" becomes sam@example.com.
- **Spells medical words.** "Metaprolol" becomes metoprolol. If a word could be two different medicines, it is left as heard. Always check medicines and doses yourself.
- **Knows Claude from cloud.** It uses the words around it to pick the right one.
- **Uses British spelling.** Colour, organise, centre.
- **Writes Muslim sayings in Arabic.** "Alhamdulillah" becomes الحمد لله.
- **Gives the same answer every time.** The same recording always gives the same text, unless you turn on tidying with AI.

## Tidy with AI, if you want it

Murmur works fully without this. If you add your own Anthropic, OpenAI or Gemini key in settings, a small AI model can also remove the false starts Murmur leaves, and fix words that were misheard, including the ones on your list.

- **Your key picks the model.** Anthropic uses Claude Haiku and OpenAI uses GPT Luna, always the newest one. With more than one key, you choose.
- **Gemini also listens.** With a Gemini key, Murmur sends the few seconds around a word it is not sure of to Google's Gemini Helium, with the text. It only puts misheard words right, and leaves false starts as they are. This fixes the most mistakes, and is the only choice that sends your voice.
- **It learns.** A word Gemini keeps putting right joins your list, so Murmur gets it right by itself next time. Remove one and it stays off.
- **Easy to turn off.** Click **Tidy with AI** in the menu of the Murmur icon. Your key stays for next time.
- **See what it costs.** The same menu shows roughly what each company has cost you so far, in US dollars. Murmur works it out from prices listed in December 2026, so the bill from the company is the one to trust.
- **Only when it helps.** Short dictations that already read well are not sent.
- **Checked before it is typed.** If the answer is late, or it loses a number or a "not", or changes too much, Murmur types its own text instead. No check catches everything, so read back anything important.
- **It costs little.** About 4 to 7 US cents for every 1,000 short dictations sent, paid to the company whose key you use. A newer model may be priced differently. It adds a little under a second to a typical one. Gemini costs more, about 50 US cents for every 1,000 dictations, and adds one to two seconds to the ones it hears.

## Private and light

- Speech is turned into text on your computer. The internet is only used to download the speech model and to look for updates, both from this project on GitHub, unless you turn on tidying with AI.
- With tidying on, the text of a dictation that needs it goes to the company whose key you added, along with your list of words (the newest 100), so that it can put misheard ones right. If the list has people's names in it, those are sent too. Nothing is sent when you are in a password box.
- Your voice is never sent to Anthropic or OpenAI. If you choose Gemini, the few seconds around a word Murmur is not sure of are sent to Google, with the text and your list of words. The rest stays on your computer. Use a key with billing turned on: Google may read and learn from what is sent with a free one, and does not allow free ones in the UK, the EU or Switzerland for this.
- Your key is kept in the Mac's Keychain or in Windows Credential Manager. Settings only show its last four characters.
- Recordings are kept for 24 hours so mistakes can be fixed, then deleted. If Murmur is closed at the time, they are deleted when it next opens. You can turn this off in settings.
- Mistakes and test sentences you choose to save stay until you delete them. **Show saved recordings** in the menu opens their folder.
- The microphone turns off after 30 minutes, or when the screen locks. What you said waits on the clipboard.
- On a Mac, a typical short clip takes about 0.2 seconds to write.
- It uses up to about 875 MB of memory on a Mac and 460 MB on Windows while working, and frees most of it two minutes after you stop.

## Install

### Mac

1. [Download Murmur](https://github.com/sgaabdu4/murmur/releases/latest/download/Murmur.dmg), open it and drag Murmur to Applications.
2. Open Murmur. It downloads its speech model once, about 590 MB.
3. Allow the microphone, and allow Accessibility, which lets Murmur see the key and type for you.

Murmur lives in the menu bar.

### Windows

1. [Download Murmur](https://github.com/sgaabdu4/murmur/releases/latest/download/Murmur-Setup.exe) and open it. The installer is not signed yet, so Windows may show a blue warning. Choose **More info**, then **Run anyway**.
2. Murmur downloads its speech model once, about 420 MB. If that fails, check that your antivirus is not blocking it, then press **Try again**.

Murmur lives next to the clock.

On both, Murmur tells you when there is a new version.

## Working on it

On a Mac you need Xcode and an Apple Development certificate. On Windows you need Swift, Visual Studio and Inno Setup. Builds from source do not update themselves.

| Command | What it does |
|---|---|
| `scripts/install.sh` | Builds Murmur, signs it and puts it in Applications |
| `swift test` | Checks the text rules |
| `scripts/replay.sh` | Runs your last 24 hours of dictations through the current code and shows what changed |
| `scripts/eval.sh dev` | Scores the rules on saved speech model output and lists the misses |
| `scripts/ordinary.sh` | Scores Murmur on real people's everyday speech, once you have downloaded it |
| `scripts/windows/build.ps1` | Makes the Windows installer |
| `scripts/release.sh 1.0.0` | Makes the signed DMG. Pushing a tag such as `v1.0.0` builds both apps on GitHub and publishes them |

To rebuild the test audio, run `python3 eval/make_audio.py`, then `murmur-bench hear build/eval-audio build/heard.json`. Cases marked `held` are for checking only. Do not tune rules on them.

`eval/ordinary.py` explains which recordings the everyday speech test needs and how to prepare them. They are not part of Murmur.

## Thanks to

- [Cohere Transcribe 2.0 Nano](https://huggingface.co/CohereLabs/cohere-transcribe-2.0-nano), the speech model (Apache 2.0), converted for Macs by [FluidInference](https://huggingface.co/FluidInference/cohere-transcribe-2.0-nano-coreml) and for Windows by [handy-computer](https://huggingface.co/handy-computer/cohere-transcribe-2.0-nano-gguf). Murmur downloads an unchanged copy from [its own release](https://github.com/sgaabdu4/murmur/releases/tag/models-1), once.
- [FluidAudio](https://github.com/FluidInference/FluidAudio), which runs the models on the Mac
- [transcribe.cpp](https://github.com/handy-computer/transcribe.cpp), which runs the model on Windows, with a small change in `scripts/windows/lean.patch` so it leans towards your listed words
- [Sparkle](https://sparkle-project.org) and [WinSparkle](https://winsparkle.org), which handle updates
- NHS Business Services Authority, for UK medicine names. Contains public sector information licensed under the [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
- [Indian Medicine Dataset](https://github.com/junioralive/Indian-Medicine-Dataset) by junioralive, for Indian brand names ([MIT](docs/licences/indian-medicine-dataset.txt))
- The U.S. National Library of Medicine, for medical words: RxNorm, MeSH (2026) and the SPECIALIST NLP Tools (SPECIALIST Lexicon, release 2027). Murmur uses a small part of each, cut down to single words, with British spellings. This product uses publicly available data from the U.S. National Library of Medicine (NLM), National Institutes of Health, Department of Health and Human Services; NLM is not responsible for the product and does not endorse or recommend this or any other product.
