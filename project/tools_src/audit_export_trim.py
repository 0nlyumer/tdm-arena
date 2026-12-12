#!/usr/bin/env python3
"""Guard for the export exclude_filter trim (child AG, 12 Dec 2026).

The ContentPack/Android presets exclude extracted GLB textures that no
model references any more (worn_*, original webp maps, orphan props):
-7.57 MB on content v2. The risk: a future gun/char rebuild can make
one of those filenames referenced again (Godot re-extracts embedded
images next to the GLB and the .scn points at them), and the exclude
would then silently ship a gun with a missing texture.

Run before every release build:
    python3 project/tools_src/audit_export_trim.py
Exit 1 if any file a GLB/scene actually depends on matches an
exclude pattern in either preset. Also prints model textures that
are still shipped but unreferenced (future trim candidates).
"""
import fnmatch
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
PROJECT = os.path.join(ROOT, "project")

PROBE = """
extends SceneTree
func _init():
\t_walk("res://assets")
\t_walk("res://scenes")
\tquit()
func _walk(dir):
\tvar d = DirAccess.open(dir)
\tif d == null: return
\tfor f in d.get_files():
\t\tvar p = dir + "/" + f
\t\tif p.ends_with(".glb") or p.ends_with(".tscn") or p.ends_with(".tres"):
\t\t\tfor dep in ResourceLoader.get_dependencies(p):
\t\t\t\tprint("DEP ", p, " -> ", dep.split("::::")[-1])
\tfor sub in d.get_directories():
\t\t_walk(dir + "/" + sub)
"""


def main() -> int:
    godot = os.path.join(ROOT, "tools", "godot")
    with tempfile.NamedTemporaryFile("w", suffix=".gd", delete=False) as f:
        f.write(PROBE)
        probe = f.name
    try:
        out = subprocess.run(
            [godot, "--headless", "--path", PROJECT, "-s", probe],
            capture_output=True, text=True, timeout=600)
    finally:
        os.unlink(probe)
    pairs = []
    for line in out.stdout.splitlines():
        if line.startswith("DEP ") and " -> " in line:
            src, dep = line[4:].split(" -> ", 1)
            pairs.append((src.strip(), dep.strip()))
    if not pairs:
        print("ERROR: dependency probe returned nothing")
        print(out.stdout[-2000:], out.stderr[-2000:])
        return 1

    cfg = open(os.path.join(PROJECT, "export_presets.cfg")).read()
    patterns = []
    for m in re.finditer(r'exclude_filter="([^"]*)"', cfg):
        patterns += [p for p in m.group(1).split(",") if p]
    patterns = sorted(set(patterns))

    def excluded(path):
        rel = path[len("res://"):] if path.startswith("res://") else path
        return any(fnmatch.fnmatch(rel, pat) for pat in patterns)

    # Only dependencies of resources that actually ship matter:
    # excluded dev scenes / legacy GLBs may point at excluded files.
    deps = {dep for src, dep in pairs if not excluded(src)}
    bad = []
    for dep in sorted(deps):
        rel = dep[len("res://"):] if dep.startswith("res://") else dep
        for pat in patterns:
            if fnmatch.fnmatch(rel, pat):
                bad.append((dep, pat))
    if bad:
        print("FAIL: referenced files match export excludes "
              "(texture would go missing in the pack):")
        for dep, pat in bad:
            print(f"  {dep}  <-  {pat}")
        return 1
    print(f"OK: {len(deps)} referenced resources, none excluded "
          f"({len(patterns)} exclude patterns checked)")

    # Info only: model-dir images no GLB/scene references and no
    # non-dev script names -- candidates for a future trim round.
    script_text = ""
    for base in ("scripts", "scenes", "tests"):
        d = os.path.join(PROJECT, base)
        for fn in os.listdir(d):
            if fn.startswith("dev_"):
                continue
            script_text += open(os.path.join(d, fn),
                                errors="ignore").read()
    shipped = []
    for sub in ("models_v03", "models_v07", "models_v10"):
        d = os.path.join(PROJECT, "assets", sub)
        if not os.path.isdir(d):
            continue
        for fn in sorted(os.listdir(d)):
            if not fn.lower().endswith((".png", ".jpg", ".jpeg", ".webp")):
                continue
            rel = f"assets/{sub}/{fn}"
            if "res://" + rel in deps or fn in script_text:
                continue
            if any(fnmatch.fnmatch(rel, p) for p in patterns):
                continue
            shipped.append(rel)
    if shipped:
        print(f"info: {len(shipped)} unreferenced model textures still "
              "shipped (trim candidates):")
        for rel in shipped:
            print("  ", rel)
    return 0


if __name__ == "__main__":
    sys.exit(main())
