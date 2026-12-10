#!/usr/bin/env python3
"""Original procedural sound synthesis for TDM Arena (no samples, no downloads).
Writes 16-bit mono WAVs to ../assets/audio/. Deterministic (seeded)."""
import math, os, random, struct, wave

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
os.makedirs(OUT, exist_ok=True)
rng = random.Random(20261211)

def save(name, samples):
    peak = max(1e-6, max(abs(s) for s in samples))
    gain = min(1.0, 0.92 / peak)
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s * gain)) * 32767)) for s in samples))
    print(name, round(len(samples) / SR, 2), "s")

def noise(n): return [rng.uniform(-1, 1) for _ in range(n)]
def lowpass(x, a):
    y, prev = [], 0.0
    for s in x:
        prev += a * (s - prev); y.append(prev)
    return y
def highpass(x, a):
    lp = lowpass(x, a)
    return [s - l for s, l in zip(x, lp)]
def env_exp(n, rate): return [math.exp(-rate * i / SR) for i in range(n)]
def mix(*tracks):
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for t in tracks:
        for i, s in enumerate(t): out[i] += s
    return out
def scale(x, g): return [s * g for s in x]
def mul(x, e): return [s * v for s, v in zip(x, e)]
def tone(freq, dur, rate=6.0, kind="sine", slide=0.0):
    n = int(SR * dur); out = []; phase = 0.0
    for i in range(n):
        t = i / SR
        f = freq * (1.0 + slide * t)
        phase += 2 * math.pi * f / SR
        v = math.sin(phase)
        if kind == "tri": v = 2 / math.pi * math.asin(v)
        if kind == "square": v = 0.6 if v >= 0 else -0.6
        out.append(v * math.exp(-rate * t))
    return out
def click(dur=0.03, hp=0.35, rate=180.0):
    n = int(SR * dur)
    return mul(highpass(noise(n), hp), env_exp(n, rate))
def thump(freq=90, dur=0.22, rate=16.0):
    return tone(freq, dur, rate=rate, slide=-1.6)

# --- gunshots per class: crack (hp noise) + body (lp noise) + thump ---
def gunshot(name, dur, crack_rate, body_lp, thump_f, thump_g, tail=0.0):
    n = int(SR * dur)
    crack = mul(highpass(noise(n), 0.25), env_exp(n, crack_rate))
    body = mul(lowpass(noise(n), body_lp), env_exp(n, crack_rate * 0.55))
    parts = [scale(crack, 0.9), scale(body, 0.85), scale(thump(thump_f, dur, rate=crack_rate * 0.5), thump_g)]
    if tail > 0:  # distant echo slap
        echo = [0.0] * int(SR * 0.09) + scale(mul(lowpass(noise(n), 0.06), env_exp(n, 14)), tail)
        parts.append(echo)
    save(name, mix(*parts))

gunshot("shot_ar",      0.20, 55, 0.30, 110, 0.55)
gunshot("shot_ak",      0.26, 42, 0.22, 85,  0.75)
gunshot("shot_smg",     0.13, 80, 0.38, 140, 0.40)
gunshot("shot_sniper",  0.55, 26, 0.16, 65,  0.90, tail=0.35)
gunshot("shot_shotgun", 0.38, 32, 0.20, 75,  0.95)
gunshot("shot_lmg",     0.22, 48, 0.26, 95,  0.70)

# --- weapon handling ---
def at(track, delay):
    return [0.0] * int(SR * delay) + track
save("reload", mix(at(click(0.05, 0.2, 90), 0.0), at(scale(lowpass(noise(int(SR*0.09)), 0.12), 0.7), 0.16),
                   at(click(0.04, 0.3, 140), 0.38), at(mix(click(0.05, 0.18, 80), scale(thump(160, 0.08, 40), 0.5)), 0.58)))
save("dry_fire", click(0.045, 0.45, 220))
save("weapon_switch", mix(at(click(0.04, 0.25, 120), 0.0), at(click(0.04, 0.35, 160), 0.11)))
save("ads_in", scale(lowpass(noise(int(SR*0.07)), 0.10), 0.5))
save("grenade_throw", mul(lowpass(noise(int(SR*0.28)), 0.08), [math.sin(math.pi * i / (SR*0.28))**2 for i in range(int(SR*0.28))]))
save("explosion", mix(scale(mul(lowpass(noise(int(SR*0.9)), 0.05), env_exp(int(SR*0.9), 5.5)), 1.0),
                      scale(thump(48, 0.9, rate=4.5), 1.1),
                      scale(mul(highpass(noise(int(SR*0.25)), 0.2), env_exp(int(SR*0.25), 22)), 0.5)))
save("pickup", mix(tone(660, 0.12, 10, "tri"), at(tone(990, 0.18, 9, "tri"), 0.09)))

# --- footsteps: concrete = sharp tap, dirt = soft crunch ---
for i, v in enumerate([1.0, 0.85]):
    n = int(SR * 0.11)
    save(f"footstep_concrete{i+1}", mix(scale(mul(highpass(noise(n), 0.30), env_exp(n, 55)), 0.55*v),
                                        scale(thump(120, 0.09, 45), 0.35*v)))
    n = int(SR * 0.16)
    save(f"footstep_dirt{i+1}", scale(mul(lowpass(noise(n), 0.10), env_exp(n, 30)), 0.8*v))

save("land", mix(scale(mul(lowpass(noise(int(SR*0.18)), 0.10), env_exp(int(SR*0.18), 26)), 0.8),
                 scale(thump(75, 0.18, 22), 0.7)))
save("jump", scale(mul(lowpass(noise(int(SR*0.10)), 0.12), env_exp(int(SR*0.10), 34)), 0.45))

# --- feedback ---
save("hitmarker", tone(1900, 0.06, 55, "tri"))
save("headshot", mix(tone(2400, 0.09, 40, "tri"), at(tone(3200, 0.10, 38, "tri"), 0.045)))
save("kill_confirm", mix(tone(880, 0.14, 14, "tri"), at(tone(1318, 0.22, 11, "tri"), 0.10)))
save("hurt", mix(scale(tone(180, 0.16, 18, "square", slide=-1.2), 0.35),
                 scale(mul(lowpass(noise(int(SR*0.12)), 0.15), env_exp(int(SR*0.12), 30)), 0.5)))
save("ui_click", tone(1250, 0.05, 70, "tri"))

# --- stingers: short original synth motifs (Music bus) ---
def motif(name, notes, step=0.16, dur=0.5):
    parts = []
    for i, f in enumerate(notes):
        parts.append(at(mix(scale(tone(f, dur, 5.5, "tri"), 0.55), scale(tone(f*2, dur, 8, "sine"), 0.16)), i * step))
    save(name, mix(*parts))
motif("match_start", [392, 523, 659, 784], step=0.15)
motif("match_end_win", [523, 659, 784, 1046, 784, 1046], step=0.17, dur=0.65)
motif("match_end_lose", [392, 370, 349, 262], step=0.22, dur=0.7)

# --- ambient wind loop (4 s, crossfaded ends for seamless loop) ---
n = int(SR * 4.0)
wind = lowpass(noise(n), 0.015)
wind = [s * (0.65 + 0.35 * math.sin(2 * math.pi * 0.13 * i / SR)) for i, s in enumerate(wind)]
fade = int(SR * 0.5)
for i in range(fade):
    a = i / fade
    wind[i] = wind[i] * a + wind[n - fade + i] * (1 - a)
save("ambient_wind", scale(wind[:n - fade], 0.9))
print("done ->", os.path.normpath(OUT))
