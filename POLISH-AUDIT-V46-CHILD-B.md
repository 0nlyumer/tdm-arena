# v4.6 child B — lobby/HUD/map polish audit (12 Dec 2026)

Fresh bari screenshots (1920x1080, harness `project/scripts/dev_v46_shots.gd`
+ `scenes/dev_v46_shots.tscn`, save restored): `screenshots/v46-lobby.png`,
`v46-armory.png`, `v46-inventory.png`, `v46-settings.png`,
`v46-map-{overview,spawn,inside,yard,border}.png`,
`v46-hud-{match,bag,pause}.png`.
Character assets ko haath nahi lagaya (parallel child). No commit/version.

## Current halat (screenshots se)
- Lobby: START/mode card/right tiles/bottom nav saaf; background containers
  theek. Character shirt phata/torn dikhta hai — character child ka area.
- HUD match: compass/score/team list/minimap/buttons saaf; teammate
  nameplate (Raptor/Sher HP 100) bohat bara hai — player/nameplate area,
  is round mein nahi chhua.
- Map overview: border/warehouse/containers/spawn rooms theek, bahir
  buildings/trees maujood. Inside container detail (DY number, lock rods)
  achi; do containers par DY 2122 repeat (fleet-number hash collision,
  cosmetic). Spawn shot harness camera wall ke andar tha, game bug nahi.
- Armory: loadout/stats/attachments saaf, neeche scope row scroll se
  kata dikhta hai (scrollable hai).

## Small bugs fixed
1. Lobby title "T D M ARENA" upar kat-ta tha (centre 8/720, h=20) →
   16/720. HOW TO PLAY/CREDITS 705→697/720 (neeche kat-te thay).
   Proof: nayi v46-lobby.png mein title + dono links poore dikhte hain.
2. HUD FPS label gear button se takrata tha (0.93,0.175) → (0.880,0.170),
   minimap ke neeche-left. Proof: nayi v46-hud-match.png.
3. Weapon naam "AR-4 Viper" HP number 100 se overlap tha → weapon/ammo
   labels 0.900/0.898 → 0.918/0.916. Proof: v46-hud-match.png.
4. Backpack panel 560x470 mein 19-line list + SCOPE row + CLOSE neeche
   kat-te thay (v46-hud-bag.png pehli run) → panel 600x640, list font
   19→16, title 28→24, separation 10→6. Re-shot timeout (240s) ki wajah
   se bag/pause screenshots abhi pre-fix wali hain; lobby/HUD/map
   re-shot ho gaye. Bag proof agli shot run mein confirm karna hai.

Files changed: `project/scripts/lobby.gd`, `project/scripts/hud.gd`
(sirf upar wali lines), naye harness files dev_v46_shots.gd/.tscn.

## Verify
- QA UI: 34/34 PASS (`logs/v46-qa-ui.log`)
- Touch: 64/64 PASS (`logs/v46-touch.log`)
- Sim seed 46 target 3: FINAL 3-2, stuck=0 hold=0 still=0
  (`logs/v46-sim.log`)
- Shot log mein repeated "array_len == 0 / surfaces.size() = 0" errors
  pehle se hain (character/mesh area), is round mein nahi chhue.
