"""Scores everyday speech from real people who never say any listed name.

  ordinary.py make FOLDER            cuts the downloaded recordings in FOLDER into clips
  ordinary.py second FOLDER MODEL    has Whisper write every clip, as a second opinion on the labels
  ordinary.py score FOLDER WRITTEN.json WORD,WORD [OLD.json]

FOLDER holds minds/{en-GB,en-US,en-AU}.parquet (PolyAI/minds14, CC BY 4.0) and edacc/*.parquet (edinburghcstr/edacc).
A clip only counts when its label and Whisper nearly agree, because many of the labels are wrong or shortened.
"""
import collections, json, pathlib, random, re, subprocess, sys

FILLERS = {"um", "uh", "erm", "er", "hmm", "mm", "hm", "uhm", "ah", "eh", "mmm", "oh", "mhm"}
ONES = "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen".split()
TENS = "twenty thirty forty fifty sixty seventy eighty ninety".split()
NUMBERS = {w: str(i) for i, w in enumerate(ONES)} | {w: str(20 + 10 * i) for i, w in enumerate(TENS)}
SPELLINGS = [(r"(\w{3,})iz(e|ed|es|ing|ation)$", r"\1is\2"), (r"(col|fav|hon|lab|neighb|behavi)or", r"\1our"), (r"^center", "centre"), (r"^gonna$", "going to"), (r"^wanna$", "want to"), (r"^ok$", "okay")]


def words(text):
    """What was said, without the ums, repeats, spelling and number styles that a dictation app may choose freely."""
    text = re.sub(r"\b(you know|i mean)\b", " ", re.sub(r"[^\w\s']", " ", text.lower().replace("’", "'").replace("£", " ").replace("%", " percent ")))
    out = []
    for word in text.split():
        word = NUMBERS.get(word.strip("'"), word.strip("'"))
        for wrong, right in SPELLINGS:
            word = re.sub(wrong, right, word)
        for part in word.split():
            if part in FILLERS:
                continue
            if out and re.fullmatch("[1-9]", part) and re.fullmatch("[2-9]0", out[-1]):
                part = str(int(out.pop()) + int(part))
            out.append(part)
            for n in (3, 2, 1):
                if len(out) >= 2 * n and out[-n:] == out[-2 * n:-n]:
                    del out[-n:]
                    break
    return out


def wrong(wanted, got):
    row = list(range(len(got) + 1))
    for i, x in enumerate(wanted):
        after = [i + 1]
        for j, y in enumerate(got):
            after.append(min(row[j + 1] + 1, after[j] + 1, row[j] + (x != y)))
        row = after
    return row[-1]


def labels(folder):
    rows = [line.split("\t") for line in (folder / "cases.tsv").read_text(encoding="utf-8").splitlines()]
    return {f"{i:03d}-{r[0]}.wav": {"kind": r[0], "split": r[1], "text": r[3]} for i, r in enumerate(rows)}


def make(folder):
    import pyarrow.parquet as parquet
    random.seed(7)
    (folder / "clips").mkdir(exist_ok=True)
    chosen = []
    for kind in ["en-GB", "en-US", "en-AU"]:
        rows = parquet.read_table(folder / "minds" / f"{kind}.parquet").to_pylist()
        random.shuffle(rows)
        chosen += [(kind, r["transcription"], r["audio"]["bytes"]) for r in rows if len(r["transcription"].split()) >= 4][:150]
    rows = [r for f in sorted((folder / "edacc").glob("*.parquet")) for r in parquet.read_table(f).to_pylist()]
    rows = [r for r in rows if len(r["text"].split()) >= 6 and "<" not in r["text"]]
    random.shuffle(rows)
    chosen += [("talk", r["text"].lower(), r["audio"]["bytes"]) for r in rows[:350]]
    for i, (kind, _, sound) in enumerate(chosen):
        target = folder / "clips" / f"{i:03d}-{kind}.wav"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", "-", "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le", target], input=sound, check=True)
    (folder / "cases.tsv").write_text("".join(f"{k}\t{'dev' if i % 3 else 'held'}\t\t{t}\n" for i, (k, t, _) in enumerate(chosen)), encoding="utf-8")
    print(len(chosen), "clips")


def second(folder, model):
    import mlx_whisper, numpy, wave
    heard = {}
    for name in labels(folder):
        with wave.open(str(folder / "clips" / name)) as clip:
            sound = numpy.frombuffer(clip.readframes(clip.getnframes()), numpy.int16).astype(numpy.float32) / 32768
        heard[name] = mlx_whisper.transcribe(sound, path_or_hf_repo=model, language="en", condition_on_previous_text=False)["text"]
    (folder / "second.json").write_text(json.dumps(heard, ensure_ascii=False), encoding="utf-8")


def trusted(folder):
    heard = json.loads((folder / "second.json").read_text(encoding="utf-8"))
    kept = {}
    for name, label in labels(folder).items():
        said = words(label["text"])
        if len(said) >= 3 and wrong(said, words(heard[name])) <= 0.1 * len(said):
            kept[name] = label
    return kept


def spread(pairs):
    """The range the result would fall in 19 times out of 20 with other clips of the same sort."""
    pick = random.Random(7)
    tries = sorted(100 * sum(a for a, _ in s) / sum(b for _, b in s) for s in (pick.choices(pairs, k=len(pairs)) for _ in range(1000)))
    return tries[25], tries[974]


def score(folder, written, listed, old=None):
    kept, texts = trusted(folder), {k: json.loads(pathlib.Path(p).read_text(encoding="utf-8")) for k, p in {"new": written, "old": old}.items() if p}
    print(f"{len(kept)} of {len(labels(folder))} clips have a label that can be trusted")
    for which, text in texts.items():
        groups = collections.defaultdict(list)
        for name, label in kept.items():
            said = words(label["text"])
            pair = wrong(said, words(text[name])), len(said)
            for group in (label["kind"], label["split"], "all"):
                groups[group].append(pair)
        for group in sorted(groups):
            pairs = groups[group]
            low, high = spread(pairs)
            right = sum(a == 0 for a, _ in pairs)
            print(f"{which} {group:6} clips {len(pairs):4}  perfect {100 * right / len(pairs):3.0f}%  wrong words {100 * sum(a for a, _ in pairs) / sum(b for _, b in pairs):5.2f}%  ({low:.1f} to {high:.1f})")
        everyone = labels(folder)
        false = [(n, w) for n, t in text.items() for w in listed if re.search(rf"\b{re.escape(w)}\b", t) and not re.search(rf"\b{re.escape(w)}\b", everyone[n]["text"], re.I)]
        print(f"{which} listed names written where nobody said them: {len(false)} in {len(text)} clips", *(f"\n   {w}: {text[n]}" for n, w in false))
    if old:
        better = [wrong(words(l["text"]), words(texts["old"][n])) - wrong(words(l["text"]), words(texts["new"][n])) for n, l in kept.items()]
        print(f"better on {sum(b > 0 for b in better)} clips, worse on {sum(b < 0 for b in better)}")


if __name__ == "__main__":
    command, folder, *rest = sys.argv[1:]
    folder = pathlib.Path(folder)
    if command == "make":
        make(folder)
    elif command == "second":
        second(folder, *rest)
    else:
        score(folder, rest[0], rest[1].split(","), *rest[2:])
