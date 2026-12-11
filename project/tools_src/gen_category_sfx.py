# Original procedural SFX for v4.0 categories (no downloads).
import os, wave
import numpy as np

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
SR = 44100
rng = np.random.default_rng(40)


def save(name, sig):
    sig = np.clip(sig, -1, 1)
    sig = sig / max(0.001, np.max(np.abs(sig))) * 0.92
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((sig * 32767).astype(np.int16).tobytes())
    print(name, round(len(sig) / SR, 2), "s")


def shot(dur, body_hz, crack=0.9, tail=0.35):
    n = int(SR * dur); t = np.arange(n) / SR
    noise = rng.normal(0, 1, n)
    # crude lowpass by cumulative smoothing for body, raw for crack
    body = np.convolve(noise, np.ones(24) / 24, mode="same")
    sig = crack * noise * np.exp(-t * 90) \
        + 1.4 * body * np.exp(-t * 26) \
        + 0.8 * np.sin(2 * np.pi * body_hz * t) * np.exp(-t * 30) \
        + tail * np.convolve(noise, np.ones(160) / 160, mode="same") \
        * np.exp(-t * 7)
    return sig


save("shot_pistol", shot(0.42, 150, 1.0, 0.22))
save("shot_dmr", shot(0.75, 95, 0.95, 0.45))
save("shot_ridge", shot(0.95, 78, 0.9, 0.55))
# crossbow: string thwip + limb creak
n = int(SR * 0.38); t = np.arange(n) / SR
sig = 0.7 * np.sin(2 * np.pi * (320 - 500 * t) * t) * np.exp(-t * 22) \
    + 0.5 * rng.normal(0, 1, n) * np.exp(-t * 55) \
    + 0.25 * np.sin(2 * np.pi * 95 * t) * np.exp(-t * 14)
save("shot_crossbow", sig)
# melee swing whoosh
n = int(SR * 0.32); t = np.arange(n) / SR
env = np.sin(np.pi * np.clip(t / 0.32, 0, 1)) ** 2
noise = np.convolve(rng.normal(0, 1, n), np.ones(10) / 10, mode="same")
save("melee_swing", noise * env * 1.6)
# pan clang: inharmonic metal partials
n = int(SR * 0.85); t = np.arange(n) / SR
sig = sum(a * np.sin(2 * np.pi * f * t + p) * np.exp(-t * d)
          for f, a, d, p in [(612, .8, 7, 0), (941, .55, 9, 1),
                             (1487, .4, 12, 2), (2210, .28, 16, 0),
                             (3170, .16, 22, 1)])
save("pan_hit", sig + 0.4 * rng.normal(0, 1, n) * np.exp(-t * 120))
# grenade type sounds
n = int(SR * 1.6); t = np.arange(n) / SR
save("grenade_smoke", np.convolve(rng.normal(0, 1, n),
     np.ones(30) / 30, mode="same") * np.minimum(1, t * 8) * np.exp(-t * 1.6))
n = int(SR * 1.1); t = np.arange(n) / SR
save("grenade_stun", shot(0.5, 220, 1.1, 0.1)[:int(SR*0.5)].tolist()
     + (0.35 * np.sin(2 * np.pi * 5200 * t) * np.exp(-t * 4)).tolist()
     if False else np.concatenate([
         shot(0.18, 240, 1.1, 0.05),
         0.30 * np.sin(2 * np.pi * 5200 * np.arange(int(SR*0.9)) / SR)
         * np.exp(-np.arange(int(SR*0.9)) / SR * 3.5)]))
n = int(SR * 1.4); t = np.arange(n) / SR
save("grenade_molotov", 0.9 * rng.normal(0, 1, n) * np.exp(-t * 60)
     + np.convolve(rng.normal(0, 1, n), np.ones(90) / 90, mode="same")
     * np.minimum(1, t * 5) * np.exp(-t * 2.2) * 2.2)
