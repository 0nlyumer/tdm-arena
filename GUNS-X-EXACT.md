# Child X — weakest guns exact round 2 (12 Dec, no commit/version)
Own procedural only. Real photos internal reference
(`reference/guns-real/`, sources wahan) — game assets mein nahi.
AKMN account/model parent browser pending — is round mein nahi laga,
P-47 own procedural hi aagay barha.

## Kya badla
- **P-1897 64 → ~74% (sab se bara jump)**: generic modern pump galat
  tha. Winchester 1897 identity rebuild: EXPOSED HAMMER (checkered
  spur), corncob forend 11 ribs, walnut semi-pistol wrist stock —
  alag pistol grip HATA diya, open-top receiver + bolt slide,
  takedown collar, brass bead, shell loops red hull + brass head
  (pehle lakri ke cylinder thay). X-checkering hati (asal plain hai).
- **P-249 66 → ~71%**: stock wrist curve, feed cover kala, receiver
  plate gehra grey, carry handle angled grip (horizontal tube nahi),
  heat-shield slots chhote/offset, barrel patla, flash hider slim
  dark slots, belt rounds chhote + links kale (gold-dart khatam),
  grip rake/swell.
- **P-47 66 → ~71%**: stock comb/wrist curve, dust cover kala,
  selector lever visible side par diagonal (blued), bakelite grip
  gehra + palm swell, handguard black slashes → shallow scallops,
  front-sight tower slim.
- **P-Uzi 68 → ~72%**: receiver ribs light stripes → dark grooves +
  highlight edge, selector marks chhote, fore panel flush, folded
  stock struts grip ke BAHAR se (pehle grip cross karte thay),
  grip ribs patle/kale.
- **P-AWM 65 → ~70%**: green camo blotch texture, barrel
  longitudinal flutes (rings hata), objective bell rings, thumbhole
  edge trim.
- **P-98 68 → ~72%**: walnut stock gehra, forend X-checkering hati,
  nose cap + bayonet lug + stock disc.
- **Texture**: procedural tex 256 → **512 value-noise** (per-pixel
  random sandpaper read khatam): long wood grain + laminate bands,
  blued metal blotch + sparse scratch, polymer stipple, bakelite
  swirl tex, AWM camo. UV repeat 6 → 4/m. Note: 6 GLB size barha
  (~0.65–1.3 MB each, embedded 512 tex) — content pack par ~+3 MB,
  coordinator ETC2/trim dekh le.
- **Finger wrap two-hand**: match r/l curl 1.20 → **1.38**, wrist
  weight 0.55 → 0.72; lobby 1.25 → **1.40** dono haath. Pistol/melee
  1.50 pehle se tha.
- **Fore reach**: fore_frac P-AWM 0.494→0.462, P-98 0.477→0.452,
  P-1897 0.68→0.662 (haath forend/corncob par hi rehta hai).

## Proof
- Harness `dev_v58_gunsx` (1920, `--only=<gun>` bhi): before/after
  armory+lobby+stand+hand har gun —
  `screenshots/v58x-{before,after}-{armory,lobby,stand}-*.png`
- Big compare (REAL upar / BEFORE / AFTER, 1920 wide):
  `screenshots/v58x-compare-{buzzsaw,bear,wasp,pump,longshot,marksman}.png`
  + `v58x-compare-hand{grip,fore}-bear.png`
- Stand lh_fore before → after: pump 0.039→0.016–0.023,
  longshot 0.111→0.080, marksman 0.060→0.053, bear 0.009→0.014,
  wasp 0.013, buzzsaw 0.028→0.020; rh_grip ~0.02 sab.
- Blender rebuild 6 GLB exit 0; Godot import exit 0, 0 ERROR.
- Honest: sniper lh_fore ab bhi 0.05–0.08 hai — fore_frac aur kam
  karne se haath receiver/mag par aayega; asal fix stand hold preset
  (gun qareeb) coordinator ke paas hai. Hand closeup camera body ke
  andar ghus gaya tha — finger-wrap proof curl values + stand shots
  hain, closeup compare kamzor hai. Stand character checker/skin
  parallel character child ka mid-rework hai, gun measurements sahi.
- 100% procedural se nahi hoga; sab se bara jump ab bhi licensed
  exact model (AKMN pending) se aayega.
