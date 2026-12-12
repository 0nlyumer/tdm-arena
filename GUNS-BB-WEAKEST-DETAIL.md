# Child BB — weakest guns detail round (2026-12-12)

Scope: AV ke baad sab se kamzor — P-249 (receiver slab-read), P-AWM
(thumbhole trapezoid), plus ~72–74% walay P-Uzi, P-SKS, P-1897.
**No commit/push/release, version.json untouched.** AKMN pending —
koi attempt nahi. Vest Lv2 fixed — nahi chhua. Lobby/map untouched.
AV view_scale barqarar (koi scale change nahi).

## Kya badla

### P-249 buzzsaw ~75 → ~79%
- Receiver: bara grey slab khatam — teen segmented stamped panels
  (gehra steel), rivet row, recessed slot/rib (GunDetailDark), step +
  seam, side mag port, selector.
- Feed cover hinges + ribs; heat shield gol profile, slots recessed
  gehre; carry-handle grooves flush (spikes khatam).
- Belt box canvas texture + seam/patch; stock cheek swell + buttpad
  ribs; grip ribs.

### P-AWM longshot ~75 → ~79%
- Thumbhole trapezoid → gol oval: butt/spine/bar/grip pillar sab
  multi-point curve profiles, hole bara, palm-swell pillar (grip x wohi).
- Cheek riser rounded; receiver gol top + pins/safety/mag-release;
  forend gol chassis, vents/grooves recessed gehre.

### P-Uzi wasp ~72 → ~77%
- Receiver stepped + cover seam; stamped ribs recessed gehre
  (halki stripes khatam), pins; selector plate dark, marks engraved
  (safed squares khatam); cocking knob knurl, rear dial chhota dark.
- Grip panel dark ribs flush; stock struts dark steel; mag witness
  holes + slim dark baseplate.

### P-SKS kite ~72 → ~78%
- Stock gol comb/wrist profile; receiver gol cover, bolt carrier
  strip, pins, safety lever, stock bolt; barrel blued dark (silver
  nahi); handguard vents gehre; bayonet fuller.
- **Body rail hata kar attach_scope_4x group mein** — bare SKS par
  rail nahi, scope lagay to rail saath aati hai.
- Trigger guard rear post (L-shape khatam).

### P-1897 pump ~74 → ~78%
- Stock gol profile + wrist checkering; receiver gol top + pins +
  loading port; barrel blued taper do hisso mein (silver nahi);
  corncob gol ribs + gehre grooves; trigger guard rear post.

### Skin finish (touched guns)
- Wood texture: wavy cartoon grain → seedhi bareek grain (warp kam).
- Metal texture: machining lines + engraving-dark specks jode
  (scratch families AV walay barqarar).
- Naya material `GunDetailDark` (near-black recess) — naam mein
  DetailDark hai is liye skin system isay "dark" role deta hai,
  pattern recess par nahi chadhta. Baqi material naam wohi.

### Grip fractions exact re-measure
Bilkul nahi badle: buzzsaw .262/.540, longshot .220/.462,
wasp .317/.610, kite .310/.630, pump .340/.662. AABB lambai
identical (1.040/1.253/0.468/1.023/1.025 armory); pump height
.177→.147 (default overlay knobs ab bare par nahi dikhte).
Stand rh_grip .050–.051, lh_fore .052–.056 (before jaisa).

### Attachment overlay check
Harness `--mode=attach`: bare par visible attach nodes = [] (paanchon),
full par sab slots visible (scope/holo, suppressor, ext mag, grip,
laser, stock riser/pad) aur screenshots mein sahi jagah baithe hain
(kite scope rail par, pump holo receiver par). fails=0.

### LOD
5 guns regenerate: LOD1 52.7–58.0%, LOD2 27.7–33.0% tris.
Fitted optic/attach node LOD1+LOD2 dono par harness-verified.

## Verification
Harness: `project/scripts/dev_v65bb_guns.gd` +
`project/scenes/dev_v65bb_guns.tscn` (`--tag=before|after`,
`--mode=guns|attach`).
- Before: armory+stand 10 shots, stand PASS paanchon (2 harness-check
  ghaltiyan theen — Uzi lambai, pump optic — theek kar dein).
- After: **fails=0**, attach **fails=0**, import clean
  (logs/bb-import2.log, 0 SCRIPT ERROR; pehle import mein parallel
  char child ke transient parse errors thay, BB files se nahi).
- Screenshots 35: `screenshots/v65bb-{before,after}-{armory,stand}-*.png`
  (20), `v65bb-after-attach-*-{bare,full}.png` (10),
  `v65bb-compare-{buzzsaw,longshot,wasp,kite,pump}.png` (5).
- Visual check khud: paanchon after armory + kite/pump attach-full.

## Honest gaps
- 100% procedural se nahi hoga; P-249 stock ab bhi wedge-read hai,
  P-AWM thumbhole gol hai lekin asal se chhota hai, receiver panels
  ab bhi flat hain (stamped depth texture se nahi aati).
- Attach-before shots nahi mil sakay (parallel child parse errors se
  run timeout) — bare/full sirf after ke hain; overlay jagah after
  mein verified hai.
- Vest damage Lv2 fixed hi hai (Omer faisla pending). Phone
  touch/gyro/FPS test nahi hua.
- Sirf gun builders (v36/v38/v40), 5 gun GLB+LOD+tex, harness chhue.
