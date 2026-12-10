# PBR Textures — TDM Arena

All textures are CC0 (public domain dedication) from Poly Haven / ambientCG. No attribution required. Each set has `<name>_albedo.jpg`, `<name>_normal.jpg` (OpenGL convention — Godot default), and `<name>_rough.jpg` in this folder. Suggested UV tile size = physical size one texture repeat should cover in metres (from Poly Haven `dimensions`, mm→m); in Godot set UV1 scale = surface_size_m / tile_m (or use triplanar/world UV with that scale). Scale tile ×2 if repetition is too obvious — detail will soften.

| Name | Source | Asset ID | License | Dimensions | Suggested UV tile (m) | Set size |
|---|---|---|---|---|---|---|
| asphalt | Poly Haven | worn_asphalt | CC0 | 2048x2048 (2K) | 2 | 10.74 MB |
| concrete | Poly Haven | concrete_floor_worn_001 | CC0 | 1024x1024 (1K) | 3 | 0.39 MB |
| corrugated | Poly Haven | container_side | CC0 | 1024x1024 (1K) | 1.94 | 1.37 MB |
| rusted_metal | Poly Haven | rusty_metal_02 | CC0 | 1024x1024 (1K) | 1 | 1.05 MB |
| wood_planks | Poly Haven | wood_planks | CC0 | 1024x1024 (1K) | 1.5 | 1.49 MB |
| dirt | Poly Haven | dirt | CC0 | 2048x2048 (2K) | 2 | 8.52 MB |
| brick | Poly Haven | brick_wall_001 | CC0 | 1024x1024 (1K) | 3 | 1.03 MB |
| metal_roof | Poly Haven | rusty_corrugated_iron | CC0 | 1024x1024 (1K) | 2 | 1.50 MB |
| gravel | Poly Haven | gravel_ground_01 | CC0 | 2048x2048 (2K) | 3 | 10.38 MB |
| grass | Poly Haven | sparse_grass | CC0 | 2048x2048 (2K) | 2 | 10.83 MB |
| painted_metal | Poly Haven | blue_metal_plate | CC0 | 1024x1024 (1K) | 2.5 | 0.99 MB |
| canvas | ambientCG | Fabric019 | CC0 | 1024x1024 (1K) | 0.5 (est.) | 3.05 MB |

## Notes / substitutions

- **asphalt** (`worn_asphalt`): Substituted for aerial_asphalt_01 (30 m aerial scale, too coarse close-up); worn road, cracks/gravel.
- **concrete** (`concrete_floor_worn_001`): Weathered concrete floor/wall.
- **corrugated** (`container_side`): Green corrugated shipping-container side (substituted for corrugated_iron). Tint via albedo colour for other container colours.
- **rusted_metal** (`rusty_metal_02`): Rusted metal plate.
- **wood_planks** (`wood_planks`): Weathered planks.
- **dirt** (`dirt`): Dry compacted dirt (substituted for brown_mud_03, which is wet/glossy mud at 1.3 m tile).
- **brick** (`brick_wall_001`): Brick wall.
- **metal_roof** (`rusty_corrugated_iron`): Rusty corrugated iron — warehouse roof/siding.
- **gravel** (`gravel_ground_01`): Compacted gravel+sandy soil (substituted for gravelly_sand, which is mostly sand).
- **grass** (`sparse_grass`): Sparse grass over damp soil.
- **painted_metal** (`blue_metal_plate`): Painted blue steel plate, scuffed — train/panel use; tint for other colours.
- **canvas** (`Fabric019`): White woven fabric (no canvas/burlap on Poly Haven or ambientCG); tint khaki/olive in material albedo colour for sandbags. Tile size is an estimate — ambientCG lists no physical dimensions.

Total folder size at download: 51.3 MiB (36 JPGs + this manifest). Ground sets (asphalt, dirt, gravel, grass) are 2K; all others 1K. Poly Haven file MD5s verified against api.polyhaven.com/files; all images verified openable as JPEG via PIL.
