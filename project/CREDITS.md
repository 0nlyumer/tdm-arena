# Credits / Licenses
- Engine: Godot 4.3 (MIT)
- 3D models in assets/: CC0 (Kenney + Quaternius packs, via Touhid-HZ/shooter-asset-library on GitHub)
  - soldier.glb, rifle_ar.glb, rifle_ak.glb, sniper.glb, shotgun.glb (Quaternius)
  - crate.glb, barrel.glb, container_*.glb, barrier.glb (Kenney)
- assets/Textures/colormap.png: original palette texture generated for this project
- assets/textures/*.png: original procedural textures (concrete, asphalt,
  corrugated/container metal, warehouse panels, block wall, wood, sandbag,
  barrel, hazard, chain-link, window, poster, cloud, FX sprites) generated
  for this project by tools_src/gen_textures.py — no downloaded/CC0 textures,
  so no third-party licence applies
- assets/audio/*.wav: original procedural synthesis for this project
  (generator: tools_src/gen_sounds.py; no samples or downloaded sounds) —
  gunshots per weapon class, footsteps, reload, hit/kill feedback, UI click,
  match stingers, ambient wind
- All code, map layout, names, UI art: original for this project. No PUBG assets, names, sounds or map geometry.
- v0.3.0 PBR textures assets/pbr/: CC0 Poly Haven + ambientCG (see assets/pbr/MANIFEST.md)
- v0.3.0 models assets/models_v03/: see assets/models_v03/MANIFEST.md.
  CC-BY attribution: BAMEN "FREE [Military Soldier] RIGGED" (soldier body/rig),
  Ian Mason/Sebastian Starke/Taku Komura 100STYLE mocap clips, Harry_L shotgun,
  AdamKokrito SCAR-L (CC-BY 3.0). Rest CC0 (Poly Haven, Quaternius, 3DAssets.dev).
- Camo/skin textures assets/textures/camo_*.jpg, skin.jpg: original procedural
  (tools_src/gen_camo.py).
- App icon (assets/icon/icon_*.png, adaptive_*.png) + boot splash
  (assets/icon/splash.png): original procedural drawing for this project
  (helmet/target motif, tools_src/gen_icon.py) — no third-party licence.
- In-game CREDITS screen (lobby.gd) lists the CC-BY attributions above.
- v2.8.0 character heads: MakeHuman Community hm08 base mesh + morph targets + system skin texture, CC0 1.0 (makehumancommunity.org; sources in tools/head_proto/, builder tools/character_v24/blender_mh_heads_v28.py). Eye texture + brow/hair/beard geometry original.
- v2.9.0 character hair: MakeHuman Community system hair assets short03 /
  short01 / ponytail01 / short02 (mesh + mhclo proxy + diffuse texture),
  CC0 1.0 explicitly released Sept 2020 (makehuman_system_assets_cc0.zip;
  per-asset CC0 headers kept with sources in tools/head_proto/mh_hair/,
  builder tools/character_v24/blender_mh_hair_v29.py). Scalp underlay,
  char2 beard shell and ponytail core are original geometry derived from
  the CC0 hm08 base mesh.
- Char5 "OLIVE" (Vitruvian base): Vitruvian by Sean Buckley & Olaf
  Delgado-Friedrichs (relicensed from "Antonia Polygon"), CharMorph
  add-on base, CC0 1.0 (public domain; credit given as good form).
  Contributions in CharMorph data: Skin LUT SirMaxim, original Antonia
  rigging Upliner, eyebrow geometry Mindfront, lacrimal/sclera textures
  J Hill. Source GLBs via ibrews/VitruvianGodot (NOTICE.md kept in
  tools/free_chars/src/). Body/head/hair decimated, own olive-tee/denim
  clothing colours, brows original; animation is this project's own
  50-clip set retargeted (no Mixamo clips shipped from the source GLB).
- Lobby warehouse backdrop (assets/lobby1/): CC0 Poly Haven — Industrial
  Sunset 02 Pure Sky HDRI (2K shipping copy) + PBR sets (worn asphalt,
  container side, rusty metal, brick, roof, dirt, concrete); derived
  neutral/roller-door/facade/stripe textures procedural in-repo.
- Cyber-Carbon Rig backpack: original geometry; carbon weave + SYS
  ONLINE panel textures procedural in-repo.
