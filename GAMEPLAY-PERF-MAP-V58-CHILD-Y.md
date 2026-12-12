# TDM Arena child Y — gameplay/perf/map polish v5.8 (12 Dec 2026)

Scope: v5.8.0 (APK 123,552,077 B) par safe draws/VRAM trim, map/lobby
phone tier, bot/movement/feel audit, QA sim. **Placement exact raha**
(map element koi move/resize nahi), **lobby1 warehouse + bag A final
lock** (design/placement untouched; sirf render-cost tier gating).
No commit, no version bump. Parallel char/gun children ke files
(character_look/weapons/grip) untouched.

## VRAM trim (ETC2, face/hair lock)

Child R ki darmiyani raah apply ki: sirf clothing/body textures ETC2,
face/hair/iris/sclera lossless rahe (lobby close-up quality safe).

| Texture | Pehle | Ab | VRAM |
|---|---|---|---|
| vit_pants5 2048 no-mip | mode0 | ETC2+mip, cap 1024 | 16.0 -> 1.33 MB |
| vit_tank5/sleeve5/corset5/skin5 1024 no-mip | mode0 | ETC2+mip | 4.0 -> 1.33 ea |
| mh_skin1-4 1024 | mode1 | ETC2 | 5.33 -> 1.33 ea |
| map_preview 960x540 no-mip | mode1 | cap 512 + mip | 1.98 -> 0.37 MB |

Measured (dev_v57_perf harness, 8-bot frozen, same session style):
**texMB har tier par -36.1 MB** — Smooth 182.9->146.8,
Balanced 187.1->151.0, HD 191.9->155.8, HDR/Ultra 193.9->157.8.
vidMB bhi -36.2. Draws lane/interior identical (Balanced lane 363,
interior 449->450); overview/spawn farq bot-pose noise hai
(prims bhi upar-neeche), census surfaces 2406->2404 parallel char
kaam se. Screenshots `screenshots/v57-v58y-{before,after}-*.png`.

APK trade (export verify neeche): ETC2 disk par lossy se bara hai;
vit group APK mein jeetta hai (pants 1.90->~0.7 MB), mh_skin1-4
haarta hai (0.11->~0.67 ea). Net APK delta export se measured —
coordinator faisla agar APK size VRAM se zyada ahem ho to mh_skin
revert karne se +16 MB VRAM wapas, APK ~-2.2 MB.

NOT taken (APK/VRAM ratio kharab ya lock): char_* 512 clothing ETC2
(APK +~1.3 MB, resident VRAM -4..6), skin_paint/hand_skin ETC2,
sky_panorama cap 1024 (sky soft), lobby1 HDR cap (final lock),
weapon-skin normal/emissive ETC2 (inventory close-up).

## Lobby phone tier (pehle: tier ignore hota tha)

`GS.apply_graphics()` sirf root viewport chhoota hai; lobby
SubViewport apna scale/MSAA rakhta tha aur warehouse sun/glow har
tier par on thay — Smooth phone bhi full-res + 2-split 160 m shadow
+ glow render karta tha. Ab:

- Smooth: vp scale 0.65, warehouse shadow OFF, glow OFF.
- Balanced: scale 1.0 (vp pehle hi 1280x720 capped — look waisa hi,
  bag A same), FXAA on, shadow distance 160->55 m (hero 3 m,
  fog 38 m se; 55 ke baad saaya parha hi nahi jata tha).
- HD+: MSAA2 (pehle lobby par AA tha hi nahi), shadow 80 m;
  HDR/Ultra 160 m purana. Lobby MSAA 2x par capped (static scene).
- `shadows` setting ab lobby mein bhi lagti hai (pehle nahi lagti thi).
- Shadow-pass draw trim (har tier): container rails/door (13x9
  casters, main box shadow carry karta hai), crane (88 m silhouette),
  skyline buildings, chimneys, light poles, fence posts, warehouse
  doors/lintels cast OFF. Placement/design zero change.

Lobby draws ab 624 (character+UI samet, warehouse+bag A era;
Child R ka 596 purane backdrop ka tha, comparable nahi). Cast-off
se ~166 shadow-pass caster draws hate (containers 117 + crane 11 +
skyline 12 + chimneys 4 + poles 8 + fence 6 + doors 8) jab shadow
on ho; Smooth par shadow pass hi band hai. Shot
`screenshots/v58y-after-lobby.png` — warehouse yard + bag A LED
waisa hi, pants ETC2 1024 par blur nazar nahi aaya.

## Map phone tier audit (placement exact)

Map pehle se tiered hai aur sahi hai: detail dressing HD+ only
(DETAIL_MIN_TIER=2), labels 19/32 m cull (68 Label3D), Balanced
single orthogonal cascade 45 m, Smooth shadow/glow off + dust 0,
Balanced dust 0.55, clouds Smooth off, warehouse omni min_tier=1.
Is round mein map geometry/material change nahi kiya — draws ka
bara hissa players hain (lane 363 mein map merged ~48 surfaces),
map-side safe lever bacha nahi jo placement/look na chhede.

## Bot / movement / feel audit

Movement table verified code mein intact: run 4.7 / sprint 6.2 /
ADS 2.35 (4x/8x 1.6, blend-lerped) / crouch 2.6 / prone 1.2 /
backpedal x0.72 / strafe x0.88, accel 20 brake 26 (v4.8), capsule
glide (v4.9) aur bark-never-evicts-kill (v4.9) pehle se fixed —
purane gaps band hain. Bot speeds design par: route 4.9, sprint
route 5.8, combat strafe 3.4x tempo (catchable, jaan boojh kar).

Frame-spike fixes (feel = frame time phone par):
1. **Bot perceive stagger:** 7 bots aik hi physics frame mein 28 tak
   LOS raycast karte thay har 0.15 s. Ab phase name-hash se alag,
   cadence wahi (period x0.85-1.15 jitter).
2. **LOD check phase:** comment stagger kehta tha lekin init sab ka
   0 tha — ab hash phase.
3. **Foot IK raycast alternate frames:** khara banda har frame 2
   raycast; ab 30 Hz probe + cached target, amount lerp har frame.
4. **Minimap redraw 60->20 Hz:** static geometry samet ~80 canvas
   draws har frame thay; dots 20 Hz mein <1 px hilte hain. Shot-dot
   age wall-clock par kiya (throttle se age galat hota tha warna).
5. **Crosshair redraw guard:** gap 0.05 px se kam badle to redraw nahi.

## QA

- Import clean (0 ERROR/SCRIPT ERROR), ETC2 ctex export mein confirm
  (vit_pants5 etc2 0.667 MB, pehle 1.901; mh_skin1 etc2 0.667,
  pehle 0.115).
- Perf harness before/after: texMB -36.1 MB har tier (upar table),
  draws lane/interior same, overview/spawn bot-pose noise.
- Sim `--sim --target=3`: FINAL 3-1, lanes dono teams sampled
  ([7,16,8]/[8,13,7]), grenade self-dmg 0, reaction med 0.40 s.
- Route 111/111, collision 33/33, touch 64/64.
- Export-debug Android OK: /tmp/v58y-check.apk 125,395,066 B
  (v5.8 release 123,552,077 se +1.84 MB, lekin is mein parallel
  char/gun children ke changes bhi hain; mera net hissa ~+0.9 MB
  hai — vit group -1.3, mh_skin1-4 +2.23, map_preview ~0).
- Logs `logs/v58y-*.log`, shots `screenshots/v58y-after-lobby.png`
  + `v57-v58y-{before,after}-*.png`.
- Honest gaps: phone par kuch verify nahi (touch/gyro/FPS, ETC2
  asal VRAM, Smooth lobby look); lobby draws ka saaf before/after
  nahi (596 purana backdrop tha); APK delta parallel kaam se mila
  hua hai, mera hissa entry-wise hisaab hai.

Files changed (mine): `project/scripts/lobby.gd`,
`lobby_warehouse.gd`, `player.gd` (perceive/LOD/foot-IK stagger),
`hud.gd`, `minimap.gd`, 10 `.import` (vit_pants5/tank5/sleeve5/
corset5/skin5, mh_skin1-4, map_preview), ye doc. Map placement,
lobby1 placement/design, bag A: zero change. No commit.
