# Child FT — Guns FR gaps: thin rim line, rear core oval, glint shape, cap annulus

Date: 2026-12-14. FR ke honest gaps par round. No commit/release/version.
Live APK v5.11.0/code61 + Content v15 barqarar (export-pack sirf /tmp
check, phir delete; version.json nahi chhua, staged 0).
Updater/lobby/cloud aur character files nahi chhuay. Heavy runs
sequential, RAM/process gate ke saath (FS character round concurrent;
available ~0.2–1.5GB, har heavy batch se pehle check). Pehle scope_8x
test builds (ft-test1..test6, har dafa harness 130 PASS; test3 aik
comment-syntax galti par purani GLB par chala, pakra gaya, test4 mein
dobara — ft_test.sh/ft_build.sh ab Traceback par abort karte hain)
phir full rebuild.

## Root-cause measure (pehle, phir tweak)

FR after shots, sector scan (`tools_src/ft_measure.py`): rear core
edge step (.45r→.58r) kul +2.1 lekin **image-left sector +19.3**,
right −4.7, top annulus .72r lum 59.8 — core gehra disc asal mein
left/top frustum specular + vcol asymmetry hai: image-left = +y,
wahan side factor .74 (decal side −y roshan rakha tha), core diffuse
dim, annulus specular vcol se nahi ghulta. Rim line: 1px neutral
grey-white (237) bottom y980 x585–655 (bright n=82), top n=25,
surroundings (3,10,20); background (204,214,230) nahi. Glint spots
grid par 52–61 vs lens ~38–41. Cap: tex_metal tile sd med 1.9,
lekin **tex_magsteel tile sd med 8.0** (shared mein maujood) — naya
route mumkin tha, naapa gaya (neechay).
Test sabak: slope linear/chapta dome (test1/2) left step +22/+25
ulta; cone ring aur ring plane gehra (xa 0.6mm, test2/6) rim bright
n 82→279/288 safed 255 — FR xa 0.25mm optimum hai; laal-ring
diagnostic (test1) se rim line ring surface nahi, ring/wall
intersection ki 1px AA/specular hai, material badalnay se nahi
ghulti (test5 n25/82 FR exact). Glint chaura ribbon/taper naram/
rough zyada (test1/2/4/5) spots 65–78 ulta. Cap magsteel (test4):
rendered local |dx3| 4.51→4.56, median 31.7→40.0 band (32.3) se
door — texture variance annulus/mip mein ghul jati hai, route band.

## Kya kiya (visible fix)

Sirf scope-bearing 7 guns rebuild (falcon detail_v40;
marksman/longshot/buzzsaw/ridge/kite/crossbow detail_v41) +
standalone scope_2x/4x/8x. Red-dot guns, pump, pistol, red_dot,
ext_mag untouched (md5 exact verify). Pipeline wahi: builder →
`bz_postprocess.sh` → shared externalize `--discard` → LOD regen
(collapse 0.51/0.26) → LOD postprocess → externalize `--discard` →
fresh `--import` → harness. Saaray badlav
`tools_src/build_guns_v36.py` mein, **geometry bilkul wahi**
(material/vcol sirf).

1. **Rear core oval ghula** — vcol asymmetry chapti: up
   (.50+.50)→(.70+.30), side (.74+.26)→(.94+.06); GunLensRearMid
   rough .28→.34 metal .32→.26, albedo halka neechay (asym lift
   talafi). Left edge step **+19.3→+10.5**, kul +2.1→+1.3, top
   −0.7, bottom +0.7; centre lum 49.2→**52.9**, sd 6.0→4.5.
   Honest: core oval ab bhi halka parhta hai (left specular
   annulus + baked vcol, env probe/refraction nahi), lekin kinara
   aur naram, kul rear roshan.
2. **Glint leaf contrast kam** — albedo core
   (.036,.085,.190)→(.020,.050,.118), halo
   (.026,.066,.155)→(.015,.040,.098), emission .006→.005 /
   .004→.0035; geometry/rough/metal FR exact (chaura/naram
   variants naapay, ultay). Spots 52–61→**45–50**, glint zone
   sd 14.1→14.0, p90 59.4→57.8, med 41.1 wahi. Honest: extreme
   crop mein halki leaf shakal ab bhi hai, pehle se halki.
3. **Rim line had naapi, dawa nahi** — laal diagnostic, cone ring,
   xa gehra, eyecup albedo/rough, ring gehra: sab naapay. Line
   FR halat par hai (bright_frac top .002 bottom .001, n25/82
   exact), 1px intersection AA hai. Eyecup albedo
   .034→.026/rough .95→.98 rakha (andar wall halka matte, ribs
   dark_med 10.0→9.5 crushed nahi).
4. **Cap annulus had dobara pakki** — magsteel route naapa gaya,
   variance nahi barhi, median bigra; cap FR halat par wapas
   (right dark_med 31.8, dark_sd 30.0, band side 32.3/31.5,
   local variance band se oopar). Cap par vcol nahi (exporter
   COLOR_0 bug, nongrey barqarar).

## Numbers (measured)

LOD0 kul **0 tris** (7 guns + 3 scopes sab exact, baqi files
byte-size wahi). LOD tris FR se exact **siwaye aik lod2 collapse
variance +1**: buzzsaw/lmg 6,448→6,449. Shared kul
**5,999,830 B exact**, 53 files. Harness PASS lines (AABB/grip rh
0.050 samet) FR-after se **byte-identical diff khali**. Untouched
8 GLB md5 exact.

## Verification

Harness `project/scripts/dev_v88ew_guns.gd` (13 guns, standalone):
**before = FR after (130 PASS), test = ft-test1/2/4/5/6 (130×5
PASS; test3 syntax galti, dobara test4), after = ft-after
(130 PASS, logs/ft-after.log), sab fails=0**. Fresh `--import`
clean, 0 SCRIPT ERROR (logs/ft-import.log). Sab 44 GLB
extensionsRequired=none, embedded images=0, sab relative shared
URI maujood, **COLOR_0 nongrey=0 sab mein** (python QA
`tools_src/ft_qa.py`, logs/ft-qa.log, baseline
logs/ft-baseline-qa.log se diff oopar numbers jaisa).
Screenshots: `screenshots/v88ew-ft-after-*.png` (204), compare
13 guns + standalone: `v88ew-ft-compare-{13 guns,standalone}.png`
(wide 1920, before asal fr-after) — close crop dekh kar tasdeeq:
rear core naram, glint halka, rim line patli baqi, rainbow kahin
nahi.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ft-content-check.pck` — pack
154,357,232 B (FR 154,356,112 se +1,120; character/other rounds ke
concurrent badlav bhi pack mein hain), log mein shared_tex entries
53 lines, tex_bakelite 6 lines. PCK delete, Content v15/version
nahi chhua.

## Sakht rescore (sample, close crop dekh kar)

Defect fix par +1 ka dawa nahi — category wahi rehti hai.

| gun | pehle | badlav | ab |
|---|---|---|---|
| viper P-416 | 70 (FR) | untouched | **70% barqarar** |
| bear P-47 | 69 (FR) | untouched | **69% barqarar** |
| buzzsaw P-249 | 68 (FR) | rear asym/glint | **68% barqarar** |
| falcon P-SCAR | 67 (FR) | rear asym/glint | **67% barqarar** |
| longshot P-AWM | 66 (FR) | rear asym/glint | **66% barqarar** |
| crossbow | 63 (FR) | rear asym/glint | **63% barqarar** |
| marksman P-98 | 62 (FR) | rear asym/glint | **62% barqarar** |

Wasp/hornet/pistol/kite/pump/ridge isi usool par barqarar.
Pilot band se oopar ka dawa nahi.

## Honest gaps

- Rear core oval halka baqi hai — left edge step +19.3→+10.5 ghata
  lekin khatam nahi; baked vcol hai, env probe/refraction nahi,
  light angle par gradient chipka rahega.
- Eyecup patli rim line baqi hai (bright_frac .002/.001, 1px);
  cone/xa/material sab naapay, FR halat optimum hai.
- Glint leaf shakal extreme crop mein halki baqi hai, contrast
  kam hai (spots 45–50).
- Cap variance nahi barhi — magsteel texture route bhi naapa
  gaya, rendered variance wahi, annulus/mip had pakki; cap
  variance/median band ke barabar hai.
- Aik lod2 +1 collapse variance (lmg). LOD0 0 tris exact hai.
- Phone FPS/touch/gyro test nahi hua, gate baqi. Orphan extracted
  `gun_*_tex_*.png` files pack/commit scope se bahar rakhi hain
  (EL trim barqarar, dobara nahi jodi). Character/updater/other
  rounds ki files bhi working tree mein hain, is batch ke nahi;
  screenshots/reference staged nahi (staged 0).

## Agla qadam

FR ke gaps mein rear core aur ghula, glint contrast kam, rim/cap
hadain naap kar pakki. Agla ho to: mag spine detail boxes, ya
phone touch/gyro/FPS gate — sab parent/Omer par.
