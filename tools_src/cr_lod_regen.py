# Child CR LOD regen: LOD0 GLB import -> collapse decimate -> LOD1/LOD2.
# Ratio CM band jaisa (LOD1 ~51%, LOD2 ~26%). Node naam (attach_*/mag)
# retain. Textures export mein embed hongi, baad mein cb_shared_tex
# --discard se shared set reference hoga.
# Run: tools/blender -b --factory-startup -noaudio \
#   --python tools_src/cr_lod_regen.py -- <lod0.glb> <lod1.glb> <lod2.glb>
import bpy, os, sys

argv = sys.argv[sys.argv.index("--") + 1:]
src, out1, out2 = argv[0], argv[1], argv[2]

for ratio, out in ((0.51, out1), (0.26, out2)):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.abspath(src))
    tris0 = tris1 = 0
    for o in list(bpy.context.scene.objects):
        if o.type != 'MESH':
            continue
        tris0 += sum(len(p.vertices) - 2 for p in o.data.polygons)
        bpy.context.view_layer.objects.active = o
        mod = o.modifiers.new("dec", 'DECIMATE')
        mod.decimate_type = 'COLLAPSE'
        mod.ratio = ratio
        mod.use_collapse_triangulate = True
        try:
            bpy.ops.object.modifier_apply(modifier=mod.name)
        except Exception as e:
            print("[CR-LOD] decimate fail", o.name, e)
            o.modifiers.remove(mod)
        tris1 += sum(len(p.vertices) - 2 for p in o.data.polygons)
    bpy.ops.export_scene.gltf(filepath=os.path.abspath(out),
                              export_format='GLB', export_apply=True,
                              export_yup=True)
    print("[CR-LOD] %s ratio=%.2f tris %d -> %d" % (out, ratio, tris0, tris1))
