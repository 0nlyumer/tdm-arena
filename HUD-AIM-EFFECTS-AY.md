# HUD / AIM / EFFECTS — Child AY (Omer feedback 12 Dec 19:43, points 5,6,7,10,11)

Scope: `player.gd` (camera/aim), `hud.gd`, `hud_editor.gd`, `ui_layout.gd`,
`fx_effects.gd`, `feedback_overlay.gd` + dev proof
`project/scripts/dev_v64ay_shots.gd` (+ scene). Commit/push/release/version
nahi chhua — Content v7 delta release child karega.

## 5. TDM AIM — crosshair character par tha

**Root cause (measured):** SpringArm3D har physics frame apnay DIRECT
child ki poori local position `(0,0,hit_len)` se overwrite karta hai.
Camera par rakha `position.x = 0.62` right-shoulder offset (aur y
bob/shake) is liye kabhi apply hi nahi hota tha — character screen
centre par, crosshair usi par. Dev harness pehle run: camera ka lateral
offset player axis se **0.000 m**, head screen-x = centre-x (640/640).

**Fix:** `spring -> anchor -> _cam_offset (x shoulder) -> camera`.
Spring sirf anchor ko move karta hai; offset node direct child nahi, is
liye mehfooz. `_update_camera` ab `_cam_offset.position.x` chalata hai
(peek + wall-room factor waisay hi). ADS mein shoulder 0.62 -> 0.34
blend hota hai — poora 0.62 zoom FOV par character ko kinare par
dhakel deta tha (measured head_x 69/1280), 0.34 par head_x 327/1280,
character lower-left wazeh, crosshair saaf. Shot origin/dir pehle se
camera centre ray hai (`try_shoot`), is liye nishana = impact point.

**Proof:** hip lateral **0.620 m**, head_x 547 vs centre 640;
ADS lateral **0.228 m**, head_x 327 vs centre 640; centre-ray impact
unproject diff **0.00 px** hip + ADS dono (enemy centre ray par rakha,
ray usi ko lagi). Shots `v64ay-aim-hip-firing.png`,
`v64ay-aim-ads-firing.png` (ADS shot scope overlay ke saath hai —
default optic; alignment number dono mein 0.00 px).

## 6. Touch gesture indicator band

`LookCircles` (cam/aim drag circles) ab draw nahi hota: control hidden,
`_draw` khali, `set_look_circles` sirf state store karta hai (match.gd
contract + touch harness waisay hi). Joystick waisa hi hai — wo
control hai, gesture indicator nahi. Proof: `look_circles_hidden` PASS
+ `v64ay-touch-no-indicator.png`.

## 7. Firing / damage effects wazeh

Root cause: flash ~0.5 m quad, life 0.055–0.10 s; tracer core 0.022 m
(TPP mein shooter usay end-on dekhta hai), glow alpha 0.16; shell
4.5 cm brass; blood 6+6 particles alpha 0.55 (phone tier amount aur
0.65x kar deta hai). Sab **pooled entries par hi** barhaya — pool sizes,
zero per-shot allocation, tier gates waisay hi:

- Flash: profile flash AR 1.0->1.35 (sniper 2.1, shotgun 2.0, SMG 1.0,
  pistol 1.15, LMG 1.65, DMR/bear 1.7), quad 0.42–0.58 -> 0.55–0.72 m,
  life 0.07 -> 0.10 s (per-kind bhi), glow alpha 0.8 -> 1.0, sparks
  zyada/baray.
- Tracer: core width AR 0.022 -> 0.036 (sniper 0.052, DMR 0.048,
  LMG 0.044, SMG 0.027, pistol 0.029, shotgun 0.022), glow alpha
  0.16 -> 0.34 (sniper 0.42), core alpha 0.85 -> 0.98, head sprite
  0.16 -> 0.30 m, tail +0.04 s.
- Shell: scale x1.9, eject apex 0.22–0.34 -> 0.34–0.50 m, brass halki
  emission (andhere mein chamke).
- Blood (enemy hit): count 6 -> 11 (x strength), alpha 0.55 -> 0.85,
  size 0.14 -> 0.22, life 0.34 -> 0.45; spray size 0.045 -> 0.075.
- Apna damage: har hit par screen kinaron par surkh edge flash (pehle
  sirf low-HP vignette tha), direction arc width 7 -> 11, duration
  0.9 -> 1.15 s; hitmarker bara (len 14 -> 18, width 3 -> 4) aur
  0.34 -> 0.42 s.

Proof: `v64ay-fx-firing-blood.png` (flash/tracer wazeh),
`v64ay-fx-damage-indication.png` (edge flash + arc + hawa mein brass
shells), pool_nodes=278 (pool waisa hi).

## 10. Reload button wazeh + har gun ki sound

Root cause: layout `w92 x h62` tha aur round button ka diameter
`min(w,h)` = sirf **62 px** banta tha, caption bhi nahi tha. Ab
**88x88** (measured 92.4 px button_scale ke saath) + neeche `RELOAD`
caption, state colour: full = halka safed, kam ammo = amber, khali =
surkh, reloading = cyan (`set_weapon`). Button -> `press_reload` ->
`start_reload`: ammo full ho to trigger nahi hota (pehle se guard),
har gun ki apni `reload_sound` (bank check PASS, saari guns), empty
par auto-reload `try_shoot` mein pehle se. Cases: size/caption/
full-no-trigger/sound-per-gun/auto-on-empty PASS; button-start case bhi PASS (18/18 mein shamil).

## 11. Kill message — halki animation, jagah drag-drop

Entry pehle se killer + gun chip (icon + short name) + victim thi;
`☠ HEADSHOT` text hata kar sirf `☠` rakha — zyada explain nahi.
Animation: kill entry halka pop (scale 0.90 -> 1.0 back-ease 0.24 s)
+ fade; notes sirf fade. Jagah: `ui_layout` mein naya `killfeed`
element (default wahi top-centre, x 0.500 y 0.229, 470x140) — HUD
editor mein drag/resize/opacity sab generic editor se, position slot
mein save hoti hai, `_apply_layout` killfeed ko health/weapons ki
tarah group-scale karta hai. Editor mein KILL FEED proxy panel ke
oopar rakha hai (warna settings panel default jagah par usay dhaank
deta tha aur drag shuru nahi hota tha); select karne par panel
neeche chala jata hai.

Proof: editor proxy PASS, drag -> saved x=0.260 y=0.380 PASS, apply ->
centre (321, 270) / 1280x720 PASS. Shots
`v64ay-killfeed-default.png`, `v64ay-hud-editor-killfeed.png`,
`v64ay-killfeed-moved.png`.

## Harness numbers

- AY dev harness (`dev_v64ay_shots.tscn`, 1280x720 xvfb): hip/ADS aim
  **6/6 PASS**, rest (FX/touch/reload/killfeed-drag) **12/12 PASS** —
  kul 18/18 naye cases. VM par 4 children concurrent thay, match
  start 30–54 s, FPS ~1 — is liye runs `--only=rest` mein split kiye;
  FX shots time_scale 0.05 par liye taake 1 FPS par bhi flash/tracer
  frame mein aaye. (Ek darmiyani run mein reload-start check wait ke
  baad fail hua tha; press ke foran baad `reloading=true` measured
  tha aur final run mein wait ke baad bhi true — staging contention.)
- Touch harness **72/72 PASS** (headless, exit 0; pehle 64 tha, barh
  gaya hai) + QA UI **34/34 PASS** (headless `--qa=ui`, exit 0).

## Honest gaps

- Phone test pending: asal touch drag par indicator gayab, aim feel,
  FX visibility aur reload/killfeed drag Omer ke phone par confirm
  hoga. Desktop xvfb 1 FPS contention ki wajah se FX timing asal
  phone jaisi nahi parhi ja sakti.
- ADS proof shot scope overlay wala hai (default optic 4x); red-dot
  ADS TPP framing ka alag shot nahi liya, lekin lateral/head_x numbers
  ADS blend par hi measured hain.
- Blood screenshot mein enemy spawn-room wall ke peeche tha, is liye
  blood spray frame mein wazeh nahi — numbers (count/alpha/size)
  barhaye hain, visual confirm phone par.
- Tracer glow ab mota beam jaisa lag sakta hai qareeb se (hip shot
  mein dikhta hai) — visibility ke liye rakha hai, phone par zyada
  lage to glow alpha kam karna hoga.
