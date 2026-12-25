"""Speaks every case with several Mac voices. Text in {braces} is spoken by the Arabic voice."""
import concurrent.futures, pathlib, re, subprocess, sys, tempfile, wave

VOICES = ["Daniel", "Karen", "Moira", "Rishi", "Aman", "Samantha"]
RATE = 16000
here = pathlib.Path(__file__).parent
out = here.parent / "build" / "eval-audio"
out.mkdir(parents=True, exist_ok=True)


def speak(voice, text):
    with tempfile.NamedTemporaryFile(suffix=".wav") as f:
        subprocess.run(["say", "-v", voice, "-o", f.name, f"--data-format=LEI16@{RATE}", text], check=True, timeout=60)
        with wave.open(f.name) as w:
            return w.readframes(w.getnframes())


def make(job):
    number, voice, spoken = job
    path = out / f"{number:03d}-{voice}.wav"
    if path.exists():
        return
    parts = [p for p in re.split(r"(\{.*?\})", spoken) if p.strip()]
    pcm = b"".join(speak("Majed", p[1:-1]) if p[0] == "{" else speak(voice, p) for p in parts)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes(pcm)


jobs = []
for number, line in enumerate((here / "cases.tsv").read_text(encoding="utf-8").splitlines()):
    spoken = line.split("\t")[2]
    only_arabic = re.fullmatch(r"\{.*\}", spoken)
    jobs += [(number, v, spoken) for v in (VOICES[:1] if only_arabic else VOICES)]
with concurrent.futures.ThreadPoolExecutor(8) as pool:
    list(pool.map(make, jobs))
print(len(list(out.glob("*.wav"))), "clips")
