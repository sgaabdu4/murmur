"""Turns each clip into a whisper: keeps the mouth shape, swaps the voice's buzz for breath noise, adds room hiss."""
import pathlib, sys, wave
import numpy as np

here = pathlib.Path(__file__).parent.parent / "build"
source, out = here / "eval-audio", here / "eval-whisper"
out.mkdir(exist_ok=True)
RATE, FRAME, HOP, ORDER = 16000, 400, 160, 18
window = np.hanning(FRAME)
rng = np.random.default_rng(7)


def shape(frame):
    r = np.correlate(frame, frame, "full")[FRAME - 1 : FRAME + ORDER]
    if r[0] < 1e-7:
        return None
    r[0] *= 1.0001
    a, err = np.zeros(ORDER + 1), r[0]
    a[0] = 1
    for i in range(1, ORDER + 1):
        k = -(a[:i] @ r[i:0:-1]) / err
        a[1 : i + 1] = a[1 : i + 1] + k * a[:i][::-1]
        err *= 1 - k * k
    return a


for path in sorted(source.glob("*.wav")):
    with wave.open(str(path)) as w:
        x = np.frombuffer(w.readframes(w.getnframes()), np.int16) / 32768
    x = np.append(x[0], x[1:] - 0.95 * x[:-1])
    y = np.zeros(len(x) + FRAME)
    for s in range(0, len(x) - FRAME, HOP):
        frame = x[s : s + FRAME] * window
        a = shape(frame)
        if a is None:
            continue
        filtered = np.fft.irfft(np.fft.rfft(rng.standard_normal(FRAME) * window, 1024) / np.fft.rfft(a, 1024))[:FRAME]
        filtered *= np.sqrt((frame @ frame) / (filtered @ filtered + 1e-12))
        y[s : s + FRAME] += filtered * window
    y = y * 0.01 / (np.sqrt(np.mean(y**2)) + 1e-9)
    y += rng.standard_normal(len(y)) * 0.0006
    with wave.open(str(out / path.name), "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((np.clip(y, -1, 1) * 32767).astype(np.int16).tobytes())
print(len(list(out.glob("*.wav"))), "whispered clips")
