# Child GI — Guns: groove concave, guard juda, thumbhole embedded, wheel/cap/spacer

Date: 2026-12-14/15. GG ke honest gaps par hamla, weakest 3 pehle:
marksman checker depth + groove flat dark (62), crossbow guard
corner knob (63), P-AWM thumbhole seam/void + wheel numbering +
grip cap + butt checker strip (66). Scope/rim/cap micro route nahi
chhuay. No commit/release/version. Live APK v5.11.0/code61 +
Content v15 barqarar (export-pack sirf /tmp check, phir delete;
version.json nahi chhua, staged 0). Updater/lobby/cloud aur
character files nahi chhuay. Heavy runs sequential, process/RAM
gate ke saath (aik marksman build GH godot run ke saath overlap
ho gaya tha, RAM avail 604MB, build phir bhi theek; baqi runs
slot-free par).

## Root-cause measure (pehle, phir tweak)

GG-after shots par ROI scan (`tools_src/gi_measure.py`,
logs/gi-measure-before.log):
- Marksman groove row lum centre mein har row **17 flat** — concave
  shading zero, flat dark plate. Checker lum_sd 13.2 dotted plate.
- Crossbow guard posts rail se **7–10px floating** (front col gap
  233–239, rear 236–245), corner disc r5.2mm bar half-thickness
  3.5mm se bara = knob protrusion. Grip panel host-mat mein ghula.
- P-AWM thumbhole fillet host kinare par khatam: spike tip void
  mein, seam frame, void fill 0.863. Cheek wheel par scope turret
  numbering "2 4 6 8 10 12" — root cause `knob_y` helper har knob
  par numbering chipkata tha. Grip cap 45mm slab grip footprint
  36mm se bara + GunRubber grey. Butt spacer GunBakelite = checker
  strip butt kinare par.

## Kya kiya (visible fix)

Sirf 3 guns rebuild (marksman/longshot/crossbow, detail_v41).
Baqi 10 guns + 5 attachments untouched. Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard`
→ fresh `--import` → harness.

1. **Marksman groove concave channel** — flat dark capsule prism →
   walnut concave grid channel (10×3, kinare stock satah par,
   darmiyan 2mm gehra, siron par capsule taper blunt). Row lum ab
   33.6 / 56.3 / 55.6 / 76.8 — asal gradient, black slot khatam.
   **Checker carved grid naapa aur wapas liya:** diamond grid
   (forend 15×3, wrist 7×5, peak/valley + vcol AO) teen iteration
   mein diagonal slash-vent parha (walnut taupe plate sd 2.5,
   bakelite par bhi slash, checker ROI sd 11.3 lekin shape vent
   jaisi) — GG 3-strip bakelite field wapas, jo dotted lekin
   checkering parhta hai (ROI numbers GG exact wapas: mean 36.8,
   sd 13.2). Asal carved diamond ko finer grid chahiye jo tri
   budget mein nahi — honest gap barqarar. Funding: groove +48,
   bolt knob sphere 15×11→14×10 (centre 0.3mm shift, AABB wahi),
   barrel/receiver seg trim; tri delta 0.
2. **Crossbow guard juda + corner flush + panel dark** — dono guard
   post rail body ke andar tak lambay (front col ab musalsal
   150–494, gap band), corner disc r5.2→3.5mm bar se flush (knob
   khatam, corner dark_frac 0.714→0.672 / 0.727→0.683). Grip/fore
   panel GunEyecup dark inset (pehle GunRubber try kiya — grey
   plate parha, EV specular floor; eyecup metallic dark theek),
   ribs panel andar, panel ab parhta hai. Tri delta 0.
3. **P-AWM thumbhole embedded + wheel/cap/spacer** — fillet hex
   profile host (spine/butt/bar/grip) ke andar ghusa hua, sirf arc
   boundary void mein; spike/seam tip khatam, void fill
   0.863→**0.819**, light_frac 0.207→0.199. `knob_y` mein
   `numbering=False` cheek wheels par (wheel edge_frac
   0.063→0.043 / 0.060→0.039, numbering gayi, tick/slot baqi).
   Grip cap 45×37 GunRubber slab → 37×34 GunEyecup footprint flush
   (cap ROI dark_frac 0.056→0.258). Butt spacer bakelite →
   GunEyecup plain (strip dark_frac 0.128→0.339, checker gaya).
   Funding: fillet +32, numbering −48, bore seg +16. Tri delta 0,
   bahari AABB/grip point wahi.

## Numbers (measured)

LOD0 kul **0 tris** (marksman 16,128, longshot 21,378, crossbow
18,742 — teeno exact; baqi files baseline exact). LOD tris bhi
exact (marksman 8,223/4,192, longshot 10,900/5,555, crossbow
9,557/4,871). Shared kul **5,999,830 B exact**, 53 files.
Harness PASS diff GG se sirf aik line: longshot shared tex resolve
ok=17→16 (butt spacer bakelite gaya, shared set bytes/files wahi,
null=0). AABB/grip teeno exact (marksman 1.113×0.196×0.099 grip
0.216, longshot grip 0.22, crossbow 0.888×0.207×0.728 grip 0.36).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**gi-after 130 PASS, fails=0** (logs/gi-after.log). Fresh
`--import` clean, 0 SCRIPT ERROR (logs/gi-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood, **COLOR_0 nongrey=0 sab mein** (logs/gi-qa.log).
Screenshots: `screenshots/v88ew-gi-after-*.png` (204), compare 13
guns + standalone: `v88ew-gi-compare-{13 guns,standalone}.png`
(wide 1920, before asal gg-after, crossbow top + marksman/longshot
stock rows samet), close crops
`v88ew-gi-crop-{marksman,crossbow,longshot}-compare.png` — dekh
kar tasdeeq: groove concave walnut channel, checker GG field
wapas, guard rail se juda knob gaya panel dark, thumbhole spike
gaya arc gol, wheel numbering gayi, grip cap dark flush, butt
strip plain dark, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/gi-content-check.pck` — pack
154,367,984 B, log mein shared_tex entries 53 lines, tex_bakelite
6 lines. PCK delete, Content v15/version nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Shape/silhouette badlav hai lekin category band wahi — +1 ka dawa
nahi, defect-fix par number nahi barhta. Checker route fail hua
aur wapas liya, is liye marksman par khaas taur par koi dawa nahi.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (GG) | untouched | **70% barqarar** |
| bear P-47 | 69 (GG) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (GG) | untouched | **68% barqarar** |
| falcon P-SCAR | 67 (GG) | untouched | **67% barqarar** |
| longshot P-AWM | 66 (GG) | thumbhole embedded + wheel/cap/spacer | **66% barqarar** |
| crossbow | 63 (GG) | guard juda + corner flush + panel dark | **63% barqarar** |
| marksman P-98 | 62 (GG) | groove concave, checker revert | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Marksman checker ab bhi dotted plate hai (sd 13.2 GG waisa hi);
  carved diamond grid is tri budget mein slash-vent banta hai —
  asal hal finer grid (nx22/nz5 class, +400 tris) ya normal-map
  dobara design hai, dono is round ke scope se bahar thay. Groove
  concave hai lekin siron par halki nok ab bhi parhti hai aur
  bottom highlight tez hai.
- Crossbow guard ab juda hai lekin U shape ab bhi square-ish hai
  (bevel bar, asal gol tube nahi); rear post column measure mein
  halka gap dikhta hai jo raked post ki wajah se column miss hai,
  crop mein post rail/stock junction se juda parhta hai. Panel
  dark inset hai lekin flat hai, stipple sirf texture par.
- P-AWM thumbhole arc gol hai lekin fillet side face recessed
  (38mm vs spine 43mm) seam halki dikhti hai; void ab bhi bara
  hai (fill 0.819). Cheek wheel tick/slot baqi hai; stipple sirf
  normal map par. Longshot shared tex resolve 17→16 (bakelite
  spacer gaya) — shared bytes/files exact hain lekin resolve
  count badla hai, parent note kar le.
- Scope rear core oval / rim line / glint / cap — FT wali hadain
  barqarar, is round mein nahi chhuay. Mag spine host-mat
  armory distance par ghulna bhi barqarar.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi;
  screenshots/reference staged nahi (staged 0).

## Agla qadam

Groove flat, guard floating/knob, thumbhole spike, wheel
numbering, grip cap slab, butt checker strip — chhe defect band.
Agla ho to: marksman checker finer carved grid tri budget ke
saath / normal redesign, crossbow guard asal swept tube, AWM
thumbhole moulded rim flush, baqi guns (falcon/buzzsaw/bear/
viper) mag spine host-mat usool par, ya phone touch/gyro/FPS
gate — sab parent/Omer par.
