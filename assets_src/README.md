# assets_src — original model backups (not exported, outside project/)

- `models_v03/gun_ak47_world.glb` — pre-v2.2.0 AK-7 Bear LOD0
  (82,792 tris incl. attachments, 2,148,596 bytes).
- `models_v03/soldier_realistic.glb` — pre-v2.2.0 soldier LOD0
  (43,896 tris all variants, 50 animations, 5,250,464 bytes).

v2.2.0 decimated the copies in `project/assets/models_v03/` with
`project/tools_src/decimate_lod0_v22.py` (Blender headless, reads
from here, writes there). To revert, copy these back over the
project copies and re-import.
