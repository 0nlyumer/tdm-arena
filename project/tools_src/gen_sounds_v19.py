#!/usr/bin/env python3
"""v1.9.0 audio-depth clips. Original procedural synthesis only
(no samples/downloads), same conventions as gen_sounds.py.
Writes ONLY the new clips so existing WAVs stay byte-identical:
vault_grunt, land_hard, scope_breath, first_blood,
streak_double, streak_triple, streak_rampage.
"""
import math, os, random, struct, wave

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
rng = random.Random(20261219)


def save_peak(name, samples, peak_target=0.85):
    peak = max(1e-6, max(abs(s) for s in samples))
    gain = peak_target / peak
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack(
            "<h", int(max(-1.0, min(1.0, s * gain)) * 32767))
            for s in samples))
    print(name, round(len(samples) / SR, 2), "s peak", peak_target)


def noise(n):
    return [rng.uniform(-1, 1) for _ in range(n)]


def lowpass(x, a):
    y, prev = [], 0.0
    for s in x:
        prev += a * (s - prev); y.append(prev)
    return y


def highpass(x, a):
    lp = lowpass(x, a)
    return [s - l for s, l in zip(x, lp)]


def mix(*tracks):
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for t in tracks:
        for i, s in enumerate(t):
            out[i] += s
    return out


def at(track, delay):
    return [0.0] * int(SR * delay) + track


def scale(x, g):
    return [s * g for s in x]


def tone(freq, dur, rate=6.0, kind="sine", slide=0.0):
    n = int(SR * dur); out = []; phase = 0.0
    for i in range(n):
        t = i / SR
        f = freq * (1.0 + slide * t)
        phase += 2 * math.pi * f / SR
        v = math.sin(phase)
        if kind == "tri":
            v = 2 / math.pi * math.asin(max(-1.0, min(1.0, v)))
        out.append(v * math.exp(-rate * t))
    return out


def click(dur=0.03, hp=0.35, rate=180.0):
    n = int(SR * dur)
    return [s * math.exp(-rate * i / SR)
            for i, s in enumerate(highpass(noise(n), hp))]


# --- vault grunt: short effort buzz (formant-ish harmonics, pitch
#     sagging 118->88 Hz) + cloth rustle. Not speech, no sample. ---
def grunt():
    dur = 0.34; n = int(SR * dur); out = []; phase = 0.0
    for i in range(n):
        t = i / SR
        f = 118.0 - 88.0 * t  # sag
        phase += 2 * math.pi * f / SR
        env = math.sin(math.pi * min(1.0, t / dur)) ** 1.5
        v = (math.sin(phase) + 0.55 * math.sin(2 * phase + 0.4)
             + 0.30 * math.sin(3 * phase + 1.1)
             + 0.14 * math.sin(5 * phase))
        out.append(v * env * 0.55)
    rustle = [s * (math.sin(math.pi * i / n) ** 2)
              for i, s in enumerate(lowpass(noise(n), 0.06))]
    return mix(out, scale(rustle, 0.5))


save_peak("vault_grunt", grunt(), 0.78)

# --- hard landing: deeper + longer than "land", gear clatter tail ---
n = int(SR * 0.38)
land_hard = mix(
    scale([s * math.exp(-13.0 * i / SR)
           for i, s in enumerate(lowpass(noise(n), 0.07))], 0.95),
    scale(tone(52, 0.38, rate=11.0, slide=-1.1), 0.95),
    at(click(0.04, 0.30, 150), 0.02),
    at(scale(click(0.03, 0.35, 190), 0.55), 0.13),
    at(scale(click(0.03, 0.30, 170), 0.38), 0.21))
save_peak("land_hard", land_hard, 0.88)

# --- scope breath: slow filtered inhale, played very quiet on a
#     3.4 s cycle while scoped (sfx.gd watcher) ---
n = int(SR * 1.8)
breath_src = mix(scale(lowpass(noise(n), 0.05), 0.8),
                 scale(highpass(noise(n), 0.10), 0.25))
breath = [s * (math.sin(math.pi * i / n) ** 2.2)
          for i, s in enumerate(breath_src)]
save_peak("scope_breath", breath, 0.55)

# --- streak / first-blood announcements: radio squelch + original
#     synth motif (no voice). Rising figure per tier. ---
def announce(notes, step=0.13, squelch=True):
    parts = []
    if squelch:
        parts.append(scale(click(0.035, 0.45, 220), 0.7))
        parts.append(at(scale(tone(1560, 0.05, rate=60, kind="tri"), 0.35),
                        0.045))
    for i, f in enumerate(notes):
        parts.append(at(mix(scale(tone(f, 0.34, 7.5, "tri"), 0.55),
                            scale(tone(f * 2, 0.22, 10, "sine"), 0.16)),
                        0.09 + i * step))
    return mix(*parts)


save_peak("first_blood", announce([659, 880, 1175]), 0.84)
save_peak("streak_double", announce([784, 1046]), 0.84)
save_peak("streak_triple", announce([784, 1046, 1318]), 0.86)
save_peak("streak_rampage", announce([659, 880, 1108, 1479], step=0.11), 0.88)
print("v1.9.0 sounds done ->", os.path.normpath(OUT))
