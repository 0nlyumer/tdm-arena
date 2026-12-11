"""v2.4: regenerate soldier LOD1/LOD2 from the 4-character GLB (decimate,
no animations; names/materials/skin preserved for character_look LOD merge)."""
import bpy, os
ROOT="/home/hatch/workspace/game-tdm/project/assets"
def tris(o): return sum(len(p.vertices)-2 for p in o.data.polygons)
def ratio_for(obj, base):
    t=tris(obj)
    if t<160: return min(1.0,base+0.45)
    if t<500: return min(1.0,base+0.25)
    if t<1200: return min(1.0,base+0.10)
    return base
for suffix, ratio in [("_lod1",0.50),("_lod2",0.25)]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(ROOT,"models_v03","soldier_realistic.glb"))
    cap=512 if suffix=="_lod1" else 256
    for img in bpy.data.images:
        w,h=img.size
        if max(w,h)>cap:
            sc=cap/float(max(w,h)); img.scale(max(1,int(w*sc)),max(1,int(h*sc)))
    for obj in list(bpy.data.objects):
        if obj.name.startswith("Icosphere"):
            bpy.data.objects.remove(obj,do_unlink=True)
    before=sum(tris(o) for o in bpy.data.objects if o.type=="MESH")
    for obj in bpy.data.objects:
        if obj.type!="MESH": continue
        r=ratio_for(obj,ratio)
        if r>=0.999: continue
        mod=obj.modifiers.new("lod_decimate","DECIMATE")
        mod.decimate_type="COLLAPSE"; mod.ratio=r
        mod.use_collapse_triangulate=True
        bpy.context.view_layer.objects.active=obj
        bpy.ops.object.modifier_apply(modifier=mod.name)
    after=sum(tris(o) for o in bpy.data.objects if o.type=="MESH")
    out=os.path.join(ROOT,"models_v10","soldier_realistic"+suffix+".glb")
    bpy.ops.export_scene.gltf(filepath=out,export_format="GLB",
        export_animations=False,export_skins=True,export_yup=True)
    print("[LOD]",suffix,before,"->",after,out)
