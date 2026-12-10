#!/usr/bin/env python3
"""v1.2.0 original procedural clips: bot radio barks + ambience layers.
No samples, no downloads, no intelligible speech: barks are squelch +
band-limited formant-buzz syllable contours (radio-call feel), each call
with its own rhythm/pitch shape so contact/push/frag/down/reload read
apart by ear. Ambience: distant-battle loop + industrial-yard loop,
both crossfaded for seamless looping. Deterministic (seeded).
Writes 16-bit mono WAVs to ../assets/audio/."""
import math, os, random, struct, wave

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
os.makedirs(OUT, exist_ok=True)
rng = random.Random(20261212)


def save(name, samples, peak=0.88):
    pk = max(1e-6, max(abs(s) for s in samples))
    gain = min(1.0, peak / pk)
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack(
            "<h", int(max(-1.0, min(1.0, s * gain)) * 32767)) for s in samples))
    print(name, round(len(samples) / SR, 2), "s")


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


def bandpass(x, lo_a, hi_a):
    return highpass(lowpass(x, lo_a), hi_a)


def at(track, delay):
    return [0.0] * int(SR * delay) + track


def mix(*tracks):
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for t in tracks:
        for i, s in enumerate(t):
            out[i] += s
    return out


def scale(x, g):
    return [s * g for s in x]


# ------------------------------------------------------------- barks ----
def syllable(f0, dur, formant, rough=0.35):
    """One radio-voice syllable: harmonic buzz (glottal-ish) through a
    crude formant emphasis + breath noise, band-limited like a cheap
    handheld radio (roughly 400 Hz - 2.6 kHz)."""
    n = int(SR * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        f = f0 * (1.0 + 0.06 * math.sin(2 * math.pi * 9 * t))  # slight wobble
        phase += 2 * math.pi * f / SR
        v = (math.sin(phase) + 0.55 * math.sin(2 * phase)
             + 0.30 * math.sin(3 * phase) + 0.16 * math.sin(5 * phase))
        # formant ring riding the buzz
        v += 0.5 * math.sin(2 * math.pi * formant * t) * max(0.0, math.sin(phase))
        env = min(1.0, t / 0.018) * min(1.0, (dur - t) / 0.035)
        out.append(v * env)
    breath = scale(bandpass(noise(n), 0.30, 0.06), rough)
    voiced = bandpass(out, 0.34, 0.045)
    return mix(voiced, [b * min(1.0, i / (SR * 0.02)) for i, b in enumerate(breath)])


def squelch(dur=0.045, gain=0.5):
    n = int(SR * dur)
    x = bandpass(noise(n), 0.45, 0.10)
    return [s * gain * math.exp(-i / (SR * 0.012)) for i, s in enumerate(x)]


def beep(freq=1560, dur=0.07, gain=0.28):
    n = int(SR * dur)
    return [gain * math.sin(2 * math.pi * freq * i / SR)
            * min(1.0, i / (SR * 0.006)) * min(1.0, (n - i) / (SR * 0.012))
            for i in range(n)]


def bark(name, pattern, base=118.0):
    """pattern: [(delay, dur, pitch_mult, formant)] syllable contour."""
    parts = [squelch()]
    for delay, dur, pm, formant in pattern:
        parts.append(at(scale(syllable(base * pm, dur, formant), 0.85), 0.05 + delay))
    end = 0.05 + max(d + du for d, du, _, _ in pattern)
    parts.append(at(beep(), end + 0.03))          # roger beep
    parts.append(at(squelch(0.03, 0.3), end + 0.11))
    save(name, mix(*parts), peak=0.80)


# contact: two sharp rising syllables ("con-TACT" rhythm, no words)
bark("bark_contact", [(0.0, 0.13, 1.00, 720), (0.15, 0.20, 1.22, 940)], 122)
# push: three even driving syllables, falling tail
bark("bark_push", [(0.0, 0.12, 1.05, 640), (0.14, 0.12, 1.10, 700),
                   (0.28, 0.18, 0.94, 580)], 112)
# frag warning: fast high double + long shout syllable
bark("bark_frag", [(0.0, 0.09, 1.30, 1050), (0.11, 0.09, 1.36, 1120),
                   (0.22, 0.26, 1.24, 980)], 126)
# down / kill confirm: short low pair, satisfied fall
bark("bark_down", [(0.0, 0.11, 0.98, 600), (0.13, 0.22, 0.82, 500)], 108)
# reloading: mumbled three, lower + slower
bark("bark_reload", [(0.0, 0.12, 0.92, 560), (0.15, 0.10, 0.88, 520),
                     (0.27, 0.16, 0.96, 590)], 104)

# ---------------------------------------------------------- ambience ----
def loopify(x, fade_s=1.2):
    """Crossfade tail into head so the loop point is inaudible."""
    fade = int(SR * fade_s)
    body = x[:len(x) - fade]
    for i in range(fade):
        w = i / fade
        body[i] = body[i] * w + x[len(x) - fade + i] * (1.0 - w)
    return body


def distant_burst(dur=0.5, lp=0.045):
    n = int(SR * dur)
    x = lowpass(noise(n), lp)
    return [s * math.exp(-3.2 * i / n) * min(1.0, i / (SR * 0.01))
            for i, s in enumerate(x)]


# distant battle: low rumble bed + muffled far bursts / thumps, 14 s
n = int(SR * 14.0)
rumble = scale(lowpass(noise(n), 0.006), 1.4)
rumble = [s * (0.7 + 0.3 * math.sin(2 * math.pi * 0.07 * i / SR))
          for i, s in enumerate(rumble)]
parts = [rumble]
t = 0.4
while t < 12.5:
    shots = rng.randint(2, 6)
    for k in range(shots):
        parts.append(at(scale(distant_burst(rng.uniform(0.3, 0.6),
                                            rng.uniform(0.035, 0.06)),
                              rng.uniform(0.35, 0.8)), t + k * rng.uniform(0.11, 0.17)))
    if rng.random() < 0.4:  # far thump
        parts.append(at(scale(distant_burst(1.1, 0.022), 0.9), t + rng.uniform(0.2, 0.9)))
    t += rng.uniform(1.6, 3.4)
save("amb_battle_far", loopify(mix(*parts)), peak=0.62)

# industrial yard: mains hum + air hiss + occasional distant clank, 11 s
n = int(SR * 11.0)
hum = [0.16 * math.sin(2 * math.pi * 50 * i / SR)
       + 0.07 * math.sin(2 * math.pi * 100 * i / SR)
       + 0.03 * math.sin(2 * math.pi * 150 * i / SR) for i in range(n)]
hiss = scale(bandpass(noise(n), 0.10, 0.02), 0.35)
hiss = [s * (0.75 + 0.25 * math.sin(2 * math.pi * 0.11 * i / SR + 1.3))
        for i, s in enumerate(hiss)]
parts = [hum, hiss]
for _ in range(5):
    clank_n = int(SR * 0.35)
    f = rng.uniform(320, 720)
    clank = [math.sin(2 * math.pi * f * i / SR) * math.exp(-14 * i / SR)
             + 0.6 * math.sin(2 * math.pi * f * 2.76 * i / SR) * math.exp(-22 * i / SR)
             for i in range(clank_n)]
    parts.append(at(scale(lowpass(clank, 0.25), rng.uniform(0.10, 0.22)),
                    rng.uniform(0.5, 9.5)))
save("amb_industrial", loopify(mix(*parts)), peak=0.55)
print("v12 clips done")
