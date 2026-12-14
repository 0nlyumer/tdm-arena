# Child CT — Guns remaining rebuild + red-dot decal / bolt / mag balance

Date: 2026-12-13. CR ke honest gaps par round. No commit/release/version.
Live Content14 barqarar (export-pack sirf /tmp check, phir delete).
CS/CU character concurrent thay — heavy runs (Blender/Godot) process
dekh kar sequential chalaye. Aik dafa pgrep-text waitclear mutual
deadlock hua (doosray child ki shell command-line match), comm-based
wait par switch karke hal kiya, koi OOM nahi.

## Kya kiya

1. **Baqi 7 firearms + crossbow rebuild** (twin/longshot/buzzsaw/
   kite/hornet/pistol/pump + crossbow) — CR builder fix ab un ke
   GLB mein bhi: recess inner `GunRecessInner` mid-tone, eject bolt
   `GunBoltSilver`, scope eyecup `GunEyecup` kaala. Twin ke recess
   inner jaan boojh kar walnut/nickel hain (engraved plate), ridge/
   pistol/crossbow par bolt geometry hai hi nahi.
2. **Red-dot decal clip fix** — battery cap decal ka dayaan hissa
   chhupata tha ("TDM AREN"). In-gun `red_dot` (v36): decal
   cx-0.0055*scale, sx 0.019*scale (battery cap + recess frame dono
   se andar; pehli koshish sx 0.022 par "T" frame se kata, dobara
   theek karke 5 red-dot guns phir rebuild). Standalone
   `attach_red_dot`: centre -0.006, sx 0.026. Ab dono par pura
   "TDM ARENA" parhta hai (compare-reddot + viper fitted close).
3. **Bolt safed rectangle naram** — `GunBoltSilver`
   (0.21,0.22,0.23, rough 0.38, metal 0.25) →
   (0.145,0.152,0.16, rough 0.46, metal 0.32) worn steel tone.
4. **Mag halka balance** — CR mag asal se halka tha:
   `tex_magsteel` base (0.27,0.275,0.28) → (0.235,0.24,0.245),
   `GunMagSteel` rough 0.50→0.52, metallic 0.18→0.22. Shared
   texture replace, sab mag guns par aik saath.
5. Bolt/mag/decal teeno set par aik jaisay hon, is liye CR sample
   6 (viper/bear/wasp/falcon/marksman/ridge) + standalone
   red_dot/ext_mag bhi rebuild hue. Kul 14 guns + 2 attach,
   sab ke LOD1/LOD2 regen (collapse 0.51/0.26), pipeline wahi:
   builder/detail → `bz_postprocess.sh` → `cb_shared_tex.py` →
   LOD regen → LOD postprocess → externalize `--discard` →
   import → harness.

## Numbers (measured)

| gun | tris pehle → ab | LOD1/LOD2 pehle → ab | GLB pehle → ab |
|---|---|---|---|
| twin P-686 | 10,254 → 10,254 | 5,190/2,625 → 5,228/2,664 | 468,484 → 468,484 |
| longshot P-AWM | 21,448 → 21,448 | 10,956/5,593 → 10,936/5,571 | 937,476 → 938,076 |
| buzzsaw P-249 | 24,850 → 24,850 | 12,667/6,454 → 12,670/6,456 | 1,124,432 → 1,125,032 |
| kite P-SKS | 17,274 → 17,274 | 8,903/4,583 → 8,806/4,488 | 767,860 → 769,292 |
| hornet P-UMP | 18,190 → 18,190 | 9,348/4,801 → 9,273/4,726 | 840,844 → 840,996 |
| pistol P-92 | 10,924 → 10,924 | 5,674/2,943 → 5,568/2,837 | 510,392 → 510,280 |
| pump P-1897 | 10,074 → 10,074 | 5,163/2,644 → 5,136/2,618 | 446,396 → 447,420 |
| crossbow | 15,924 → 18,808 (+2,884) | 8,055/4,074 → 9,590/4,888 | 694,564 → 836,892 |
| attach red_dot | 2,070 → 1,990 | — | 99,932 → 102,012 |

13 firearms tris exact pehle jaisay (+0). Crossbow +2,884 is liye
ke us ka GLB CI/CM detail se pehle ka tha (CM mein crossbow chhua
hi nahi tha) — stepped recess, CI scope detail, grip ribs ab
pehli dafa GLB mein aaye. LOD0 kul 250,886 → 253,770, izafa sirf
crossbow ka. Shared kul 6,089,859 → **6,079,638 B** (magsteel
naya set), 106 files. Bare AABB 14/14 exact pehle jaisa,
grip/fore frac exact.

## Verification

Harness `project/scripts/dev_v80ct_guns.gd` + scene (CR pattern,
14 guns + standalone red-dot shot): armory, far side, top,
receiver/stock/mag close, far receiver close, attach
bare/fitted/full, fitted close crop, shared-tex check, LOD attach
node, stand grip — **after fails=0** (logs/ct-after2.log, 169
shots; before 168 shots same camera, aakhri crossbow stand shot
timeout par reh gaya tha, after mein pura). TEX ok=7–24, null=0
sab. Stand rh_grip 0.050 sab, lh_fore 0.053 (pistol 0.317 pehle
jaisa). Harness 0 SCRIPT ERROR; import mein 2 SCRIPT ERROR
CharacterLook parse ke thay — CS/CU character concurrent kaam,
guns se talluq nahi. Sab 44 GLB (14 LOD0 + 28 LOD + 2 attach)
extensionsRequired=none, embedded images=0, sab relative URI,
naye materials LOD par bhi maujood. Screenshots:
`screenshots/v80ct-{before,after}-*.png`, compare 15:
`v80ct-compare-{14 guns + reddot}.png` — close crop dekh kar
tasdeeq: longshot/kite/hornet bolt ab naram grey rectangle port
mein, recess inner mid-grey plate, eyecup kaala, red-dot decal
pura, falcon mag tan par grey lekin pehle se gehra balance.

**Export-pack shared_tex check (bina release):**
`--export-pack ContentPack /tmp/ct-content-check.pck` — pack mein
shared_tex/tex_magsteel, gun_crossbow_world, attach_red_dot,
gun_lmg maujood. PCK delete, Content14/version nahi chhua.

## Sakht rescore (close crop dekh kar)

Sirf is round se badli categories; baqi pehle jaisi. Material
fix par +1 se zyada ka dawa nahi, sample guns par score barqarar
(bolt/mag balance sudhaar hai, category jump nahi).

| gun | pehle | badlav | ab |
|---|---|---|---|
| longshot P-AWM | 65 (CM) | receiver 6→7 (eject bolt naram silver, recess inner mid), eyecup kaala | **66%** |
| buzzsaw P-249 | 67 (CM) | receiver 6→7 (recess inner + bolt), eyecup kaala | **68%** |
| viper/bear/falcon/marksman | 70/68/67/62 (CR) | bolt naram + mag balance + red-dot decal pura — category wahi | **barqarar** |

Baqi 5 firearms (twin/kite/hornet/pistol/pump) isi band mein +1
imaandari se (kite/hornet/pump bolt+recess, pistol recess,
twin sirf LOD/material refresh — us ke recess inner pehle se
walnut/nickel thay). Crossbow ka pehla score record nahi tha;
close crop par ~60% band imaandari se (scope decal clip aur
grip ribs ki wajah se oopar ka dawa nahi). Pilot band se oopar
ka dawa nahi.

## Honest gaps

- Crossbow tris +2,884 (+18%) — CI/CM detail pehli dafa aaya
  hai, lekin phone FPS test nahi hua, gate baqi. Crossbow grip
  ribs side se kuch zyada ubhray hue (spike jaisay) parhte hain.
- Chhoti v40 scope (kite/crossbow) ka decal ab bhi ring band se
  kat-ta hai ("ARENA" / "TD RENA") — red-dot theek hua, ye
  scope decal baqi hai.
- Bolt ab naram hai lekin asal bolt par wear/groove ab bhi nahi;
  mag balance behtar hai lekin qareeb se flat grey hi hai.
- Red-dot lens side se orange disc parhta hai (purana gap).
- Orphan extracted `gun_*_tex_*.png` files import se badli hain
  (purana gap barqarar) — commit scope parent tay kare. CS/CU
  character files bhi working tree mein hain, is batch ke nahi.

## Agla qadam

Guns material round mukammal (14 weapons + attachments, sab par
recess/bolt/eyecup/decal aik jaisay). Agla ho to: chhoti scope
decal clear zone + crossbow grip ribs naram, ya phone
touch/gyro/FPS gate — dono parent/Omer par.
