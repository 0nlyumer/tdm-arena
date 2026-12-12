# TDM Arena child CF — gameplay/LAN QA audit (13 Dec 2026)

Scope: naye character (BY–CE) + gun (BZ/CB, CC chal raha tha)
assets ke saath regression — sim seeds, collision/route/touch/UI
harness, LAN stance/NaN guard, lobby grip/height, gun
attach/LOD/shared_tex load. **No commit/push/release/version.**
Live Content v12 (v5.10 APK), phone test pending — kuch bhi
phone-proven claim nahi. Character/gun builder files nahi chhuay
(CC concurrent). Sab heavy runs sequential (CC ke Blender/Godot
runs ke beech intezar karke; collision/route par CC import ka
halka overlap hua, dono saaf pass).

**Natija: koi gameplay bug nahi mila, koi fix nahi laga.** Sirf
naya CF asset harness add hua (neechay).

## Asset audit (naya harness + GLB python audit)

Naya `project/tests/cf_asset_test.gd/.tscn` (273 checks,
`tests/*` export presets mein excluded hai, pack mein nahi
jayega): 18 weapons × LOD0/1/2 load+instantiate, mesh/AABB sane
(max dim 0.15–1.5 m), LOD AABB parity LOD0 se <0.02 m har dim,
har gun par kam az kam aik albedo texture Godot mein resolve
(shared_tex URI/import toota ho to fail); chars 0–9 model load +
`CharacterLook.apply` + idle height; chars 5–9 + soldier LOD1/2
load; lobby grip char5/9/1 (CA metric). Do dafa chalaya
(logs/cf-asset.log, cf-asset2.log) — **273/273, 0 SCRIPT ERROR
dono dafa**. Doosri dafa is liye ke CC ne beech mein
bolt/kite/scarl LOD0 embedded (3.4/5.1/6.7 MB) se shared_tex
external (0.50/0.50/0.75 MB) kar diye — external versions bhi
Godot mein texture-resolve pass.

Python GLB audit (logs/cf-glb-audit*.log, 66 GLB: 18 gun LOD0 +
36 gun LOD + 6 char + 12 char LOD): sab parse, koi
`extensionsRequired` nahi (Draco/meshopt nahi), har external
image URI disk par maujood + `.import` maujood, shared_tex sab
`.import` mein `mipmaps/generate=true`. LOD AABB LOD0 se mm
level par match. CC ke pump rebuild se pump AABB height
0.178→0.152 m hui (LOD bhi saath), grip fractions CC ke scope
mein hain — attach harness phir bhi pass.

## Lobby grip / height (CF harness)

| char | R palm | L palm | L thumb axis | sway clear_min |
|---|---|---|---|---|
| 5 | 6mm | 8mm | 23mm | 0.20–0.21m |
| 9 | 6mm | 8mm | 23mm | 0.17–0.20m |
| 1 | 6mm | 27mm | 26mm | 0.19–0.20m |

Char5 CA final (6/9mm, thumb 25mm, sway 0.219) ke qareeb —
BY–CE se grip regress nahi. **Observation (bug nahi, fix nahi
kiya — character scope):** char1 (soldier rig) left palm 27mm
hai, char5/9 ke 8mm se zyada; CA ne sirf char5 naapa tha, ye
purana soldier-rig farq lagta hai, BY–CE se naya nahi.

Height (idle AABB, model_scale applied, sole ~0 sab):
char0 1.738, char1–4 1.617–1.650, char5–9 1.595–1.606 m.
Koi float/sink nahi, chars aapas mein consistent.

## QA harness (logs/cf-*.log, sequential + timeout)

- Import clean, 0 SCRIPT ERROR (cf-import.log).
- QA UI **34/34**, touch **72/72**, collision **38/38**,
  route **111/111** — sab exit 0, 0 SCRIPT ERROR.

## Bot-stuck sweep — 6 naye seeds target10

BS ke baad kul 43 seeds thay; CF naye gap-fill
31/36/37/38/39/40 (kul **49 seeds**):

| seed | FINAL | t | stuck | hold |
|---|---|---|---|---|
| 31 | 10-9 | 51s | 1 | 2 |
| 36 | 7-10 | 55s | 0 | 0 |
| 37 | 10-6 | 40s | 0 | 2 |
| 38 | 10-8 | 45s | 0 | 1 |
| 39 | 10-5 | 34s | 0 | 0 |
| 40 | 5-10 | 46s | 0 | 1 |

Seed31 pehla run stuck=1: Viper (sniper, marksman) t=14
`combat_still`, pos (25,0,0), vel=5.4, stuck_eps=0 — bot chal
raha tha, position window mein still parha. **Rerun saaf:**
10-5, stuck=0, hold=0. Ye wohi timing-variable pattern hai jo
seed12/14/27 par pehle aaya — asal phansa bot nahi. Dono logs
rakhe hain (cf-sim-seed31-t10.log + -rerun.log). Bot movement
code nahi chhua.

## LAN (WebSocket, logs/cf-lan*.log)

- Stance pair host **23/23** + client **28/28**, 0 SCRIPT
  ERROR; BS retry asal mein fire hua:
  `STANCE_RESEND seq=4 try=1 stance=crouch`, rapid toggle
  acked retries=1.
- BK pair (NaN guard) host **16/16** + client **4/4**, 0
  SCRIPT ERROR; `NaN poison host par nahi phaila
  host_sanitize_count=0` (BT self-heal, NaN pohoncha hi nahi),
  koi player NaN nahi hua.

## Files changed (mine)

`project/tests/cf_asset_test.gd`, `project/tests/cf_asset_test.tscn`,
ye doc. Gameplay/character/gun code nahi chhua. No commit.

## Gaps

- CC guns abhi chal raha tha: audit snapshot hai — CC ke baad
  walay guns (twin/pistol/longshot/buzzsaw waghera jo bhi
  baqi) is audit mein purani halat par pass hue; CC khatam
  honay par CF harness aik dafa phir chalana kaafi hoga
  (273 checks, ~40s).
- Char1 left palm 27mm (oopar) — character round ka faisla.
- Phone test baqi: Content v12 background delta, touch/gyro/
  FPS/heat, LAN ENet asal phone par, characters 100% gate.
- PCK export par shared_tex dependency CB gap barqarar —
  release round mein export-pack check lazmi (CF ne sirf
  import/load verify kiya).
