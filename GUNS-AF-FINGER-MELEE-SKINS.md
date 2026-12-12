# Child AF — guns finger proof rerun, Viper fore, melee grip, remaining detail, skins wear

Date: 2026-12-12. No commit. All proof shots 1920x1080,
`screenshots/v60af-*.png` (205 files incl. 11 BEFORE-over-AFTER compares
`v60af-compare-*.png`). Harness: `project/scripts/dev_v60af_guns.gd` +
`project/scenes/dev_v60af_guns.tscn` (modes stand/armory/skins/lobby/preview).

## Root causes found (finger proof)

1. **HandTube had ZERO surfaces (chars 1-4).** `_tube_into` appended to
   `(acc["verts"] as PackedVector3Array)` — Packed arrays are
   copy-on-write, so every append went to a temporary copy. Palm/finger
   tubes never existed; every grip showed a forearm stub. Fixed by
   building in locals and writing back (`character_look.gd`).
   Verified: `HandTubeL/R vis=true surf=1 aabb=(0.13,0.21,0.14)`.
2. **`orient_hand_on_gun` extra global inverse.** Desired basis was
   already converted to skeleton space; the local-transform line applied
   `skel.global_transform` inverse again, rotating the hand by player
   yaw. Fixed to `parent_global.affine_inverse() * new_global`
   (same form as `_rotate_bone_toward`).
3. **IK weights < 1.0 leave permanent residual** (solver blends from the
   clip hand every frame): right carry 0.98, support 0.96, heavy 0.95,
   ADS/fire/prone 0.92. Now 1.0 / 1.0 / maxf(0.98) / maxf(0.97)
   (`player.gd` hand-IK lines only; AG bot sections untouched).
4. **Hold presets put fore/grip points outside arm reach** (~0.50 m):
   Viper fore 0.527 m from left shoulder, Pan grip 0.582 m from right,
   Crossbow fore 0.546 m. Presets pulled in (`weapons.gd`): AR/DMR/
   Shotgun, SMG, Crossbow, LMG stand+run; melee hand raised
   (stand y 1.02 -> 1.16). Sniper/Pistol presets unchanged (already good).

## Measurements (char 4 CHECK, stand, metres)

| gun | before | after |
|---|---|---|
| Viper lh_fore | 0.032–0.044 | **0.002** |
| Falcon lh_fore | 0.015 | 0.003 |
| Bear lh_fore | 0.022 | 0.004 |
| Crossbow lh_fore | 0.052 | **0.000** |
| Ridge lh_fore | 0.006 | 0.003 |
| Pan rh_grip | 0.074–0.087 | **0.020** |
| Machete rh_grip | 0.073 | 0.020 |
| Crowbar rh_grip | 0.085 | 0.020 |
| Sickle rh_grip | 0.085 | 0.022 |
| Pistol rh_grip | 0.019 | 0.021 |

Full 18-gun after run: every two-hand lh_fore 0.000–0.005, every
rh_grip 0.018–0.022 (= palm mount offset, inherent). Char 5 (Vitruvian,
human) Viper rh 0.017 / lh 0.002, Pan rh 0.020, Pistol rh 0.019.

Honest visual gap: palm/fingers now render on grips and wrist sits on
the grip/fore point, but char 1-4 tube fingers still splay sideways in
closeups instead of wrapping the handle (see
`v60af-after-handgrip-machete.png`, `v60af-after-handfore-viper.png`).
Wrap orientation/curl axis is character-gate work (AE/coordinator);
character 100% gate still NOT met. Phone touch/gyro/FPS not tested.

## Remaining detail: Ridge (P-24) + Crossbow rebuilt

`tools_src/build_guns_v40.py` builders rewritten, detail pass simplified
in `tools_src/detail_guns_v41.py`, Blender rebuild exit 0 both.
AABB/grip_frac/fore_frac unchanged (Ridge 1.096/0.30/0.56,
Crossbow 0.888/0.36/0.66).

- Ridge: HS-style stock (high comb, cheek riser, stipple panels, buttpad),
  folded bipod, round-top long action + swept bolt ball, heavy barrel
  with thread cap (muzzle brake removed), hinged floorplate (protruding
  mag removed; ext-mag attachment stays), stock belly, action screws.
  New `GunStockGrey` 512 texture. GLB 231 KB -> 936 KB, 6644 tris.
- Crossbow: split limbs swept to eccentric cams, string + cables +
  silencers, rail groove/retainer/safety, scalloped fore grip, carbon
  bolt + broadhead + red vanes, quiver with 3 spare bolts, stirrup.
  New `GunLimb` texture. GLB 203 KB -> 953 KB, 6972 tris.
- Proof: `v60af-compare-armory-ridge.png`,
  `v60af-compare-armory-crossbow.png`.

## Skins wear

- `weapon_skins.gd` role mapping: `DetailDark`/`Rubber`/`Seasoned` ->
  dark (panel lines/screws stay dark under skins, previously fell
  through to main pattern); `MagSteel`/`SteelBright`/`Nickel`/
  `BladeSteel` -> accent.
- `gen_weapon_skins.py` wear up: scratches 90->135, longer/brighter,
  chips threshold 0.86->0.815 brighter bare metal, grime 0.30->0.34,
  normal strength 2.2->2.7. Regenerated 32 files, ~+700 KB total
  (normal PNGs grew most; coordinator ETC2/trim note).
- Proof: 30 after skin shots (6 guns x desert/crimson/midnight_gold/
  glacier/dragon_flame), compares for ridge-crimson, crossbow-glacier,
  viper-midnight_gold, pan-dragon_flame. Wear scratches/chips/grime
  clearly visible; crimson is battle-worn heavy, acceptable.

## Verification

- Blender ridge+crossbow rebuilds exit 0, attach nodes intact.
- Godot headless import exit 0, 0 script errors.
- Stand after: all 18 guns char4 + subset reruns; lobby subset
  (viper/pan/ridge/crossbow/machete) no torso clip/float seen;
  armory+skins after subsets captured.
- Parallel children AE (character_look/lobby/textures) and AG (bot
  sections of player.gd) were active; AF edits to those files are the
  two finger root-cause fixes + palm/finger tube radii only.

## Open / coordinator

- LOD1/LOD2 gun models (`project/assets/models_v10/`) still stale vs
  Q/X/AB/AF LOD0 rebuilds — regenerate before release.
- GLB size growth Ridge/Crossbow + skin texture growth: trim/ETC2 pass.
- Tube-finger wrap orientation (above) + character 100% gate.
- No commit made, no version change.
