# CHAR GATE CO — next visible gaps (hont/kandha/Char7 brow/flap/Char1 sway+tee/hair)

**Gate NOT met. 100% ya near-100% ka dawa nahi.** No commit, no
release, no version change. Live Content 14 apna repo par go-ahead
ke tehat kaam; CM guns concurrent thay — heavy Godot runs sequential
rakhay (har run se pehle godot process clear honay ka intezar),
gun files nahi chhuay.

**Import note (ahem):** CO before shots stale Godot import par thay
(imported cache 22:12, CN/CO GLB us ke baad) — pehla after run
before jaisa hi aaya, tab pata chala. `--import` ke baad after
shots mein CN+CO dono geometry dikhti hai; before/after farq sirf
CO ka nahi. CO deltas GLB bounds + metrics se verify hain.

## Sab se visible pehle

1. **Char1 sway palm38:** root cause reach deficit sway extremes
   par. Clavicle protraction cap 46→64mm, move deficit+8mm
   (`solve_arm_ik`). **lpalm_max 42→15mm**, base L 10→7mm,
   final L 8→3mm, R 6mm, sway clear_min 0.224.
2. **Char8/9 flap board/top holes:** flap 2-row strip hai (mid
   rows nahi). Top row collar simt uthaya, inner kinara vertical
   parallel (bottom ±64mm, top ±54mm), strip tang (outer
   ±128/±106mm), z drape; tee top oopar + chaura (×1.51 kul) +
   curved, Char9 tee tint 0.60→0.42. Top skin holes dhak gaye,
   opening parallel hai — lekin flap/tee ab bhi board simt hain
   (gap; asal hal mid-row cloth geometry).
3. **Char7 brow wedge:** brow z 0.085–0.100 lid se ~20mm aagay
   khara slab tha. Flatten (z→0.076+0.35×), patla 0.55×, inner
   oopar, lid/lash peechay. Pehli iteration mein eyeball aagay
   googly hua — iteration 2 mein peechay/lid wapas. Wedge slab
   khatam, lekin aankhen ab bhi saaye mein, pupil chhota parha
   jata hai (gap).
4. **Char5 kandha tab:** upper-arm tube inner end radius sikora
   (2 iterations), strap andar/neechay (×0.86, −12mm), pauldron
   neechay/chapta + rivets saath. Pale cylinder tab kam hai
   lekin kandhay par safed shard panels ab bhi hain (gap —
   strap/shirt shell asal wajah, rebuild chahiye).
5. **Char5 hont patlay:** mouth geometry upper/lower bulge +
   centre groove + corners oopar; lip paint asal mouth UV par
   (v 0.659–0.681, image y 0.319–0.341). CN paint forehead par
   thi (image y 0.674) — `vit_face5` HEAD (CJ) se restore karke
   sahi jagah paint lagaya; forehead par halki lakeer CJ texture
   se ab bhi hai. Hont ab bhi patlay, munh par scallop nishan
   hain (gap).
6. **Char1 tee shards:** sleeve tube outer radius sikora
   (ring chhota hua, shot verify), neck ring andar, shirt hem
   andar/oopar (2 iterations). Hem/side shards ab bhi hain (gap).
7. **Hair strand (Char5):** shell 340 bareek locks + 3200 fine
   strands, highlight alpha 56→34, contrast naram; cards 1000
   bareek feather strands; shell/cards kinara andar. Fringe
   patchy highlight ab bhi hai (gap).

## Verify / metrics

- **Lobby grip Char1:** base R 6 / L **7mm**, final R 6 / L
  **3mm**, sway lpalm_max **15mm** (before 42), rpalm_max 11mm,
  lthumb_axis_max 31mm, clear_min 0.224.
- **Lobby grip Char5 (regress nahi):** base R 6 / L 9mm, final
  R 6 / L 4mm, sway lpalm_max 13mm (before 9), clear_min 0.198.
- **Height parity:** head tops char1 1.633, char5 1.601, char7
  1.607, char8 1.605, char9 1.594; soles ~0; scale barqarar.
- **Rewearable barqarar:** char1/5/7/8/9 rewear shots verify;
  material naam nahi badlay.
- Char1 (soldier) + Char5/7/8/9 LOD0/1/2 **extensionsRequired
  none** sab par; Char1/Char5 50 clips barqarar.
- Godot import + chars + lobby1/5 runs exit 0, script error 0.
- Evidence: before/after shots `screenshots/v77co-*` (104),
  wide composites `v77co-char5-before-after.png` (3980 wide),
  `v77co-char789-before-after.png` (4975), 
  `v77co-char1-height-before-after.png` (3980), crops
  `v77co-crop-*.png`. Logs `logs/co-*.log`.

## Files touched (CO scope)

- `tools/free_chars/co_glb_surgery.py`, `co2_glb_surgery.py`,
  `gen_co_textures.py` (nayay; co3 flap/tee inline, co2 doc mein)
- `project/assets/models_v03/soldier_realistic.glb` +
  `models_v10/soldier_realistic_lod{1,2}.glb` (Char1)
- `project/assets/models_v03/vitruvian_char{5,7,8,9}.glb`,
  `models_v10/vitruvian_char{5,7,8,9}_lod{1,2}.glb`
- Textures: `vit_face5` (HEAD restore + lip paint), `vit_face7`,
  `vit_hair_shell5`, `vit_hair_cards5`
- `project/scripts/character_look.gd` (clavicle cap, Char9 tee tint)
- Harness `dev_v77co.gd/.tscn`, screenshots, logs, ye doc
- Guns/map/HUD/version/release nahi chhuay.

## Honest gaps (gate kyun NOT met)

1. Char5 hont ab bhi patli lakeer; munh/naak par scallop nishan,
   forehead halki lakeer; chehra identity close-up par door.
2. Kandhay ke safed shard panels ab bhi; pauldron/tattoo net
   barqarar. Hair fringe highlight patchy, strand sheet se door.
3. Char7 aankhen ab bhi gehri saaye mein; brow line kamzor,
   daadhi kinara seedha, munh dhaka.
4. Char8/9 top holes dhakay, opening parallel — lekin flap/tee
   board hain, Char9 checker triangles; mid-row cloth chahiye.
5. Char1 sway lpalm_max 15mm (behtar, zero nahi), thumb axis
   31mm; tee hem shards + hair slab barqarar.
6. Before shots stale import par thay (oopar note) — saaf
   CO-only before/after farq is evidence se nahi niklta.
7. Phone touch/gyro/FPS proven nahi — Omer device test baqi.
