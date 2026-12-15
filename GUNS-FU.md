# Child FU — Guns: mag/limb spine detail (weakest 3), checker inner

Date: 2026-12-14. FT ke baad scope micro-defects measured limit par
thay (rim/cap route dobara nahi chhuay). FT ka agla qadam "mag spine
detail boxes" weakest guns par: marksman P-98 (62), crossbow (63),
longshot P-AWM (66). No commit/release/version. Live APK
v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp check,
phir delete; version.json nahi chhua, staged 0). Updater/lobby/cloud
aur character files nahi chhuay. Heavy runs sequential, RAM/process
gate ke saath (FS/FW/FX character rounds concurrent; har heavy batch
se pehle check, char godot active ho to intezar).

## Root-cause measure (pehle, phir tweak)

FT-after close shots par ROI scan (`tools_src/fu_measure.py`,
logs/fu-measure-before.log): longshot mag spine band edge_frac
**0.0148** vs poora mag 0.0290 — spine plain hai, ribs sirf
horizontal loft se hain. Crossbow limb top/bottom edge_frac
**0.0111/0.0115**, dark_frac 0.96 — top view mein limb plain black
paddle. Marksman floorplate edge 0.0542 lekin flat grey strip;
wrist checkering panel edge 0.0302, dark 0.442 — frame bakelite
checker carbon-sticker parhta tha, inner walnut khaali.
Pehla test DK (kala) spine boxes: spine band edge 0.0197, dark
0.043→0.246 — lekin close crop mein dashed kaalay slot parhtay
thay, stamped rib nahi. Is liye final host-material ribs (mag
steel / limb / metal-mid) — roshni/shading se parhtay hain, painted
slot nahi. Honest: final edge numbers DK test se kam hain, visual
read behtar hai.

## Kya kiya (visible fix)

Sirf 3 guns rebuild (marksman/longshot/crossbow, detail_v41).
Baqi 10 guns + 5 attachments untouched (QA size/tris baseline exact).
Pipeline wahi: builder → `bz_postprocess.sh` → shared externalize
`--discard` → LOD regen (collapse 0.51/0.26) → LOD postprocess →
externalize `--discard` → fresh `--import` → harness.

1. **Marksman floorplate spine** — dono taraf longitudinal spine +
   4 transverse stiffeners (10 bevel-0 boxes, 120 tris, metal-mid).
   Floorplate ROI edge **0.0542→0.0599**. Wrist checkering
   inner/frame ulta: checker ab panel bharta hai, frame walnut
   stock mein ghulta hai; checker ROI dark 0.442→**0.243**, edge
   0.0302→0.0155 (sticker kinara gaya). Funding: bolt knob sphere
   20×14→18×12, disc hole seg 10→11 (exact balance).
2. **Longshot mag spine** — segmented vertical stiffener dono
   taraf, body mag 4×2 + ext mag 6×2 (20 boxes, 240 tris, mag
   steel). Spine ab horizontal ribs ko kaat'ti hui stamped line
   parhti hai, witness holes spine par baithtay hain. Final
   spine-band edge 0.0130 (host-mat; DK test 0.0197 tha lekin slot
   read tha — upar root-cause). Funding: knob 20×14→18×12,
   barrel/brake/recv-top/bolt/bipod/monopod seg trims (smooth
   shading, silhouette wahi).
3. **Crossbow limb spine** — har split limb top par longitudinal
   spine + 3 transverse limb bands per side + fore-grip side spine
   (12 boxes, 144 tris, limb/polymer host-mat). Limb ROI edge top
   0.0111→**0.0113**, bottom 0.0115→**0.0145**; top view mein
   paddle par seam/spine read aata hai. Pehle band top AABB
   +3mm (0.207→0.210) pakra gaya, band centre neechay karke
   AABB exact wapas. Funding: cam/groove 32→28, hub 18→14,
   dampener 16→12, limb bolt 16→14.

## Numbers (measured)

LOD0 kul **0 tris** (marksman 16,128, longshot 21,378, crossbow
18,742 — teeno exact; baqi files baseline exact). LOD collapse
variance: marksman lod1 +1 (8,222→8,223), longshot lod1 +1
(10,899→10,900), crossbow lod1/lod2 exact (9,557/4,871). Shared
kul **5,999,830 B exact**, 53 files. Harness PASS lines FT-after
se **byte-identical diff khali** (AABB/grip rh 0.050 samet).

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**fu-after 130 PASS, fails=0** (logs/fu-after.log). Fresh
`--import` clean, 0 SCRIPT ERROR (logs/fu-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood, **COLOR_0 nongrey=0 sab mein** (python QA
`tools_src/fu_qa.py`, logs/fu-qa.log). Screenshots:
`screenshots/v88ew-fu-after-*.png` (204), compare 13 guns +
standalone: `v88ew-fu-compare-{13 guns,standalone}.png` (wide
1920, before asal ft-after) — close crop dekh kar tasdeeq:
floorplate spine, checker panel bhara hua, mag spine segments,
limb seams, rainbow kahin nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/fu-content-check.pck` — pack
154,360,832 B (FT 154,357,232 se +3,600; character/other rounds ke
concurrent badlav bhi pack mein hain), log mein shared_tex entries
53 lines, tex_bakelite 6 lines. PCK delete, Content v15/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Detail addition par +1 ka dawa nahi — category wahi rehti hai,
spine detail akeli band nahi badalti.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (FT) | untouched | **70% barqarar** |
| bear P-47 | 69 (FT) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (FT) | untouched | **68% barqarar** |
| falcon P-SCAR | 67 (FT) | untouched | **67% barqarar** |
| longshot P-AWM | 66 (FT) | mag spine | **66% barqarar** |
| crossbow | 63 (FT) | limb spine/bands | **63% barqarar** |
| marksman P-98 | 62 (FT) | floorplate spine + checker | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Mag/limb spine host-material hai — close crop mein halki parhti
  hai, armory distance par taqreeban ghul jati hai; DK version
  zyada wazeh tha lekin kaalay slot parhta tha, is liye chhora.
- Crossbow limb ab bhi bara flat paddle hai; spine/bands seam
  dete hain, limb taper/cam detail wahi purani had par hai.
- Marksman checkering panel ab bhi rectangular recess hai, asal
  stock par carved checkering jaisa kinara nahi.
- Scope rear core oval / rim line / glint / cap — FT wali hadain
  barqarar, is round mein nahi chhuay.
- Do lod1 +1 collapse variance (marksman, longshot). LOD0 0 tris
  exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi;
  screenshots/reference staged nahi (staged 0).

## Agla qadam

Mag spine detail weakest 3 par lag gayi, checker sticker ghula.
Agla ho to: baqi guns (falcon/buzzsaw/bear/viper) mag spine isi
host-mat usool par, ya phone touch/gyro/FPS gate — sab
parent/Omer par.
