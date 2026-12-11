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

# ---- v4.0 FX sounds: melee hits, surface impacts, stun ring, molotov ----
def _hit(dur, partials, noise_amt, noise_decay, lp=10):
    n = int(SR * dur); t = np.arange(n) / SR
    sig = sum(a * np.sin(2 * np.pi * f * t + p) * np.exp(-t * d)
              for f, a, d, p in partials)
    nz = np.convolve(rng.normal(0, 1, n), np.ones(lp) / lp, mode="same")
    return sig + noise_amt * nz * np.exp(-t * noise_decay)

# flesh thud (machete/sickle/crowbar on player, bullet hit layer)
save("melee_hit", _hit(0.28, [(95, .9, 18, 0), (180, .5, 26, 1),
     (340, .25, 40, 0)], 0.8, 45, 16))
# crowbar clang: lower, harsher than pan
save("crowbar_hit", _hit(0.6, [(420, .8, 10, 0), (733, .55, 13, 1),
     (1190, .4, 18, 2), (1980, .25, 26, 0)], 0.5, 90, 6))
# sickle slash-hit: bright swish into a short metallic tick
n = int(SR * 0.34); t = np.arange(n) / SR
env = np.sin(np.pi * np.clip(t / 0.22, 0, 1)) ** 2
sig = np.convolve(rng.normal(0, 1, n), np.ones(4) / 4, mode="same") * env
sig[int(SR*0.16):] += _hit(0.18, [(1560, .5, 30, 0), (2340, .3, 42, 1)],
                           0.4, 80, 4)
save("sickle_hit", sig)
# surface bullet impacts
save("impact_metal", _hit(0.32, [(880, .6, 22, 0), (1470, .45, 30, 1),
     (2630, .3, 44, 0)], 0.9, 110, 3))
save("impact_wood", _hit(0.22, [(210, .8, 30, 0), (420, .4, 44, 1)],
     0.9, 70, 12))
save("impact_concrete", _hit(0.26, [(160, .7, 26, 0), (520, .35, 40, 1)],
     1.1, 60, 8))
save("impact_dirt", _hit(0.30, [(110, .8, 20, 0)], 0.9, 34, 24))
save("impact_glass", _hit(0.45, [(3200, .5, 26, 0), (4700, .4, 34, 1),
     (6100, .3, 46, 2), (2400, .35, 20, 0)], 0.7, 90, 2))
# stun ear-ring for the blinded local player (fades ~2.2 s)
n = int(SR * 2.2); t = np.arange(n) / SR
save("stun_ring", 0.5 * np.sin(2 * np.pi * 4950 * t) * np.exp(-t * 1.7)
     + 0.18 * np.sin(2 * np.pi * 7420 * t) * np.exp(-t * 2.6))
# molotov fire crackle bed (~3 s, played at the fire zone)
n = int(SR * 3.0); t = np.arange(n) / SR
fire = np.convolve(rng.normal(0, 1, n), np.ones(70) / 70, mode="same") * 2.4
pops = np.zeros(n)
for _ in range(90):
    i = rng.integers(0, n - 900)
    pops[i:i+700] += rng.normal(0, 1, 700) * np.exp(
        -np.arange(700) / 90.0) * rng.uniform(0.3, 1.0)
save("molotov_crackle", (fire + pops) * np.minimum(1, t * 6)
     * np.exp(-t * 0.55))
