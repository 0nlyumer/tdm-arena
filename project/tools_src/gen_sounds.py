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

# =====================================================================
# v0.5.0 sound pass — all original procedural synthesis, no samples.
# Lobby music loop, UI feedback set, countdown/respawn/heartbeat/score
# stingers, grenade bounce, scope, stance/breath/heal, death fall,
# bullet whiz, distant-fire variants, reload stage clicks.
# Also re-balances quiet v0.2-v0.4 clips to a common peak ceiling and
# re-times grenade_throw so its whoosh peaks at the 0.26 s release
# point used by player.gd throw_grenade().
# =====================================================================

def save_peak(name, samples, peak_target=0.88):
    peak = max(1e-6, max(abs(s) for s in samples))
    save(name, scale(samples, peak_target / peak))

# --- grenade throw whoosh: swell peaks at release (0.26 s), tail after ---
_n = int(SR * 0.42)
_env = []
for i in range(_n):
    t = i / SR
    _env.append((t / 0.26) ** 2 if t < 0.26 else math.exp(-(t - 0.26) * 14.0))
save_peak("grenade_throw", mul(lowpass(noise(_n), 0.10), _env), 0.80)

# --- UI feedback set ---
save_peak("ui_back", mix(tone(740, 0.09, 30, "tri"), at(tone(520, 0.12, 26, "tri"), 0.055)), 0.70)
save_peak("ui_confirm", mix(tone(660, 0.10, 22, "tri"), at(tone(990, 0.16, 16, "tri"), 0.07)), 0.75)
save_peak("ui_tab", tone(1050, 0.045, 60, "tri"), 0.55)
save_peak("ui_error", mix(scale(tone(165, 0.20, 10, "square"), 0.5),
                          at(scale(tone(147, 0.24, 9, "square"), 0.5), 0.10)), 0.65)
save_peak("ui_equip", mix(scale(mul(lowpass(noise(int(SR*0.16)), 0.12),
                                    [math.sin(math.pi*i/(SR*0.16)) for i in range(int(SR*0.16))]), 0.8),
                          at(click(0.04, 0.3, 150), 0.10),
                          at(tone(880, 0.14, 18, "tri"), 0.13)), 0.80)
save_peak("ui_buy", mix(*[at(mix(tone(f, 0.22, 16, "sine"), scale(tone(f*2.76, 0.12, 30, "sine"), 0.35)), d)
                          for f, d in [(1568, 0.0), (2093, 0.07), (2637, 0.14)]]), 0.75)

# --- match flow stingers ---
save_peak("countdown_tick", tone(880, 0.11, 26, "tri"), 0.80)
save_peak("countdown_go", mix(tone(1318, 0.42, 7, "tri"), scale(tone(659, 0.42, 7, "tri"), 0.6),
                              scale(tone(1975, 0.36, 9, "sine"), 0.35)), 0.85)
save_peak("respawn", mix(scale(mul(lowpass(noise(int(SR*0.45)), 0.06),
                                   [math.sin(math.pi*i/(SR*0.45))**1.5 for i in range(int(SR*0.45))]), 0.7),
                         at(tone(587, 0.20, 12, "tri"), 0.18),
                         at(tone(880, 0.30, 10, "tri"), 0.30)), 0.82)
save_peak("score_milestone", mix(tone(784, 0.22, 10, "tri"), at(tone(1046, 0.34, 8, "tri"), 0.13),
                                 scale(tone(392, 0.4, 8, "sine"), 0.5)), 0.85)
save_peak("match_point", mix(*[at(tone(f, 0.26, 10, "tri"), d)
                               for f, d in [(659, 0.0), (659, 0.16), (988, 0.32)]]), 0.85)
save_peak("heartbeat", mix(scale(thump(54, 0.20, 20), 1.0),
                           at(scale(thump(48, 0.18, 22), 0.72), 0.24)), 0.90)
save_peak("heal", mix(scale(mul(lowpass(noise(int(SR*0.5)), 0.08),
                                [math.sin(math.pi*i/(SR*0.5)) for i in range(int(SR*0.5))]), 0.45),
                      at(tone(523, 0.22, 10, "tri"), 0.10),
                      at(tone(784, 0.30, 9, "tri"), 0.26)), 0.78)

# --- world / weapon detail ---
save_peak("grenade_bounce", mix(click(0.03, 0.4, 200),
                                scale(tone(1900, 0.16, 34, "sine"), 0.55),
                                scale(tone(2750, 0.10, 48, "sine"), 0.35),
                                scale(thump(220, 0.07, 60), 0.4)), 0.82)
save_peak("scope_in", mix(click(0.035, 0.35, 170), at(scale(thump(320, 0.07, 55), 0.6), 0.045)), 0.75)
save_peak("scope_out", mix(scale(thump(280, 0.07, 55), 0.55), at(click(0.035, 0.3, 190), 0.05)), 0.70)
_n = int(SR * 0.28)
save_peak("stance_rustle", mul(lowpass(noise(_n), 0.09),
                               [math.sin(math.pi*i/_n)**1.4 for i in range(_n)]), 0.72)
_n = int(SR * 0.75)
save_peak("sprint_breath", mul(lowpass(noise(_n), 0.05),
                               [math.sin(math.pi*i/_n)**2 for i in range(_n)]), 0.62)
save_peak("death_fall", mix(scale(mul(lowpass(noise(int(SR*0.35)), 0.07), env_exp(int(SR*0.35), 11)), 0.9),
                            scale(thump(62, 0.35, 13), 0.95),
                            at(scale(mul(lowpass(noise(int(SR*0.2)), 0.10), env_exp(int(SR*0.2), 18)), 0.5), 0.13)), 0.88)
_n = int(SR * 0.20)
save_peak("bullet_whiz", mul(highpass(noise(_n), 0.22),
                             [math.sin(math.pi*i/_n)**3 for i in range(_n)]), 0.80)
save_peak("reload_mag_out", mix(click(0.04, 0.25, 130),
                                at(scale(lowpass(noise(int(SR*0.10)), 0.10), 0.8), 0.07)), 0.85)
save_peak("reload_mag_in", mix(at(scale(thump(180, 0.09, 42), 0.8), 0.0),
                               click(0.045, 0.3, 150),
                               at(click(0.04, 0.35, 180), 0.09)), 0.88)
save_peak("reload_chamber", mix(at(click(0.04, 0.2, 110), 0.0),
                                at(mix(click(0.05, 0.3, 160), scale(thump(240, 0.06, 60), 0.5)), 0.11)), 0.88)
save_peak("pickup_lmg", mix(at(click(0.05, 0.18, 90), 0.0),
                            at(scale(thump(130, 0.12, 34), 0.85), 0.09),
                            at(click(0.045, 0.3, 150), 0.22),
                            at(tone(740, 0.18, 14, "tri"), 0.28)), 0.88)

# --- distant enemy fire: muffled crack + long echo tail (sfx.gd swaps
#     these in automatically beyond ~35 m; near clips stay punchy) ---
def distant(name, dur, lp, thump_f, tail_g):
    n = int(SR * dur)
    crack = mul(lowpass(noise(n), lp), env_exp(n, 20))
    echo = at(scale(mul(lowpass(noise(n), lp * 0.6), env_exp(n, 9)), tail_g), 0.16)
    echo2 = at(scale(mul(lowpass(noise(n), lp * 0.45), env_exp(n, 7)), tail_g * 0.55), 0.34)
    save_peak(name, mix(scale(crack, 0.9), scale(thump(thump_f, dur, rate=11), 0.8), echo, echo2), 0.85)
distant("shot_distant_ar", 0.85, 0.055, 78, 0.42)
distant("shot_distant_heavy", 1.15, 0.040, 58, 0.55)
distant("shot_distant_smg", 0.60, 0.075, 98, 0.32)

# --- lobby music: original 16 s loop, Dm - Bb - F - C pad + pluck motif
#     + soft pulse. Every part is bar-quantised so the loop is seamless. ---
def _pad(freq, dur):
    n = int(SR * dur); out = []
    for i in range(n):
        t = i / SR
        a = min(1.0, t / 0.7) * min(1.0, max(0.0, (dur - t) / 0.7))
        v = (math.sin(2*math.pi*freq*t) + 0.55*math.sin(2*math.pi*freq*2*t)
             + 0.28*math.sin(2*math.pi*freq*3.01*t))
        out.append(v * a * 0.30)
    return out
_chords = [(146.83, [293.66, 349.23, 440.00]),   # Dm
           (116.54, [233.08, 293.66, 349.23]),   # Bb
           (174.61, [349.23, 440.00, 523.25]),   # F
           (130.81, [261.63, 329.63, 392.00])]   # C
_parts = []
for bar, (root, notes) in enumerate(_chords):
    at0 = bar * 4.0
    for f in notes:
        _parts.append(at(_pad(f, 4.0), at0))
    _parts.append(at(scale(tone(root, 3.9, 0.55, "sine"), 0.55), at0))
    _parts.append(at(scale(tone(root * 2, 1.8, 1.1, "sine"), 0.22), at0 + 2.0))
    for beat in range(8):  # soft pulse, 2 per second
        _parts.append(at(scale(thump(64, 0.16, 26), 0.34 if beat % 2 == 0 else 0.18), at0 + beat * 0.5))
        _parts.append(at(scale(click(0.025, 0.5, 260), 0.10), at0 + beat * 0.5 + 0.25))
_melody = [(587.33, 0.0), (440.00, 1.0), (523.25, 2.0), (698.46, 3.0),
           (587.33, 4.0), (466.16, 5.5), (587.33, 6.5),
           (698.46, 8.0), (880.00, 9.0), (698.46, 10.5), (523.25, 11.5),
           (659.25, 12.0), (523.25, 13.5), (587.33, 14.5)]
for f, d in _melody:
    _parts.append(at(mix(scale(tone(f, 1.15, 3.4, "tri"), 0.34),
                         scale(tone(f * 2, 0.7, 5.0, "sine"), 0.10)), d))
_music = mix(*_parts)[:int(SR * 16.0)]
_fade = int(SR * 0.006)
for i in range(_fade):
    _music[i] *= i / _fade
    _music[-1 - i] *= i / _fade
save_peak("lobby_music", _music, 0.72)

# --- balance pass: lift quiet legacy clips to a common ceiling so call
#     sites' dB values mean the same thing on every clip ---
import array as _array, wave as _wave
for _name, _target in [("ads_in", 0.72), ("ads_out", 0.72), ("jump", 0.72),
                       ("hurt", 0.82), ("prone_crawl", 0.70),
                       ("footstep_dirt1", 0.78), ("footstep_dirt2", 0.78),
                       ("footstep_grass1", 0.78), ("footstep_grass2", 0.78),
                       ("ambient_wind", 0.55)]:
    _path = os.path.join(OUT, _name + ".wav")
    with _wave.open(_path, "rb") as _w:
        _frames = _w.readframes(_w.getnframes())
    _a = _array.array("h"); _a.frombytes(_frames)
    _peak = max(1, max(abs(x) for x in _a)) / 32767.0
    save(_name, [x / 32767.0 * (_target / _peak) for x in _a])
print("v0.5.0 sounds done")
