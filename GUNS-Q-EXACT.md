# Child Q — weakest guns exact looks (12 Dec, no commit/version)
Own procedural only. Real photos internal reference
(`reference/guns-real/`, sources wahan) — game assets mein nahi.
AKMN account/model parent browser pending — is round mein nahi laga.

## Kya badla
- **P-Uzi 52 → ~68%**: full-size Uzi (extended stock) galat tha.
  Micro UZI rebuild 0.475 m: stock folded down, 2 stamped receiver
  ribs, A/F/S selector plate, ribbed grip panels, mag through grip,
  bara trigger-guard loop, compensator slots, tall ear sights.
  grip/fore fracs re-measured (0.317/0.610), fore_dist 0.154 m.
- **P-249 55 → ~66%**: two-tone grey receiver plates, heat-shield
  top vent holes, angled carry handle + grooves, stock cheek swell,
  barrel steps, belt 8 brass rounds + tips, box straps.
  **LMG stand fore reach fix**: fore_frac 0.591→0.540, stand preset
  gun qareeb/ooncha — lh_fore **0.125 m → 0.015 m** measured.
- **P-47 58 → ~66%**: silver bolt carrier port mein, palm-swell
  handguard, mag spine ribs, stock wrist taper, bakelite grip garam.
- **P-SKS 60 → ~72%**: pistol grip GALAT tha — one-piece wood stock
  + wrist, flush fixed mag, silver bolt carrier, leaf sight, gas
  tube, folded silver bayonet, cleaning rod, cross-bolt. X-checkering
  hata di (real SKS par nahi hoti).
- **Texture/surface**: procedural tex 160→256, laminated wood grain
  bands + knots, metal blotch/scratch/scuff, polymer stipple.
- **Finger wrap pistol/melee**: grip curl 1.25/1.20 → **1.50**
  (lobby + match), wrist weight 0.55 → 0.88 single-hand.

## Proof
- Harness `dev_v58_gunsq` (1920): before/after armory+lobby+stand
  har gun — `screenshots/v58q-{before,after}-{armory,lobby,stand}-*.png`
- Compare (real upar, ours neeche, internal):
  `screenshots/v58q-compare-{wasp,buzzsaw,bear,kite}.png`
- Stand measured after: wasp lh_fore 0.012, buzzsaw 0.015,
  bear 0.014, kite 0.011; rh_grip ~0.02 sab.
- Blender rebuild 4 GLB exit 0; Godot import exit 0, 0 ERROR.
- Honest: lobby/stand shots mein character body invisible hai —
  parallel character child ka mid-rework asar (cap/backpack sirf);
  gun position/measurements sahi hain, body proof coordinator
  character fix ke baad rerun kare. Armory big shots saaf hain.
- 100% procedural se nahi hoga; sab se bara jump ab bhi licensed
  exact model (AKMN pending) se aayega.
