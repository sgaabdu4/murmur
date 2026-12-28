"""Tries language models at tidying dictation. Usage: python3 eval/tidy.py check | run [name ...]. TIDY_CASES picks another file. Keys come from .env."""
import http.client, json, os, pathlib, re, sys, time

HERE = pathlib.Path(__file__).parent
CASES = pathlib.Path(os.environ.get("TIDY_CASES", HERE / "tidy.tsv"))
SOURCE = HERE.parent / "Sources/MurmurCore/Tidy.swift"
NAMES = ["Claude", "Claude Code", "Codex", "Murrowen", "Brontell"]
RUNS = {
    "haiku-off": ("anthropic", {"thinking": {"type": "disabled"}, "output_config": {"effort": "low"}}),
    "haiku-low": ("anthropic", {"output_config": {"effort": "low"}}),
    "luna-none": ("openai", {"reasoning": {"effort": "none"}}),
    "luna-low": ("openai", {"reasoning": {"effort": "low"}}),
    "luna-fast": ("openai", {"reasoning": {"effort": "none"}, "service_tier": "fast"}),
}
PRICES = {"input": 0.10, "cached": 0.01, "written": 0.125, "output": 0.50}


def cases():
    for line in CASES.read_text(encoding="utf-8").splitlines():
        kind, said, good, keep, drop = (line.split("\t") + [""] * 5)[:5]
        yield kind, said, good.replace("\\n", "\n"), [k.split("/") for k in keep.split("|") if k], [d for d in drop.split("|") if d]


def plain(text):
    return text.lower().replace("\u2019", "'")


def has(text, words):
    return re.search(r"(?<!\w)" + re.escape(words) if words[0].isalnum() else re.escape(words), text) is not None


def faults(text, keep, drop):
    text = plain(text)
    return ["lost " + "/".join(k) for k in keep if not any(has(text, w) for w in k)] + ["left " + d for d in drop if has(text, d)]


def prompt():
    """The one the app uses."""
    found = re.search(r'static let prompt = """\n(.*?)\n +"""', SOURCE.read_text(encoding="utf-8"), re.S)
    return "\n".join(line.removeprefix(" " * 8) for line in found[1].split("\n"))


def keys():
    lines = (HERE.parent / ".env").read_text(encoding="utf-8").splitlines()
    return {k.strip(): v.strip().strip("\"'") for k, _, v in (line.partition("=") for line in lines if "=" in line and not line.startswith("#"))}


class Model:
    def __init__(self, maker, extra, key):
        self.maker, self.extra = maker, extra
        self.host = "api.anthropic.com" if maker == "anthropic" else "api.openai.com"
        self.headers = {"content-type": "application/json"} | ({"x-api-key": key, "anthropic-version": "2026-10-21"} if maker == "anthropic" else {"authorization": "Bearer " + key})
        self.prompt = prompt()
        self.line = http.client.HTTPSConnection(self.host, timeout=20)
        self.model = self.newest()

    def newest(self):
        """The same choice the app makes."""
        self.line.request("GET", "/v1/models" + ("?limit=1000" if self.maker == "anthropic" else ""), headers=self.headers)
        plain, date = (r"claude-haiku(-[0-9]+)+", "created_at") if self.maker == "anthropic" else (r"gpt-[0-9.]+-luna", "created")
        reply = json.loads(self.line.getresponse().read())
        return max((m for m in reply["data"] if re.fullmatch(plain, m["id"])), key=lambda m: m[date])["id"]

    def tidy(self, said):
        prompt = self.prompt + f" Words they often use, which may have been misheard as something that sounds similar: {', '.join(NAMES)}. Use one only where it clearly fits."
        said = f"<dictation>\n{said}\n</dictation>"
        limit = 1024 + len(said)
        if self.maker == "anthropic":
            path, body = "/v1/messages", {"model": self.model, "max_tokens": limit, "system": [{"type": "text", "text": prompt}], "messages": [{"role": "user", "content": said}]}
        else:
            path, body = "/v1/responses", {"model": self.model, "max_output_tokens": limit, "store": False, "instructions": prompt, "input": said}
        start = time.perf_counter()
        self.line.request("POST", path, json.dumps(body | self.extra), self.headers)
        reply = self.line.getresponse()
        data = json.loads(reply.read())
        took = time.perf_counter() - start
        if reply.status != 200:
            raise SystemExit(f"{self.host} said {reply.status}: {data.get('error', {}).get('message', '')[:300]}")
        used = data["usage"]
        if self.maker == "anthropic":
            text = "".join(b["text"] for b in data["content"] if b["type"] == "text")
            count = {"input": used["input_tokens"], "cached": used["cache_read_input_tokens"], "written": used["cache_creation_input_tokens"], "output": used["output_tokens"]}
        else:
            text = "".join(p["text"] for o in data["output"] if o["type"] == "message" for p in o["content"] if p["type"] == "output_text")
            inside = used.get("input_tokens_details", {})
            cached, written = inside.get("cached_tokens", 0), inside.get("cache_write_tokens", 0)
            count = {"input": used["input_tokens"] - cached - written, "cached": cached, "written": written, "output": used["output_tokens"]}
        return text.strip(), took, count


def run(name, key):
    maker, extra = RUNS[name]
    model, times, total, good, all_said = Model(maker, extra, key), [], dict.fromkeys(PRICES, 0), 0, list(cases())
    kept = []
    print("==", name)
    for kind, said, _, keep, drop in all_said:
        text, took, count = model.tidy(said)
        wrong = faults(text, keep, drop)
        good += not wrong
        times.append(took)
        kept.append([kind, said, text, wrong])
        total = {k: total[k] + count[k] for k in total}
        if wrong:
            print(f"  {kind}: {', '.join(wrong)}\n    said  {said}\n    wrote {text!r}")
    out = HERE.parent / "build" / f"tidy-{CASES.stem}-{name}.json"
    out.write_text(json.dumps(kept, ensure_ascii=False, indent=1), encoding="utf-8")
    first = times[0]
    times.sort()
    cost = sum(total[k] * PRICES[k] for k in total) / 1e6 / len(all_said)
    print(f"  right {good}/{len(all_said)}  middle {times[len(times) // 2]:.2f}s  slowest {times[-1]:.2f}s  first {first:.2f}s  ${cost * 1000:.3f} per 1,000  {total}")


if sys.argv[1:2] == ["check"]:
    bad = [(said, f) for _, said, good, keep, drop in cases() if (f := faults(good, keep, drop))]
    print(f"{len(list(cases()))} cases, {len(bad)} whose own answer fails", *bad, sep="\n")
    print("saying it back unchanged passes", sum(not faults(said, keep, drop) for _, said, _, keep, drop in cases()))
elif sys.argv[1:2] == ["run"]:
    have = keys()
    for name in sys.argv[2:] or RUNS:
        key = have.get("ANTHROPIC_API_KEY" if RUNS[name][0] == "anthropic" else "OPENAI_API_KEY")
        run(name, key) if key else print(name, "skipped: no key in .env")
else:
    print(__doc__)
