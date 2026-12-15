class_name CharacterLook
extends RefCounted
# Realistic soldier look for the CC0 Quaternius soldier model (v0.3.0).
# The base model is stylised with flat colours; this replaces its materials
# with original procedural camo/fabric textures, muted military colours,
# realistic skin tone and roughness, and shrinks the head/hands bones toward
# realistic proportions. Used by player.gd (match) and character_preview.gd
# (lobby/inventory) so both look the same.
#
# v0.4.0 (Omer feedback: PUBG-like, beard, heavier build, backpack):
# Blender was not available on the build box, so the edit is done in code:
#  - heavier build: bind-pose vertices widened by a smooth height band
#    (torso x1.17, hips x1.14, limbs x1.05-1.10, slight belly) on a cached
#    copy of the mesh; skin weights/UVs untouched, all 50 clips still play.
#  - face: the model's visor surface becomes skin (it IS the face geometry;
#    there is no head under it), plus original-geometry eyes/brows/nose and
#    a full beard + moustache + sideburns attached to the Head bone.
#  - backpack: original primitive build (main/flap/rear+side pouches,
#    bedroll, straps) attached to Spine2, always visible in lobby + match.
# Gear holders use scale x100: the rig node is 0.01 (cm), so holder-local
# units are metres at the model's 0.92 instance scale.
#
# v0.5.0 character comparison loop vs PUBG (gaps found -> fixed here):
#  - face was a pale flat slab with dark eye blobs and a smooth black beard
#    mask: now layered eyes (white/iris/pupil/highlight) with blinking
#    eyelids, strand-textured hair + beard + moustache + brows, shaped nose
#    with tip, ears, hair under the helmet, helmet band/strap/NVG mount,
#    warmer skin with pore normal detail.
#  - clothes were flat bright camo: desaturated tint + procedural cloth
#    normal map (folds, seams, double stitching, weave) on uniform, armour,
#    vest pouches, belt, jacket hem and backpack; pouches no longer mint.
#  - character was a statue between clips: LifeRig adds idle life
#    (breathing, weight shift, neck/head look-around incl. up/down,
#    blinking, finger/hand micro-movement, lobby gun-inspect sway) and
#    cloth secondary motion (spring sway on backpack flap/pouches/straps,
#    vest mag pouches, radio antenna, belt pouches, jacket hem panels)
#    driven by acceleration, turning and footfalls. Works in lobby/match.
#
# v0.6.0 Blender character edit (tools/character_v06/blender_edit_character.py,
# Blender 4.2.3 headless): the heavier build is now BAKED into
# soldier_realistic.glb (runtime widen removed below) with extra torso/
# arm/thigh mass, sculpted face (jaw/cheek/brow/socket/chin), helmet
# refit lower/snugger, and original beard/moustache/hair/nose/brow/ear
# geometry weighted to the Head bone (Soldier_Beard/Soldier_Hair mats).
# Code keeps only eyes/blinking lids, chin strap, helmet band/NVG and
# vest/belt/backpack gear, refit outward for the stockier torso.
#
# v0.8.0 character round 3 (tools/character_v06/blender_variants_v08.py +
# blender_backpacks_v08.py): equip-variant geometry as separate skinned
# objects in the GLB, toggled here per look — helmet dome split out of the
# main mesh (cap / boonie / bare hair now possible), beard full/short/
# goatee/clean, open jacket + tee, rolled sleeves + bare forearms, knee/
# elbow pads, glove knuckles, tall boot tops, face refinement (cheek
# hollow, jaw angle, sockets). Backpack variants trek/carbon/assault are
# Blender GLBs in assets/models_v08; canvas/neon stay code-built.
# v2.4.0 FOUR APPROVED CHARACTERS (Omer sheets, normal player characters,
# no soldier): Char1 white tee+jeans+brown boots, Char2 bearded black
# hoodie+olive cargo, Char3 female cap+ponytail+olive quilted bomber+navy
# pants, Char4 check shirt+black tee+khaki shorts+gloves/mask. Bodies are
# reshaped duplicates of the rigged base in the same GLB (same bones/weights,
# 50 mocap clips unchanged), clothing materials painted from the sheets,
# detail shells (hood/pockets/ponytail/mask/cuffs/laces) skinned in Blender
# (tools/character_v24/). look["character"] 1-4 selects; human reads
# GS.profile["character"] (lobby select, persisted), bots hash per name,
# LAN sync carries it in the look items. Soldier gear (helmet/vest/belt/
# backpack) is NOT attached for characters.
#
# v2.8.0 MakeHuman hm08 heads (CC0 core mesh/targets/skin, see
# HEAD-MESH-RESEARCH.md + tools/character_v24/blender_mh_heads_v28.py):
# CharNMhHead/MhEyeL/R baked geometry replaces the painted face panel;
# runtime eyes are skipped for characters (only repositioned blinking
# lids + char3 lash stay), CharNMhSkin/MhEye materials below own the
# shared 512 JPEG skin/eye textures so hit-flash + LOD merge/strip treat
# them deliberately. Legacy soldier (character 0) keeps runtime eyes.
#
# Look resolution: explicit `look` (lobby preview) > local human in match
# (equipped inventory via GS autoload — player.gd needs no change) >
# bots/remotes get deterministic per-name variety.

const InventoryData := preload("res://scripts/inventory_data.gd")

const CAMO := {
    "woodland": "res://assets/textures/camo_woodland.jpg",
    "desert": "res://assets/textures/camo_desert.jpg",
    "dark": "res://assets/textures/camo_dark.jpg",
}
const CHARACTERS := {1: "CLASSIC", 2: "HOODIE", 3: "JACKET", 4: "CHECK",
    5: "COPPER", 6: "CLASSIC V", 7: "HOODIE V", 8: "JACKET V",
    9: "CHECK V"}  # 5-9 = Vitruvian CC0 base (own GLBs, same rig/clips)
const CHARACTER_SUB := {1: "White tee · jeans", 2: "Beard · cargo",
    3: "Cap · bomber", 4: "Shorts · gloves", 5: "Vitruvian · reference outfit",
    6: "Vitruvian · white tee", 7: "Vitruvian · beard hoodie",
    8: "Vitruvian · cap bomber", 9: "Vitruvian · check shorts"}
static var _tex_cache := {}

static func _tex(path: String) -> Texture2D:
    if not _tex_cache.has(path):
        _tex_cache[path] = load(path)
    return _tex_cache[path]

## Char5 (Vitruvian) ships as its own GLB on the same mixamorig rig
## with our 50 clips baked in; chars 1-4 + soldier share the big GLB.
static func model_path(character: int) -> String:
    if character >= 5 and character <= 9:
        return "res://assets/models_v03/vitruvian_char%d.glb" % character
    return "res://assets/models_v03/soldier_realistic.glb"

## Child AU equal height (Omer 12 Dec): bind-pose head-top measured
## from the GLBs -- chars 1-4 (soldier) 2.045-2.052m, chars 5-9
## (vitruvian) 1.951-1.962m. At the old flat 0.92 instance scale
## that was 1.89m vs 1.80m standing side by side. Per-character
## scale now lands every head top at the 1.80m capsule height;
## posture/stance tables stay per-character. Gun scale is AV's
## side -- this only sizes the character to the capsule.
static func model_scale(character: int) -> float:
    return {1: 0.877, 2: 0.877, 3: 0.880, 4: 0.877, 5: 0.921,
        6: 0.919, 7: 0.923, 8: 0.922, 9: 0.917}.get(character, 0.92)

## v4.2 APK trim: char6-9 GLBs ship only idle/ready_idle; their other
## 48 clips were byte-identical copies of char5's (same rig + node
## names). Inject char5's shared AnimationLibrary so every consumer
## (player clip table, lobby emotes, upper-body layer) sees all 50.
static var _shared_anim_lib: AnimationLibrary

static func ensure_shared_anims(inst: Node) -> void:
    var player: AnimationPlayer = null
    var stack: Array = [inst]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is AnimationPlayer:
            player = n
            break
        for c in n.get_children():
            stack.append(c)
    if player == null or player.get_animation_list().size() >= 50:
        return
    if inst.get_node_or_null("VitruvianRig/Skeleton3D") == null:
        return  # soldier rig: clips are its own, never replace
    if _shared_anim_lib == null:
        var src: Node = load(model_path(5)).instantiate()
        for c in src.get_children():
            if c is AnimationPlayer:
                _shared_anim_lib = c.get_animation_library("")
        src.free()
    if _shared_anim_lib == null:
        return
    var was_playing := player.current_animation
    if player.has_animation_library(""):
        player.remove_animation_library("")
    player.add_animation_library("", _shared_anim_lib)
    if was_playing != "" and player.has_animation(was_playing):
        player.play(was_playing)

## Which character a spawning player node will wear (mirrors
## _resolve_look: LAN-synced > local human profile > bot hash).
static func spawn_character(owner: Node) -> int:
    var mode = owner.get("mode") if owner else null
    if mode != null and String(mode) != "":
        var synced = owner.get("net_look_items")
        if synced is Dictionary and not (synced as Dictionary).is_empty():
            return int(look_from_items(synced).get("character", 1))
        if String(mode) == "human":
            return int(_equipped_look().get("character", 1))
        return int(bot_look(String(owner.get("pname"))).get("character", 1))
    return int(_equipped_look().get("character", 1))

## v1.1.0 loading-screen warm-up: soldier + LOD scenes and the
## look textures, so first spawn does not pay resource loading.
## (Body LOD merges are per-look-signature and stay at spawn;
## measured in the v1.1.0 round report.)
static func prewarm_resources() -> void:
    load("res://assets/models_v03/soldier_realistic.glb")
    for ch in range(5, 10):
        load("res://assets/models_v03/vitruvian_char%d.glb" % ch)
    load("res://assets/models_v10/soldier_realistic_lod1.glb")
    load("res://assets/models_v10/soldier_realistic_lod2.glb")
    for path in CAMO.values():
        _tex(path)
    _tex("res://assets/textures/skin.jpg")
    _tex("res://assets/models_v03/skin_paint.png")
    _tex("res://assets/textures/cloth_folds_normal.png")
    _tex("res://assets/textures/skin_normal.png")
    _tex("res://assets/textures/hair_strands.jpg")
    for t in ["mh_skin1", "mh_skin2", "mh_skin3", "mh_skin4", "mh_eye", "hand_skin"]:
        _tex("res://assets/textures/" + t + ".jpg")  # v3.2 per-char 1024 skin
    for t in ["mh_hair1", "mh_hair2", "mh_hair3", "mh_hair4",
            "hair_cards1", "hair_cards2", "hair_cards3", "hair_cards4"]:
        _tex("res://assets/textures/" + t + ".png")  # v2.9 hair + v3.3 cards
    for t in ["vit_hair_cards6", "vit_hair_cards7", "vit_hair_cards8",
            "vit_hair_cards9", "vit_beard_cards7", "vit_face6", "vit_face7",
            "vit_face8", "vit_face9", "vit_hair_shell6", "vit_hair_shell7",
            "vit_hair_shell8", "vit_hair_shell9"]:
        _tex("res://assets/textures/" + t + ".png")  # v4.4 strand/face
    for t in ["char_denim", "char_check", "char_quilt", "char_hoodie",
            "char_cargo_olive", "char_navy", "char_khaki", "char_tee_white",
            "char_tee_black", "char_leather_brown", "char_sneaker_white",
            "char_sneaker_dark"]:
        _tex("res://assets/textures/" + t + ".jpg")

## Bot roster lives here because bot looks are deterministic per name
## (see bot_look): match.gd aliases BOT_NAMES to this, so the loading
## prewarm and the spawner can never disagree about who will spawn.
const BOT_NAMES := {0: ["Falcon", "Raptor", "Jawan", "Sher"],
    1: ["Viper", "Cobra", "Shaheen", "Baaz"]}
## Team camo variant + accent (player.gd spawn + prewarm share these).
const TEAM_VARIANT := ["woodland", "desert"]
const TEAM_ACCENT := [Color(0.30, 0.38, 0.45), Color(0.45, 0.32, 0.24)]

## Deterministic bot look from the name (single source: _resolve_look
## and the loading prewarm both call this).
static func bot_look(pname: String) -> Dictionary:
    var h := absi(hash(pname))
    var lk := _default_look()
    # v2.4: bots are the 4 characters, mixed on both teams
    lk["character"] = {"Falcon": 1, "Raptor": 2, "Jawan": 4, "Sher": 3,
        "Viper": 4, "Cobra": 1, "Shaheen": 3, "Baaz": 2}.get(pname, h % 4 + 1)
    lk["helmet_style"] = ["helm2", "helm1", "helm3", "helm2",
        "helm1", "helm3"][h % 6]
    lk["helmet_finish"] = ["factory", "desert", "midnight_gold",
        "jungle", "factory", "crimson"][h % 6]
    lk["beard_style"] = ["full", "short", "goatee",
        "clean"][int(h / 6) % 4]
    lk["backpack_style"] = ["bag2", "bag3", "bag1",
        "bag2"][int(h / 24) % 4]
    lk["backpack_finish"] = ["cyber_cyan", "cyber_teal", "cyber_ice",
        "cyber_cyan"][int(h / 24) % 4]  # design A rig, cyan family
    # v2.5: bots wear helmet + backpack in match (PUBG kit read);
    # colours vary per bot. Human lobby default stays sheet look.
    lk["helmet_color"] = [Color(0.42, 0.46, 0.40), Color(0.22, 0.28, 0.30),
        Color(0.62, 0.52, 0.30), Color(0.34, 0.38, 0.34)][h % 4]
    lk["backpack_color"] = Color(0.08, 0.09, 0.11)  # carbon black
    # child AR: bots ki vest bhi explicit level (finish factory =
    # helmet finish follow, AN skin usool)
    lk["vest_style"] = ["vest2", "vest3", "vest1", "vest2"][int(h / 48) % 4]
    lk["vest_finish"] = "factory"
    lk["jacket"] = "open" if int(h / 96) % 3 == 0 else "closed"
    lk["sleeves"] = "rolled" if int(h / 288) % 3 == 0 else "long"
    lk["pads"] = int(h / 864) % 2 == 0
    lk["gloves"] = int(h / 1728) % 2 == 0
    lk["boots"] = int(h / 3456) % 2 == 0
    return lk

## Everything the merged body/gear meshes depend on. backpack_color
## is the effective colour apply() resolved (param > look > none).
static func look_signature(variant: String, accent: Color,
        lk: Dictionary, backpack_color: Color) -> String:
    var character := int(lk.get("character", 1))
    if character >= 1 and character <= 9:
        # v2.5: clothing/gear slots DO apply to characters now, so the
        # merged-mesh cache keys on every slot style+colour.
        var parts := ["char%d" % character]
        for k in ["shirt_color", "pants_color", "boots_color",
                "gloves_color", "mask_color", "cap_color",
                "helmet_color"]:
            parts.append((lk.get(k, Color(0, 0, 0, 0)) as Color).to_html())
        for k in ["gloves_style", "mask_style", "cap_style",
                "helmet_style", "backpack_style", "helmet_finish",
                "backpack_finish", "vest_style", "vest_finish"]:
            parts.append(String(lk.get(k, "")))
        parts.append(backpack_color.to_html())
        return "|".join(parts)
    return "c%d|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s" % [
        character, variant,
        accent.to_html(), String(lk.get("helmet_style", "")),
        (lk.get("helmet_color", Color(0, 0, 0, 0)) as Color).to_html(),
        String(lk.get("beard_style", "")),
        String(lk.get("backpack_style", "")), backpack_color.to_html(),
        String(lk.get("jacket", "")), String(lk.get("sleeves", "")),
        str(bool(lk.get("pads", false))),
        str(bool(lk.get("gloves", false))),
        str(bool(lk.get("boots", false)))]

static func _job_signature(variant: String, accent: Color,
        look: Dictionary) -> String:
    var lk := _default_look()
    for k in look:
        lk[k] = look[k]
    var bp: Color = lk.get("backpack_color", Color(0, 0, 0, 0))
    return look_signature(variant, accent, lk, bp)

## v1.2.0 body-merge prewarm: one job per distinct look that will
## spawn (local equipped on team 0 + every bot name on its team;
## Falcon included so sim/all-bot rosters are covered too). Jobs
## whose merges are already cached are dropped, so re-entering a
## match only pays for looks that changed (e.g. new equipped gear).
static func prewarm_look_jobs() -> Array:
    var jobs: Array = []
    var seen := {}
    var roster: Array = [[0, "local", _equipped_look()]]
    for team in [0, 1]:
        for bname in BOT_NAMES[team]:
            roster.append([team, bname, bot_look(bname)])
    for entry in roster:
        var team: int = entry[0]
        var variant: String = TEAM_VARIANT[team]
        var accent: Color = TEAM_ACCENT[team]
        var sig := _job_signature(variant, accent, entry[2])
        if seen.has(sig) or _body_mesh_cache.has(sig):
            continue
        seen[sig] = true
        jobs.append({"label": entry[1], "variant": variant,
            "accent": accent, "look": entry[2], "sig": sig})
    return jobs

## Build one look's body + LOD1/2 + gear merges on a throwaway dummy
## so spawn only reuses cached meshes. host must be inside the tree.
## Returns false when the job was already cached.
static func prewarm_look_one(host: Node3D, job: Dictionary) -> bool:
    if _body_mesh_cache.has(String(job["sig"])):
        return false
    var packed = load(model_path(int((job["look"] as Dictionary).get(
        "character", 1))))
    if packed == null:
        return false
    var inst: Node3D = packed.instantiate()
    inst.visible = false
    host.add_child(inst)
    apply(inst, String(job["variant"]), job["accent"],
        Color(0, 0, 0, 0), false, job["look"])
    host.remove_child(inst)
    inst.free()
    return true

static func prewarm_cache_stats() -> Dictionary:
    return {"body": _body_mesh_cache.size(),
        "gear": _gear_mesh_cache.size(), "lod": _lod_mesh_cache.size()}

## v1.5 hand-plant IK: analytic two-bone solver (Arm -> ForeArm ->
## Hand). SkeletonIK3D never applied on this rig (verified by probe:
## running=true, hands stayed in clip pose -- scaled cm skeleton), so
## the rotations are computed directly. Call AFTER the AnimationPlayer
## has posed the frame (player.gd uses RenderingServer.frame_pre_draw);
## the solve is absolute/idempotent, so re-applying never accumulates.
## weight blends the target toward the clip hand position (envelope).
static func solve_arm_ik(skel: Skeleton3D, side: String,
        target_world: Vector3, weight: float, pole_world: Vector3) -> void:
    # child AQ left-palm residual root cause: fore-grip wrist target
    # sat 504mm from the shoulder on a 496mm arm, so the two-bone
    # solver clamp left the palm 9-19mm off the handguard no matter
    # the palm offset. Anatomical fix: clavicle protraction -- when
    # the target is near/beyond reach, swing the Shoulder bone so
    # the arm origin moves toward the target (deficit + 6mm, cap
    # 28mm). Bounded/idempotent: once in reach the deficit is gone.
    if skel != null and weight > 0.5:
        var arm_b := skel.find_bone("mixamorig_" + side + "Arm")
        var fore_b := skel.find_bone("mixamorig_" + side + "ForeArm")
        var hand_b := skel.find_bone("mixamorig_" + side + "Hand")
        if arm_b >= 0 and fore_b >= 0 and hand_b >= 0:
            var clav := skel.get_bone_parent(arm_b)
            if clav >= 0:
                var inv0 := skel.global_transform.affine_inverse()
                var s_pos0: Vector3 = skel.get_bone_global_pose(arm_b).origin
                var e_pos0: Vector3 = skel.get_bone_global_pose(fore_b).origin
                var h_pos0: Vector3 = skel.get_bone_global_pose(hand_b).origin
                # skeleton space is cm-scaled: convert to metres
                var skel_scale := maxf(
                    skel.global_transform.basis.x.length(), 0.0001)
                var reach := (s_pos0.distance_to(e_pos0) \
                    + e_pos0.distance_to(h_pos0)) * skel_scale
                var t_pos0: Vector3 = inv0 * target_world
                var deficit := s_pos0.distance_to(t_pos0) * skel_scale \
                    - reach * 0.985
                if deficit > 0.002:
                    var clav_pos: Vector3 = \
                        skel.get_bone_global_pose(clav).origin
                    var move_m := minf(deficit + 0.008, 0.064) * weight  # CO cap 46->64: char1 sway lpalm_max 42mm (base theek, extremes par reach khatam)
                    var want_origin := s_pos0 \
                        + (t_pos0 - s_pos0).normalized() \
                        * (move_m / skel_scale)
                    _rotate_bone_toward(skel, clav,
                        s_pos0 - clav_pos, want_origin - clav_pos)
    solve_limb_ik(skel, "mixamorig_" + side + "Arm",
        "mixamorig_" + side + "ForeArm", "mixamorig_" + side + "Hand",
        target_world, weight, pole_world)

## v1.6: same two-bone solver for legs (UpLeg -> Leg -> Foot), used for
## the mantle leg tuck so shins clear the obstacle top edge instead of
## clipping through it while the palms are planted.
static func solve_leg_ik(skel: Skeleton3D, side: String,
        target_world: Vector3, weight: float, pole_world: Vector3) -> void:
    solve_limb_ik(skel, "mixamorig_" + side + "UpLeg",
        "mixamorig_" + side + "Leg", "mixamorig_" + side + "Foot",
        target_world, weight, pole_world)

static func solve_limb_ik(skel: Skeleton3D, upper_name: String,
        fore_name: String, end_name: String,
        target_world: Vector3, weight: float, pole_world: Vector3) -> void:
    if skel == null or weight <= 0.01:
        return
    var arm := skel.find_bone(upper_name)
    var fore := skel.find_bone(fore_name)
    var hand := skel.find_bone(end_name)
    if arm < 0 or fore < 0 or hand < 0:
        return
    var inv := skel.global_transform.affine_inverse()
    var s_pos: Vector3 = skel.get_bone_global_pose(arm).origin
    var e_pos: Vector3 = skel.get_bone_global_pose(fore).origin
    var h_pos: Vector3 = skel.get_bone_global_pose(hand).origin
    var l1 := s_pos.distance_to(e_pos)
    var l2 := e_pos.distance_to(h_pos)
    if l1 < 0.01 or l2 < 0.01:
        return
    var t_pos: Vector3 = h_pos.lerp(inv * target_world, clampf(weight, 0.0, 1.0))
    var to_t := t_pos - s_pos
    var dist := clampf(to_t.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.01)
    if to_t.length() < 0.01:
        return
    var u := to_t.normalized()
    t_pos = s_pos + u * dist
    # elbow target: law of cosines + pole plane (elbow down/back/out)
    var a := (l1 * l1 - l2 * l2 + dist * dist) / (2.0 * dist)
    var h := sqrt(maxf(l1 * l1 - a * a, 0.0))
    var pole: Vector3 = (inv.basis * pole_world).normalized()
    var perp := pole - u * pole.dot(u)
    if perp.length() < 0.05:
        perp = Vector3.UP - u * u.y
    perp = perp.normalized()
    var e_des := s_pos + u * a + perp * h
    _rotate_bone_toward(skel, arm, e_pos - s_pos, e_des - s_pos)
    # re-read after the upper-arm rotation, then aim the forearm
    e_pos = skel.get_bone_global_pose(fore).origin
    h_pos = skel.get_bone_global_pose(hand).origin
    _rotate_bone_toward(skel, fore, h_pos - e_pos, t_pos - e_pos)

## Rotate a bone in skeleton space so its child direction swings from
## `from_dir` to `to_dir`, preserving its pose position/scale.
static func _rotate_bone_toward(skel: Skeleton3D, bone: int,
        from_dir: Vector3, to_dir: Vector3) -> void:
    if from_dir.length() < 0.01 or to_dir.length() < 0.01:
        return
    var q := Quaternion(from_dir.normalized(), to_dir.normalized())
    var global_pose := skel.get_bone_global_pose(bone)
    var new_global := Transform3D(Basis(q) * global_pose.basis,
        global_pose.origin)
    var parent := skel.get_bone_parent(bone)
    var parent_global := skel.get_bone_global_pose(parent) if parent >= 0 \
        else Transform3D.IDENTITY
    var local := parent_global.affine_inverse() * new_global
    skel.set_bone_pose_rotation(bone,
        local.basis.orthonormalized().get_rotation_quaternion())

## v5.7 wrist orientation on the gun (child H): position IK alone left
## hands latkay/muday -- palm flat under the mag, fingers spread beside
## the grip. Mixamo hand bone: Y = finger direction, Z = palm facing.
## Desired wrap in gun space (x = gun's right side, y = top, z = stock):
## right hand palm against the grip's right side, fingers across/down/
## back around it (index loose on trigger via LifeRig curl); left hand
## palm up under the handguard/foregrip, fingers across and curling up
## the far side. gun_basis_world = held gun mount basis (orthonormal).
## Child AM: desired wrap axes [finger_dir, palm_facing] in the
## same space as gun_basis (world for orient, player-local for the
## carry target). Single source so IK target + wrist orientation
## can never disagree about where the palm sits.
static func hand_wrap_axes(side: String, gun_basis: Basis,
        style := "grip") -> Array:
    var gx := gun_basis.x.normalized()
    var gy := gun_basis.y.normalized()
    var gz := gun_basis.z.normalized()
    var fy: Vector3  # finger direction
    var pz: Vector3  # palm facing
    # bone Z = palm facing (verified 12 Dec crops: palm to camera when
    # pz pointed at camera); fingers flex toward pz
    # fingers wrap perpendicular to the grip axis (-gy below the
    # barrel; gz for the stick top grip): project fy off that axis
    if side == "Right" and style == "forestock":
        # sniper kandha: palm up under the forestock, fingers across
        fy = gx * 0.70 - gz * 0.30
        fy = (fy - gy * fy.dot(gy)).normalized()
        pz = (gy * 0.85 - gx * 0.25).normalized()
    elif side == "Right" and style == "top":
        # LMG stick: palm down over the top, fingers across/down
        fy = gx - gy * 0.50
        fy = (fy - gz * fy.dot(gz)).normalized()
        pz = (-gz * 0.90 + gy * 0.25).normalized()
    elif side == "Right" and style == "handle":
        # melee handle: fingers across the handle, palm back-down
        fy = -gx * 0.80 + gz * 0.20
        fy = (fy - gy * fy.dot(gy)).normalized()
        pz = (-gy * 0.60 - gx * 0.50).normalized()
    elif side == "Right":
        fy = -gx * 0.75 - gz * 0.45
        fy = (fy - gy * fy.dot(gy)).normalized()
        pz = (-gx * 0.85 + gy * 0.25).normalized()
    else:
        fy = -gx * 0.80 - gz * 0.20
        fy = (fy - gy * fy.dot(gy)).normalized()
        pz = (gy * 0.90 + gx * 0.20).normalized()
    pz = (pz - fy * pz.dot(fy)).normalized()
    return [fy, pz]

## Child AM palm offset: wrist (Hand bone origin, the old IK
## target) -> palm centre. Wrist->middle knuckle measures ~104mm
## on this rig, palm centre ~half of it along the finger dir,
## plus 10mm toward the palm hollow (grip cylinder centre sits
## off the palm surface, inside the finger curl). IK targets are
## grip_point - palm_offset, so the PALM lands on the grip axis;
## before this the palm sat 52-58mm beside it (AM harness
## rpalm_grip/lpalm_fore) and fingers wrapped empty air.
static func palm_offset(side: String, gun_basis: Basis,
        style := "grip") -> Vector3:
    var axes := hand_wrap_axes(side, gun_basis, style)
    return axes[0] * 0.052 + axes[1] * 0.010

static func orient_hand_on_gun(skel: Skeleton3D, side: String,
        gun_basis_world: Basis, weight: float,
        style := "grip") -> void:
    if skel == null or weight <= 0.01:
        return
    var hand := skel.find_bone("mixamorig_" + side + "Hand")
    if hand < 0:
        return
    var axes := hand_wrap_axes(side, gun_basis_world, style)
    var fy: Vector3 = axes[0]
    var pz: Vector3 = axes[1]
    var px := fy.cross(pz).normalized()
    # desired is world; bone global pose is skeleton space
    var desired := (skel.global_transform.basis.orthonormalized()
        .inverse() * Basis(px, fy, pz)).orthonormalized()
    var global_pose := skel.get_bone_global_pose(hand)
    var cur_q := global_pose.basis.orthonormalized() \
        .get_rotation_quaternion()
    var want_q := desired.get_rotation_quaternion()
    if cur_q.dot(want_q) < 0.0:
        want_q = -want_q
    var q := cur_q.slerp(want_q, clampf(weight, 0.0, 1.0))
    var new_global := Transform3D(Basis(q), global_pose.origin)
    var parent := skel.get_bone_parent(hand)
    var parent_global := skel.get_bone_global_pose(parent) \
        if parent >= 0 else Transform3D.IDENTITY
    # child AF finger-proof root cause: new_global/parent_global are
    # SKELETON-space (desired already converted above); the extra
    # skel.global_transform inverse here rotated the hand by the
    # player's yaw again -- fingers folded back into the forearm
    # (stub hand in every handgrip/handfore proof shot). Same form
    # as _rotate_bone_toward.
    var local := parent_global.affine_inverse() * new_global
    skel.set_bone_pose_rotation(hand,
        local.basis.orthonormalized().get_rotation_quaternion())

## World-space palm plants on a vault ledge. Forward vault/climb: both
## palms flat on the top edge, shoulder-width apart along the ledge.
## Sideways vault: only the obstacle-side palm plants (centre of the
## ledge), the other hand keeps the gun. Returns {left, right} with
## Vector3.INF for a hand that does not plant.
static func vault_plant_points(ledge: Vector3, dir: Vector3,
        sideways: bool, side_sign: float) -> Dictionary:
    var f := Vector3(dir.x, 0, dir.z)
    f = f.normalized() if f.length() > 0.01 else Vector3(0, 0, -1)
    var lateral := Vector3(-f.z, 0, f.x)
    # palm on the surface, shifted toward the far edge: by mid-vault
    # the pitched shoulders are already past the near edge, and a
    # near-edge plant would be behind them and out of arm reach
    var top := ledge + f * 0.28 + Vector3(0, 0.03, 0)
    if sideways:
        return {"left": top if side_sign < 0.0 else Vector3.INF,
            "right": top if side_sign >= 0.0 else Vector3.INF}
    # lateral is the player's right when facing along f
    return {"left": top - lateral * 0.23, "right": top + lateral * 0.23}

## Plant envelope over vault progress t: reach in, hold while the body
## passes over the ledge, release before the landing. 0..1.
static func vault_plant_weight(t: float) -> float:
    var w := clampf(minf(t / 0.22, (1.0 - t) / 0.26), 0.0, 1.0)
    return w * w * (3.0 - 2.0 * w)

static func _mat(albedo: Color, rough: float, tex: Texture2D = null,
        uv_scale := 2.2, metallic := 0.0, normal_tex: Texture2D = null,
        normal_scale := 0.7, alpha_scissor := false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = albedo
    if tex:
        m.albedo_texture = tex
        m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
    if normal_tex:
        m.normal_enabled = true
        m.normal_texture = normal_tex
        m.normal_scale = normal_scale
        if not tex:
            m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
    m.roughness = rough
    m.metallic = metallic
    if alpha_scissor:
        # child L: hair cards / tattoo paint carry alpha; without
        # scissor they render as solid sticks / opaque arm band
        m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
        m.alpha_scissor_threshold = 0.42
        m.cull_mode = BaseMaterial3D.CULL_DISABLED
    return m

static func _default_look() -> Dictionary:
    # v2.5: clothing slots default to the approved sheet look
    # (transparent colour = keep painted material; "none" = no gear).
    return {"character": 1,
        "helmet_style": "none", "helmet_color": Color(0, 0, 0, 0),
        "helmet_finish": "factory", "backpack_finish": "factory",
        "backpack_style": "none", "beard_style": "full",
        # child AR vest item: "auto" = purana usool (bag ho to Lv2
        # vest), "none" = band, vest1/2/3 = bag ke baghair bhi on.
        # Equipped-item look hamesha explicit style deta hai.
        "vest_style": "auto", "vest_finish": "factory",
        "jacket": "closed", "sleeves": "long",
        "pads": false, "gloves": false, "boots": false,
        "shirt_color": Color(0, 0, 0, 0),
        "pants_color": Color(0, 0, 0, 0),
        "boots_color": Color(0, 0, 0, 0),
        "gloves_style": "none", "gloves_color": Color(0, 0, 0, 0),
        "mask_style": "none", "mask_color": Color(0, 0, 0, 0),
        "cap_style": "none", "cap_color": Color(0, 0, 0, 0)}

## LAN look sync (v0.9.0): the wire format is equipped item IDs per
## category ({helmet, backpack, beard, outfit}); every client resolves
## them against the same InventoryData catalog, so style + colour match
## exactly. Unknown / wrong-category IDs are dropped (host-validated).
const LOOK_CATEGORIES := ["helmet", "backpack", "beard", "outfit",
    "shirt", "pants", "boots", "gloves", "mask", "cap",
    "vest"]  # v2.5 slots + child AR vest item (purana client ignore)

static func sanitize_look_items(items: Dictionary) -> Dictionary:
    var out := {}
    for cat in LOOK_CATEGORIES:
        var item_id := String(items.get(cat, ""))
        var item: Dictionary = InventoryData.get_item(item_id)
        if not item.is_empty() and String(item.get("category", "")) == cat:
            out[cat] = item_id
    var ch := int(items.get("character", 0))  # character select (1-9)
    if ch >= 1 and ch <= 9:
        out["character"] = ch
    return out

## Local equipped item IDs (what a LAN guest sends the host).
static func equipped_items() -> Dictionary:
    var tree := Engine.get_main_loop() as SceneTree
    if tree == null or tree.root == null:
        return {}
    var gs := tree.root.get_node_or_null("GS")
    if gs == null:
        return {}
    var out := {}
    for cat in LOOK_CATEGORIES:
        out[cat] = String(gs.inventory_equipped(cat))
    out["character"] = clampi(int(gs.profile.get("character", 1)), 1, 9)
    return sanitize_look_items(out)

static func look_from_items(items: Dictionary) -> Dictionary:
    var clean := sanitize_look_items(items)
    var lk := _default_look()
    lk["character"] = int(clean.get("character", 1))
    var helm: Dictionary = InventoryData.get_item(String(clean.get("helmet", "")))
    if not helm.is_empty():
        lk["helmet_style"] = String(helm.get("style", "dome"))
        lk["helmet_color"] = helm.get("color", Color(0, 0, 0, 0))
        lk["helmet_finish"] = String(helm.get("finish", "factory"))
    var pack: Dictionary = InventoryData.get_item(String(clean.get("backpack", "")))
    if not pack.is_empty():
        lk["backpack_style"] = String(pack.get("style", "box"))
        lk["backpack_color"] = pack.get("color", Color.GRAY).darkened(0.25)
        lk["backpack_finish"] = String(pack.get("finish", "factory"))
    var vest: Dictionary = InventoryData.get_item(String(clean.get("vest", "")))
    if not vest.is_empty():
        lk["vest_style"] = String(vest.get("style", "vest2"))
        lk["vest_finish"] = String(vest.get("finish", "factory"))
    var beard: Dictionary = InventoryData.get_item(String(clean.get("beard", "")))
    if not beard.is_empty():
        lk["beard_style"] = String(beard.get("style", "full"))
    var outfit: Dictionary = InventoryData.get_item(String(clean.get("outfit", "")))
    for key in ["jacket", "sleeves", "pads", "gloves", "boots"]:
        if outfit.has(key):
            lk[key] = outfit[key]
    # v2.5 clothing slots: painted colour replaces the sheet material
    # colour (texture dropped, cloth normal kept) in apply(); gear
    # slots (gloves/mask/cap) attach geometry in _attach_gear().
    for slot in ["shirt", "pants", "boots"]:
        var it: Dictionary = InventoryData.get_item(String(clean.get(slot, "")))
        if not it.is_empty() and String(it.get("style", "orig")) != "orig":
            lk[slot + "_color"] = it.get("color", Color(0, 0, 0, 0))
    for slot in ["gloves", "mask", "cap"]:
        var it2: Dictionary = InventoryData.get_item(String(clean.get(slot, "")))
        if not it2.is_empty() and String(it2.get("style", "none")) != "none":
            lk[slot + "_style"] = String(it2.get("style", "paint"))
            lk[slot + "_color"] = it2.get("color", Color.GRAY)
    return lk

## Equipped-inventory look from the GS autoload (local player / lobby).
static func _equipped_look() -> Dictionary:
    return look_from_items(equipped_items())

static func _resolve_look(inst: Node, look: Dictionary) -> Dictionary:
    if not look.is_empty():
        var lk := _default_look()
        for k in look:
            lk[k] = look[k]
        return lk
    # match: find the owning player node (mode/pname set by match.gd)
    var n: Node = inst
    while n != null:
        var mode = n.get("mode")
        if mode != null and String(mode) != "":
            # LAN-synced look (guest's own helmet/beard/outfit/backpack)
            # wins over every local guess; match.gd sets net_look_items
            # before spawn and re-applies when a profile arrives late.
            var synced = n.get("net_look_items")
            if synced is Dictionary and not (synced as Dictionary).is_empty():
                return look_from_items(synced)
            if String(mode) == "human":
                var own := _equipped_look()
                # v4.0 (Omer): equipped helmet show/hide sirf APNAY
                # character par; bot/enemy/remote hamesha show.
                if bool(GS.settings.get("hide_own_helmet", false)):
                    own["helmet_style"] = "none"
                return own
            # bot / unsynced remote: deterministic variety from the name
            # so the squad does not look cloned
            return bot_look(String(n.get("pname")))
        n = n.get_parent()
    return _default_look()

## v0.8 variant objects in the GLB -> visible for this look?
static func _variant_visible(node_name: String, lk: Dictionary) -> bool:
    var character := int(lk.get("character", 1))
    if character >= 1 and character <= 9:
        # v2.4: only this character's bodies/details show; every soldier
        # object (main mesh, helmet, pads, variant gear) stays hidden
        return node_name.begins_with("Char%d" % character)
    if node_name.begins_with("Char"):
        return false
    var helm := String(lk.get("helmet_style", "dome"))
    var beard := String(lk.get("beard_style", "full"))
    match node_name:
        "SoldierHelmet":
            return helm in ["dome", "visor"]
        "SoldierCap":
            return helm == "cap"
        "SoldierBoonie":
            return helm == "boonie"
        "SoldierHairTop", "SoldierHeadShell":
            return helm in ["cap", "boonie", "bare"]
        "SoldierBeard":
            return beard == "full"
        "SoldierBeardShort":
            return beard == "short"
        "SoldierBeardGoatee":
            return beard == "goatee"
        "SoldierMoustacheL", "SoldierMoustacheR":
            return beard != "clean"
        "JacketOpenL", "JacketOpenR", "TeePanel":
            return String(lk.get("jacket", "closed")) == "open"
        "RolledCuffL", "RolledCuffR", "ForearmSkinL", "ForearmSkinR":
            return String(lk.get("sleeves", "long")) == "rolled"
        "ElbowPadL", "ElbowPadR", "KneePadL", "KneePadR":
            return bool(lk.get("pads", false))
        "GloveDetailL", "GloveDetailR":
            return bool(lk.get("gloves", false))
        "BootTopL", "BootTopR":
            return bool(lk.get("boots", false))
    return true

static func _helm_tint(lk: Dictionary, fallback: Color) -> Color:
    var c: Color = lk.get("helmet_color", Color(0, 0, 0, 0))
    return c if c.a > 0.0 else fallback

## variant: woodland | desert | dark. accent: muted team/outfit colour used
## only on small parts (shoulder pads / helmet band), never the whole uniform.
## lobby: bigger idle life + gun-inspect sway (character_preview).
## look: equip-variant dict (helmet_style/color, backpack_style, beard_style,
## jacket, sleeves, pads, gloves, boots); empty = auto-resolve (see header).
static func apply(inst: Node, variant := "woodland", accent := Color(0.35, 0.4, 0.3),
        backpack_color := Color(0, 0, 0, 0), lobby := false,
        look := {}) -> Array:
    ensure_shared_anims(inst)  # v4.2: char6-9 shared clips (see above)
    var lk := _resolve_look(inst, look)
    if backpack_color.a <= 0.0 and lk.has("backpack_color"):
        backpack_color = lk["backpack_color"]
    var camo := _tex(CAMO.get(variant, CAMO["woodland"]))
    var skin_tex := _tex("res://assets/textures/skin.jpg")
    # v0.7.0 painted skin atlas (stubble/lips/nostrils/ears/neck shadow +
    # glove detail); UVs remapped into it in blender_skin_v07.py
    var skin_paint := _tex("res://assets/models_v03/skin_paint.png")
    var cloth_n := _tex("res://assets/textures/cloth_folds_normal.png")
    var skin_n := _tex("res://assets/textures/skin_normal.png")
    var mats := {
        # uniform jacket + trousers: camo fabric, desaturated toward the
        # muted PUBG palette, folds/seams/weave normal detail
        "Character_Main": _mat(Color(0.94, 1.00, 0.88), 0.94, camo, 3.1, 0.0, cloth_n, 1.25),
        "Pants": _mat(Color(0.82, 0.88, 0.76), 0.94, camo, 3.1, 0.0, cloth_n, 1.25),
        # skin: warm realistic tone, slight sheen, pore detail
        "Skin": _mat(Color(0.84, 0.66, 0.52), 0.58, skin_tex, 1.6, 0.0, skin_n, 0.8),
        # helmet / vest / gear: matte olive-grey polymer & webbing
        "DarkGrey": _mat(Color(0.23, 0.25, 0.22), 0.85, null, 2.0, 0.0, cloth_n, 0.4),
        "Grey": _mat(accent.darkened(0.25), 0.8),
        "Grey2": _mat(Color(0.32, 0.34, 0.30), 0.88, null, 2.4, 0.0, cloth_n, 0.5),
        "LightGrey": _mat(Color(0.42, 0.43, 0.39), 0.85, null, 2.4, 0.0, cloth_n, 0.5),
        "Black": _mat(Color(0.08, 0.08, 0.09), 0.7),
        # boots / leather parts
        "Wood": _mat(Color(0.30, 0.22, 0.15), 0.8),
        "DarkWood": _mat(Color(0.20, 0.15, 0.10), 0.82),
        "Red": _mat(accent.darkened(0.35), 0.8),
        # realistic soldier (CC-BY BAMEN) material names
        # v1.5 camo vibrancy (was grey-muted)
        "Soldier_Clothes": _mat(Color(0.95, 1.00, 0.88), 0.94, camo, 3.1, 0.0, cloth_n, 1.25),
        "Soldier_Fabric": _mat(Color(0.84, 0.89, 0.78), 0.94, camo, 3.1, 0.0, cloth_n, 1.25),
        "Soldier_Armor": _mat(Color(0.42, 0.50, 0.36), 0.86, camo, 3.0, 0.0, cloth_n, 0.6),
        "Soldier_Flesh": _mat(Color(1.20, 1.06, 0.94), 0.50, skin_paint, 1.0, 0.0, skin_n, 0.65),  # v2.1 lift: face under helmet shadow
        # hands/forearms: painted tactical-glove panel of the atlas
        "Soldier_Skin": _mat(Color(0.93, 0.88, 0.83), 0.58, skin_paint, 1.0, 0.0, skin_n, 0.65),
        "Soldier_Iron": _mat(Color(0.32, 0.36, 0.30), 0.55, null, 2.0, 0.40),  # v2.1 params aligned w/ Metal: one merge bucket  # v1.8 matte helmet (was shiny blue-grey dome)
        "Soldier_Metal": _mat(Color(0.42, 0.44, 0.42), 0.50, null, 1.0, 0.55),  # v2.1 params aligned w/ Iron: one merge bucket  # v1.5 gun-metal
        "Soldier_Elements": _mat(accent.darkened(0.2), 0.8),
        "Soldier_Shoes": _mat(Color(0.16, 0.13, 0.10), 0.85),
        "Soldier_Boots": _mat(Color(0.13, 0.11, 0.09), 0.85),
        # visor surface is the face itself -> skin, beard/eyes added below
        "Soldier_Glass": _mat(Color(1.20, 1.06, 0.94), 0.50, skin_paint, 1.0, 0.0, skin_n, 0.65),  # v2.1 lift: face under helmet shadow
        # baked Blender beard/hair geometry: strand texture, dark brown
        # (v0.8 darkened — v0.7 read light ginger in close-ups)
        "Soldier_Beard": _mat(Color(0.97, 0.83, 0.69), 0.92, _tex("res://assets/textures/hair_strands.jpg"), 5.0),  # v1.8 strand tex mean is 0.21: old tint multiplied beard to black blob
        "Soldier_Hair": _mat(Color(0.82, 0.70, 0.59), 0.90, _tex("res://assets/textures/hair_strands.jpg"), 5.5),  # v1.8 hair sheen/strand read
        # v0.8 equip-variant geometry (cap/boonie take the equipped tint)
        "Soldier_Cap": _mat(_helm_tint(lk, Color(0.34, 0.38, 0.30)), 0.94, camo, 2.6, 0.0, cloth_n, 0.6),
        "Soldier_Boonie": _mat(_helm_tint(lk, Color(0.40, 0.42, 0.32)), 0.95, camo, 2.6, 0.0, cloth_n, 0.65),
        "Soldier_Jacket": _mat(Color(0.78, 0.84, 0.70), 0.94, camo, 3.1, 0.0, cloth_n, 1.25),
        "Soldier_Tee": _mat(Color(0.23, 0.25, 0.21), 0.96),
        "Soldier_Pad": _mat(Color(0.13, 0.14, 0.12), 0.72),
        "Soldier_Glove": _mat(Color(0.16, 0.16, 0.15), 0.85),
        "Soldier_BootTop": _mat(Color(0.06, 0.05, 0.04), 0.82),
        "Soldier_Forearm": _mat(Color(0.80, 0.62, 0.48), 0.58, skin_tex, 1.8, 0.0, skin_n, 0.8),
        "Soldier_Strap": _mat(Color(0.13, 0.14, 0.12), 0.95),
        # v2.4 approved-character clothing (painted from the sheets)
        # CE P6: sheet-sampled own textures (gen_ce_ref14_textures.py),
        # tints neutral ~0.5-0.65 (blown-out tee/royal jeans/saturated
        # bomber khatam), har kapray ka apna BX normal.
        "Char1Shirt": _mat(Color(0.42, 0.43, 0.44), 0.96, _tex("res://assets/textures/de_tee_plain.png"), 2.2, 0.0, _tex("res://assets/textures/ce_tee1_n.png"), 0.60),  # EM sleeve arm-axis v13, collar v11 scoop, tint halka V band kam
        "Char_TeeWhite": _mat(Color(0.46, 0.46, 0.45), 0.94, _tex("res://assets/textures/ce_tee3.png"), 2.2, 0.0, _tex("res://assets/textures/ce_tee3_n.png"), 0.45),
        "Char_TeeBlack": _mat(Color(0.62, 0.62, 0.63), 0.94, _tex("res://assets/textures/ce_tee4.png"), 2.2, 0.0, _tex("res://assets/textures/ce_tee4_n.png"), 0.45),
        "Char_Denim": _mat(Color(0.56, 0.56, 0.58), 0.94, _tex("res://assets/textures/ce_jeans1.png"), 2.0, 0.0, _tex("res://assets/textures/ce_jeans1_n.png"), 0.5),
        "Char_DenimDark": _mat(Color(0.52, 0.52, 0.54), 0.94, _tex("res://assets/textures/ce_jeans1.png"), 2.0, 0.0, _tex("res://assets/textures/ce_jeans1_n.png"), 0.5),
        "Char_Hoodie": _mat(Color(0.62, 0.62, 0.63), 0.96, _tex("res://assets/textures/ce_hoodie2.png"), 2.2, 0.0, _tex("res://assets/textures/ce_hoodie2_n.png"), 0.5),
        "Char_CargoOlive": _mat(Color(0.58, 0.58, 0.56), 0.94, _tex("res://assets/textures/ce_cargo2.png"), 2.0, 0.0, _tex("res://assets/textures/ce_cargo2_n.png"), 0.5),
        "Char_Quilt": _mat(Color(0.58, 0.58, 0.56), 0.90, _tex("res://assets/textures/ce_bomber3.png"), 3.0, 0.0, _tex("res://assets/textures/ce_bomber3_n.png"), 0.55),
        "Char_Navy": _mat(Color(0.60, 0.60, 0.62), 0.94, _tex("res://assets/textures/ce_pants3.png"), 2.0, 0.0, _tex("res://assets/textures/ce_pants3_n.png"), 0.5),
        "Char_Check": _mat(Color(0.58, 0.58, 0.58), 0.94, _tex("res://assets/textures/ce_check4.png"), 6.0, 0.0, _tex("res://assets/textures/ce_check4_n.png"), 0.4),
        "Char_Khaki": _mat(Color(0.58, 0.57, 0.55), 0.94, _tex("res://assets/textures/ce_shorts4.png"), 2.0, 0.0, _tex("res://assets/textures/ce_shorts4_n.png"), 0.5),
        "Char3Cap": _mat(Color(0.60, 0.60, 0.61), 0.94, _tex("res://assets/textures/ce_cap3.png"), 2.0, 0.0, _tex("res://assets/textures/ce_cap3_n.png"), 0.4),
        "Char4Gloves": _mat(Color(0.10, 0.10, 0.11), 0.78, null, 2.0, 0.0, cloth_n, 0.55),
        "Char_Leather": _mat(Color(0.52, 0.43, 0.36), 0.72, _tex("res://assets/textures/char_leather_brown.jpg"), 2.2, 0.0, cloth_n, 0.35),
        "Char_Sole": _mat(Color(0.78, 0.77, 0.74), 0.85),
        "Char_SneakerDark": _mat(Color(1.1, 1.1, 1.15), 0.82, _tex("res://assets/textures/char_sneaker_dark.jpg"), 2.4, 0.0, cloth_n, 0.4),
        "Char_SneakerWhite": _mat(Color(1.0, 1.0, 1.0), 0.82, _tex("res://assets/textures/char_sneaker_white.jpg"), 2.4, 0.0, cloth_n, 0.4),
        "Char_Black": _mat(Color(0.07, 0.07, 0.08), 0.85, null, 2.4, 0.0, cloth_n, 0.5),
        "Char_Skin": _mat(Color(0.94, 0.82, 0.72), 0.56, skin_tex, 1.6, 0.0, skin_n, 0.6),
        "Char_HairDark": _mat(Color(0.62, 0.52, 0.44), 0.90, _tex("res://assets/textures/hair_strands.jpg"), 3.2),
        "Char_HairBlack": _mat(Color(0.42, 0.38, 0.34), 0.92, _tex("res://assets/textures/hair_strands.jpg"), 3.2),
        "Char_HairBrown": _mat(Color(0.48, 0.38, 0.30), 0.88, _tex("res://assets/textures/hair_strands.jpg"), 3.2),
        "Char_HairBrownLight": _mat(Color(0.72, 0.58, 0.46), 0.88, _tex("res://assets/textures/hair_strands.jpg"), 3.2),
        "Char_Beard": _mat(Color(0.82, 0.74, 0.68), 0.94, _tex("res://assets/textures/hair_strands.jpg"), 3.0),  # CE brown lift
        # v2.6 painted faces (sheet skin/brows/eyes/nose/lips/stubble/
        # beard-edge/makeup per character, mapped on the face-panel UV)
        "Char1Face": _mat(Color(0.94, 0.86, 0.80), 0.52, _tex("res://assets/textures/char_face1.png"), 1.0, 0.0, skin_n, 0.35),
        "Char2Face": _mat(Color(0.95, 0.87, 0.81), 0.54, _tex("res://assets/textures/char_face2.png"), 1.0, 0.0, skin_n, 0.35),
        "Char3Face": _mat(Color(0.94, 0.86, 0.80), 0.48, _tex("res://assets/textures/char_face3.png"), 1.0, 0.0, skin_n, 0.3),
        "Char4Face": _mat(Color(0.94, 0.86, 0.80), 0.52, _tex("res://assets/textures/char_face4.png"), 1.0, 0.0, skin_n, 0.35),
        # per-character skin tint (head shell/nose/ears/neck/arms/hands);
        # skin.jpg mean is mid-brown, tints lift it to each sheet tone
        "Char1Skin": _mat(Color(0.68, 0.52, 0.42), 0.58, null, 2.2, 0.0, skin_n, 0.18),  # CE flat garam sampled
        "Char2Skin": _mat(Color(0.66, 0.51, 0.41), 0.58, null, 2.2, 0.0, skin_n, 0.18),
        "Char3Skin": _mat(Color(0.72, 0.56, 0.46), 0.56, null, 2.2, 0.0, skin_n, 0.16),
        "Char4Skin": _mat(Color(0.62, 0.48, 0.39), 0.58, null, 2.2, 0.0, skin_n, 0.18),
        # v3.2 per-char 1024 skin: shared 512 JPEG skin (male 1/2/4, female
        # makeup grade 3), per-character tint = sheet tone; uv scale 1
        # (hm08 atlas UVs are authored, not tiled)
        "Char1MhSkin": _mat(Color(0.84, 0.80, 0.77), 0.58, _tex("res://assets/textures/mh_skin1.jpg"), 1.0, 0.0, skin_n, 0.30),
        "Char2MhSkin": _mat(Color(0.84, 0.80, 0.77), 0.60, _tex("res://assets/textures/mh_skin2.jpg"), 1.0, 0.0, skin_n, 0.30),
        "Char3MhSkin": _mat(Color(0.86, 0.82, 0.79), 0.54, _tex("res://assets/textures/mh_skin3.jpg"), 1.0, 0.0, skin_n, 0.25),
        "Char4MhSkin": _mat(Color(0.84, 0.80, 0.77), 0.58, _tex("res://assets/textures/mh_skin4.jpg"), 1.0, 0.0, skin_n, 0.30),
        "Char1MhEye": _mat(Color(0.64, 0.62, 0.60), 0.42, _tex("res://assets/textures/mh_eye.jpg"), 1.0),  # HT googly: mh_eye lum.751, tint peers EyeWhite.52-.60 band, eye GLB sink4mm
        "Char2MhEye": _mat(Color(0.96, 0.94, 0.92), 0.30, _tex("res://assets/textures/mh_eye.jpg"), 1.0),
        "Char3MhEye": _mat(Color(0.96, 0.94, 0.92), 0.30, _tex("res://assets/textures/mh_eye.jpg"), 1.0),
        "Char4MhEye": _mat(Color(0.96, 0.94, 0.92), 0.30, _tex("res://assets/textures/mh_eye.jpg"), 1.0),
        # v2.9 CC0 MakeHuman hair cards (short03/short01/ponytail01/
        # short02): alpha-scissor strand diffuse, uv scale 1 (authored
        # card UVs); tint = sheet hair tone over the CC0 diffuse colour.
        # Scalp underlay + brows + beard keep the solid Char_Hair* mats.
        "Char1MhHair": _mat(Color(0.92, 0.89, 0.86), 0.94, _tex("res://assets/textures/mh_hair1.png"), 2.0),  # DJ strand scale dome kam  # HQ tex contrast stretch p50.124->.191, albedo wapas 
        "Char2MhHair": _mat(Color(0.88, 0.86, 0.85), 0.76, _tex("res://assets/textures/mh_hair2.png"), 1.0),
        "Char3MhHair": _mat(Color(0.88, 0.86, 0.85), 0.72, _tex("res://assets/textures/mh_hair3.png"), 1.0),
        "Char4MhHair": _mat(Color(0.88, 0.86, 0.85), 0.74, _tex("res://assets/textures/mh_hair4.png"), 1.0),
        # v3.3 layered strand cards (own geometry/texture, alpha tips) +
        # dark matte scalp underlay so card gaps read as shadow depth
        "Char1MhCards": _mat(Color(0.90, 0.87, 0.84), 0.74, _tex("res://assets/textures/hair_cards1.png"), 1.0, 0.0, null, 0.7, true),  # HQ cards tex stretch
        "Char2MhCards": _mat(Color(0.86, 0.84, 0.83), 0.76, _tex("res://assets/textures/hair_cards2.png"), 1.0, 0.0, null, 0.7, true),
        "Char3MhCards": _mat(Color(0.86, 0.84, 0.83), 0.72, _tex("res://assets/textures/hair_cards3.png"), 1.0, 0.0, null, 0.7, true),
        "Char4MhCards": _mat(Color(0.86, 0.84, 0.83), 0.74, _tex("res://assets/textures/hair_cards4.png"), 1.0, 0.0, null, 0.7, true),
        "Char1MhScalp": _mat(Color(0.45, 0.36, 0.28), 0.96, _tex("res://assets/textures/mh_hair1.png"), 1.0),  # EU5 scalp slab texture, flat band kam
        "Char2MhScalp": _mat(Color(0.16, 0.13, 0.12), 0.96),
        "Char3MhScalp": _mat(Color(0.34, 0.24, 0.18), 0.96),
        "Char4MhScalp": _mat(Color(0.38, 0.28, 0.20), 0.96),
        # v3.5 hands: painted dorsal/palm texture (grooves, palm lines,
        # knuckle creases; authored planar UV, scale 1) + nail shells
        "Char1Hand": _mat(Color(0.66, 0.57, 0.51), 0.56, _tex("res://assets/textures/vit_hand_ca.png"), 1.0, 0.0, _tex("res://assets/textures/vit_hand_ca_n.png"), 0.35),
        "Char2Hand": _mat(Color(0.64, 0.55, 0.49), 0.58, _tex("res://assets/textures/vit_hand_ca.png"), 1.0, 0.0, _tex("res://assets/textures/vit_hand_ca_n.png"), 0.35),
        "Char3Hand": _mat(Color(0.72, 0.63, 0.57), 0.54, _tex("res://assets/textures/vit_hand_ca.png"), 1.0, 0.0, _tex("res://assets/textures/vit_hand_ca_n.png"), 0.3),
        "Char4Hand": _mat(Color(0.68, 0.59, 0.53), 0.56, _tex("res://assets/textures/vit_hand_ca.png"), 1.0, 0.0, _tex("res://assets/textures/vit_hand_ca_n.png"), 0.35),
        "CharNail": _mat(Color(0.80, 0.62, 0.56), 0.45),
        # v3.8: lid/socket tones lightened to cheek (dark tones read as panda rings)
        # v3.6 eyelid shells + v3.7 socket-fill annulus (Blender geometry
        # over seated eyeballs); v3.7 tones deeper/warmer — v3.6 lids blew
        # out to pale grey slabs under sun+ACES, socket fill matches cheek
        "Char1Lid": _mat(Color(0.52, 0.37, 0.28), 0.72),
        "Char2Lid": _mat(Color(0.48, 0.34, 0.26), 0.72),
        "Char3Lid": _mat(Color(0.56, 0.41, 0.32), 0.70),
        "Char4Lid": _mat(Color(0.54, 0.39, 0.30), 0.72),
        "CharLash": _mat(Color(0.09, 0.06, 0.05), 0.72),
        # Char5 Vitruvian REFERENCE outfit (child F, 12 Dec: grey rib
        # tank + lace corset + tan ripped pants + copper bob, own
        # 2048/1024 painted textures; separate rewearable shells,
        # shirt/pants/shoes slots still recolour)
        # child W: clean pale skin (was brown-mottle chest bib),
        # normal calmed so chest/arms/hands read one skin tone
        "Char5Skin": _mat(Color(0.84, 0.66, 0.54), 0.78, null, 2.2, 0.0, _tex("res://assets/textures/vit_skin5_n.png"), 0.16),  # BY flat garam skin (body UV bib khatam), pore normal
        "Char5Face": _mat(Color(0.86, 0.76, 0.68), 0.62, _tex("res://assets/textures/dt_face5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_skin5_n.png"), 0.30),  # BY 2048 repaint, blown-out safedi khatam
        "Char5Mouth": _mat(Color(0.88, 0.78, 0.72), 0.46, _tex("res://assets/textures/dt_face5.png"), 1.0),  # CN mouth prim UV nose/lip region: face tex se nostril skin, hont paint (laal dots khatam)
        "Char5Shirt": _mat(Color(0.62, 0.58, 0.54), 0.92, _tex("res://assets/textures/vit_tank5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_tank5_n.png"), 0.50),  # BY warm grey 2048
        "Char5Pants": _mat(Color(0.55, 0.51, 0.46), 0.94, _tex("res://assets/textures/vit_pants5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_pants5_n.png"), 0.55),  # BY halki tan sampled, chocolate tint hataya
        "Char5Shoes": _mat(Color(0.52, 0.42, 0.34), 0.68, _tex("res://assets/textures/char_leather_brown.jpg"), 2.2, 0.0, cloth_n, 0.35),
        # child W: bright copper bob (reference) — tint no longer
        # multiplies the copper texture down to dark brown
        "Char5Hair": _mat(Color(0.62, 0.68, 0.68), 0.94, _tex("res://assets/textures/vit_hair_shell5.png"), 2.3),  # DJ strand scale helmet kam  # HP shell tex mean.444/.195/.108 copper lift (purana.19/.11/.06)
        "Char5Cards": _mat(Color(0.60, 0.66, 0.66), 0.80, _tex("res://assets/textures/vit_hair_cards5.png"), 1.0, 0.0, null, 0.7, true),  # BY bx_haircard atlas 1024  # HP cards opaque mean.48/.21/.12 lift
        "Char5Brow": _mat(Color(0.20, 0.11, 0.06), 0.85),  # FQ brow band hai, copper skin mein ghulta tha, gehra
        "Char5EyeWhite": _mat(Color(0.54, 0.52, 0.50), 0.46, _tex("res://assets/textures/vit_sclera.png"), 1.0),
        "Char5Iris": _mat(Color(1.0, 0.96, 0.90), 0.55, _tex("res://assets/textures/vit_iris5.png"), 1.0),  # BY dark brown/hazel (green ghalti fix)
        "Char5Pupil": _mat(Color(0.015, 0.012, 0.012), 0.70),
        "Char5Lid": _mat(Color(0.80, 0.70, 0.64), 0.80, _tex("res://assets/textures/vit_lid.png"), 1.0),
        "Char5Lash": _mat(Color(0.07, 0.045, 0.035), 0.50),
        "Char5Cornea": _mat(Color(1.0, 1.0, 1.0, 0.02), 0.65),
        "Char5Corset": _mat(Color(0.56, 0.52, 0.47), 0.78, _tex("res://assets/textures/vit_corset5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_corset5_n.png"), 0.40),  # BY grey-tan suede + CC0 grain
        "Char5Sleeve": _mat(Color(0.43, 0.45, 0.49), 0.95, _tex("res://assets/textures/vit_sleeve5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_sleeve5_n.png"), 0.55),  # CA apna fold normal
        "Char5Wrap": _mat(Color(0.34, 0.35, 0.37), 0.92, _tex("res://assets/textures/vit_sleeve5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_sleeve5_n.png"), 0.55),  # CA wrap bands texture mein
        "Char5Glove": _mat(Color(0.82, 0.76, 0.70), 0.68, _tex("res://assets/textures/vit_glove5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_glove5_n.png"), 0.45),  # CA fingerless glove shell leather
        "Char5Boot": _mat(Color(0.68, 0.62, 0.56), 0.66, _tex("res://assets/textures/vit_boot5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_boot5_n.png"), 0.45),  # CA boot shell leather
        "Char5Leather": _mat(Color(0.88, 0.74, 0.62), 0.66, _tex("res://assets/textures/char_leather_brown.jpg"), 2.2, 0.0, cloth_n, 0.35),  # AE: rim/glove leather brown, not black
        "Char5Dark": _mat(Color(0.36, 0.28, 0.22), 0.84, _tex("res://assets/textures/char_leather_brown.jpg"), 2.2, 0.0, cloth_n, 0.35),  # child AE: pauldron leather grain (flat tint read as slug)
        "Char5Belt": _mat(Color(0.80, 0.74, 0.68), 0.70, _tex("res://assets/textures/vit_belt5.png"), 1.0, 0.0, _tex("res://assets/textures/vit_belt5_n.png"), 0.45),  # CA belt stitch/holes texture
        "Char5Metal": _mat(Color(0.36, 0.30, 0.24), 0.58, null, 1.0, 0.55),
        "Char5Cord": _mat(Color(0.28, 0.18, 0.12), 0.85),
        "Char5Tattoo": _mat(Color(0.85, 0.80, 0.78), 0.60, _tex("res://assets/textures/vit_tattoo5.png"), 1.0, 0.0, null, 0.7, true),
        # v4.1 sheet-4 on Vitruvian base (chars 6-9, own GLBs; shirt/
        # pants/boots are separate rewearable shells, slots recolour)
        # CD P5: sheet-sampled own textures (gen_cd_ref69_textures.py),
        # tints neutral ~0.62-0.72 (blown-out safed/royal neela khatam),
        # skin flat garam sampled, iris sab dark brown (sheet), eye
        # white roshan (char7 aankhen), hair/cards texture rang carry.
        "Char6Skin": _mat(Color(0.68, 0.52, 0.42), 0.58, null, 2.2, 0.0, skin_n, 0.18),  # CD flat garam sampled #c89276
        "Char6Mouth": _mat(Color(0.56, 0.31, 0.29), 0.48),
        "Char6Shirt": _mat(Color(0.46, 0.46, 0.45), 0.94, _tex("res://assets/textures/vit_tee6.png"), 2.2, 0.0, _tex("res://assets/textures/vit_tee6_n.png"), 0.45),  # CD tee #e7e6e5 blown-out fix
        "Char6Pants": _mat(Color(0.47, 0.47, 0.49), 0.94, _tex("res://assets/textures/vit_jeans6.png"), 2.0, 0.0, _tex("res://assets/textures/vit_jeans6_n.png"), 0.5),  # CD jeans #344a5f slate
        "Char6Shoes": _mat(Color(0.52, 0.43, 0.36), 0.72, _tex("res://assets/textures/char_leather_brown.jpg"), 2.2, 0.0, cloth_n, 0.35),
        "Char6Hair": _mat(Color(0.85, 0.83, 0.82), 0.72, _tex("res://assets/textures/vit_hair_shell6.png"), 1.0),
        "Char6Stubble": _mat(Color(0.42, 0.33, 0.28), 0.85, _tex("res://assets/textures/hair_strands.jpg"), 3.4),
        "Char6EyeWhite": _mat(Color(0.72, 0.70, 0.68), 0.46, _tex("res://assets/textures/vit_sclera.png"), 1.0),
        "Char6Iris": _mat(Color(0.85, 0.80, 0.76), 0.60, _tex("res://assets/textures/vit_iris6.png"), 1.0),  # child AI brown iris  # v5.3 rougher/darker: pupil survives sun
        "Char6Lid": _mat(Color(0.92, 0.85, 0.80), 0.80, _tex("res://assets/textures/vit_lid.png"), 1.0),  # v5.5 darker warm, pale lower arc
        "Char6UpLid": _mat(Color(0.90, 0.88, 0.86), 0.80, _tex("res://assets/textures/vit_lid.png"), 1.0),  # v5.4 shadow gradient, orange crescent fix
        "Char6Lash": _mat(Color(0.17, 0.13, 0.11), 0.55),
        "Char6Cornea": _mat(Color(1.0, 1.0, 1.0, 0.02), 0.14),
        "Char6Pupil": _mat(Color(0.015, 0.012, 0.012), 0.70),  # v5.5 matte, no 2nd dot
        "Char7Skin": _mat(Color(0.66, 0.51, 0.41), 0.58, null, 2.2, 0.0, skin_n, 0.18),  # CD sampled #bd8b79
        "Char7Mouth": _mat(Color(0.52, 0.29, 0.27), 0.48),
        "Char7Shirt": _mat(Color(0.58, 0.58, 0.59), 0.96, _tex("res://assets/textures/vit_hoodie7.png"), 2.2, 0.0, _tex("res://assets/textures/vit_hoodie7_n.png"), 0.5),  # CD hoodie kaala #2c2c2c (grey-blue khatam)
        "Char7Pants": _mat(Color(0.55, 0.55, 0.53), 0.94, _tex("res://assets/textures/vit_cargo7.png"), 2.0, 0.0, _tex("res://assets/textures/vit_cargo7_n.png"), 0.5),  # CD cargo #3a392d
        "Char7Shoes": _mat(Color(0.65, 0.65, 0.68), 0.82, _tex("res://assets/textures/char_sneaker_dark.jpg"), 2.4, 0.0, cloth_n, 0.4),
        "Char7Hair": _mat(Color(1.02, 0.98, 0.94), 0.94, _tex("res://assets/textures/vit_hair_shell7.png"), 2.3),  # DJ strand scale helmet kam  # HQ shell tex contrast p50.136->.185, albedo wapas
        "Char7Brow": _mat(Color(0.10, 0.06, 0.04), 0.90),  # EC brow gehra, pale patch kam
        "Char7Accent": _mat(Color(0.10, 0.10, 0.11), 0.9),
        "Char7EyeWhite": _mat(Color(0.52, 0.50, 0.48), 0.46, _tex("res://assets/textures/vit_sclera.png"), 1.0),  # ET crescent safedi kam, eyeball sink GLB mein
        "Char7Iris": _mat(Color(0.95, 0.82, 0.68), 0.50,  _tex("res://assets/textures/vit_iris7.png"), 1.0),  # EX iris texture desat dark brown, tint neutral (orange ring khatam)
        "Char7Lid": _mat(Color(0.66, 0.50, 0.40), 0.86),  # DJ socket saaya halka  # CN lid tex kaala saaya tha, flat skin,
        "Char7UpLid": _mat(Color(0.62, 0.47, 0.38), 0.88),  # EP pale arc kam, socket saaya  # CN flat skin lid,
        "Char7Lash": _mat(Color(0.25, 0.20, 0.17), 0.55),
        "Char7Cornea": _mat(Color(1.0, 1.0, 1.0, 0.02), 0.14),
        "Char7Pupil": _mat(Color(0.015, 0.012, 0.012), 0.70),  # v5.5 matte, no 2nd dot
        "Char8Skin": _mat(Color(0.72, 0.56, 0.46), 0.56, null, 2.2, 0.0, skin_n, 0.16),  # CD garam pale
        "Char8Mouth": _mat(Color(0.62, 0.35, 0.33), 0.46),
        "Char8Shirt": _mat(Color(0.58, 0.58, 0.56), 0.90, _tex("res://assets/textures/vit_bomber8.png"), 5.5, 0.0, _tex("res://assets/textures/vit_bomber8_n.png"), 0.55),  # CD bomber #4e4c3e olive-grey
        "Char8Shirt2": _mat(Color(0.57, 0.56, 0.55), 0.97, _tex("res://assets/textures/dr_tee8.png"), 1.0, 0.0, _tex("res://assets/textures/ce_tee3_n.png"), 0.30),  # DO grey drape fold/seam texture slab break
        "Char8ShirtFlap": _mat(Color(0.58, 0.58, 0.56), 0.90, _tex("res://assets/textures/vit_bomber8.png"), 1.0, 0.0, _tex("res://assets/textures/vit_bomber8_n.png"), 0.55),  # CD flap box UV scale alag
        "Char8Pants": _mat(Color(0.50, 0.50, 0.52), 0.94, _tex("res://assets/textures/vit_pants8.png"), 2.0, 0.0, _tex("res://assets/textures/vit_pants8_n.png"), 0.5),  # CD pants #2e3241 navy slate
        "Char8Shoes": _mat(Color(0.52, 0.43, 0.36), 0.72, _tex("res://assets/textures/char_leather_brown.jpg"), 2.2, 0.0, cloth_n, 0.35),
        "Char8Hair": _mat(Color(0.85, 0.83, 0.82), 0.96, _tex("res://assets/textures/vit_hair_shell8.png"), 2.3),  # DJ strand scale dome kam
        "Char8Cap": _mat(Color(0.70, 0.72, 0.78), 0.94, _tex("res://assets/textures/dt_cap8.png"), 1.0, 0.0, cloth_n, 0.4),  # HJ muted navy: tex mean .277/.308/.378 x albedo .92 halka neela tha, ab .19/.22/.29
        "Char8Accent": _mat(Color(0.16, 0.17, 0.16), 0.7),
        "Char8EyeWhite": _mat(Color(0.60, 0.58, 0.56), 0.46, _tex("res://assets/textures/vit_sclera.png"), 1.0),
        "Char8Iris": _mat(Color(0.85, 0.80, 0.76), 0.60, _tex("res://assets/textures/vit_iris8.png"), 1.0),  # CD dark brown (green ghalti fix, sheet)
        "Char8Lid": _mat(Color(0.74, 0.60, 0.52), 0.80, _tex("res://assets/textures/vit_lid.png"), 1.0),  # EU ring skin-jaisa
        "Char8UpLid": _mat(Color(0.76, 0.62, 0.54), 0.80, _tex("res://assets/textures/vit_lid.png"), 1.0),  # EU ring skin-jaisa
        "Char8Lash": _mat(Color(0.18, 0.14, 0.12), 0.52),
        "Char8Cornea": _mat(Color(1.0, 1.0, 1.0, 0.02), 0.14),
        "Char8Pupil": _mat(Color(0.015, 0.012, 0.012), 0.70),  # v5.5 matte, no 2nd dot
        "Char9Skin": _mat(Color(0.69, 0.53, 0.43), 0.58, null, 2.2, 0.0, skin_n, 0.18),  # CD sampled #b78573
        "Char9Mouth": _mat(Color(0.58, 0.33, 0.31), 0.48),
        "Char9Shirt": _mat(Color(0.58, 0.58, 0.58), 0.94, _tex("res://assets/textures/vit_check9.png"), 7.0, 0.0, _tex("res://assets/textures/vit_check9_n.png"), 0.4),  # CD check sheet scale ~4.5cm
        "Char9Shirt2": _mat(Color(0.55, 0.55, 0.56), 0.96, _tex("res://assets/textures/vit_tee9.png"), 2.2, 0.0, cloth_n, 0.72),  # CS tee kaala panel khatam, charcoal texture lift
        "Char9ShirtFlap": _mat(Color(0.58, 0.58, 0.58), 0.94, _tex("res://assets/textures/vit_check9.png"), 1.0, 0.0, _tex("res://assets/textures/vit_check9_n.png"), 0.4),  # CD flap box UV scale alag
        "Char9Pants": _mat(Color(0.56, 0.55, 0.53), 0.94, _tex("res://assets/textures/vit_shorts9.png"), 2.0, 0.0, _tex("res://assets/textures/vit_shorts9_n.png"), 0.5),  # CD shorts #8e7c62 khaki
        "Char9Shoes": _mat(Color(0.62, 0.62, 0.62), 0.82, _tex("res://assets/textures/char_sneaker_white.jpg"), 2.4, 0.0, cloth_n, 0.4),
        "Char9Hair": _mat(Color(0.82, 0.80, 0.78), 0.72, _tex("res://assets/textures/vit_hair_shell9.png"), 1.0),  # CD crown patch fix
        "Char9Stubble": _mat(Color(0.48, 0.39, 0.33), 0.85, _tex("res://assets/textures/hair_strands.jpg"), 3.4),
        "Char9Legs": _mat(Color(0.66, 0.50, 0.40), 0.58, null, 1.2, 0.0, skin_n, 0.25),  # CD taangein safed nahi, skin sampled
        "Char9Gloves": _mat(Color(0.10, 0.10, 0.11), 0.78, null, 2.0, 0.0, cloth_n, 0.55),  # child AE: form reads, not black disc
        "Char9Accent": _mat(Color(0.14, 0.14, 0.15), 0.92, null, 2.4, 0.0, cloth_n, 0.7),  # child AE gaiter cloth
        "Char9EyeWhite": _mat(Color(0.72, 0.70, 0.68), 0.46, _tex("res://assets/textures/vit_sclera.png"), 1.0),
        "Char9Iris": _mat(Color(0.85, 0.80, 0.76), 0.60, _tex("res://assets/textures/vit_iris9.png"), 1.0),  # CD dark brown (blue ghalti fix, sheet)
        "Char9Lid": _mat(Color(0.93, 0.86, 0.81), 0.80, _tex("res://assets/textures/vit_lid.png"), 1.0),
        "Char9UpLid": _mat(Color(0.91, 0.89, 0.87), 0.80, _tex("res://assets/textures/vit_lid.png"), 1.0),  # v5.4 gradient: flat lid was the orange crescent
        "Char9Lash": _mat(Color(0.17, 0.13, 0.11), 0.55),
        "Char9Cornea": _mat(Color(1.0, 1.0, 1.0, 0.02), 0.14),
        "Char9Pupil": _mat(Color(0.015, 0.012, 0.012), 0.70),  # v5.5 matte, no 2nd dot
        # v4.7 painted strand shell (CharNHair) + v4.4 strand cards (
        # scissor below) + cylindrical painted face per sheet4 char
        "Char6Cards": _mat(Color(0.78, 0.76, 0.74), 0.74, _tex("res://assets/textures/vit_hair_cards6.png"), 1.0, 0.0, null, 0.7, true),
        "Char7Cards": _mat(Color(0.98, 0.94, 0.90), 0.76, _tex("res://assets/textures/vit_hair_cards7.png"), 1.0, 0.0, null, 0.7, true),  # HQ cards tex stretch p50.116->.171
        "Char8Cards": _mat(Color(0.78, 0.76, 0.74), 0.74, _tex("res://assets/textures/vit_hair_cards8.png"), 1.0, 0.0, null, 0.7, true),
        "Char9Cards": _mat(Color(0.80, 0.78, 0.76), 0.74, _tex("res://assets/textures/vit_hair_cards9.png"), 1.0, 0.0, null, 0.7, true),  # BI: BE tint crushed cards to black slabs
        "Char7BeardCards": _mat(Color(0.88, 0.85, 0.83), 0.90, _tex("res://assets/textures/vit_beard_cards7.png"), 1.0, 0.0, null, 0.7, true),
        "Char6Face": _mat(Color(0.80, 0.77, 0.74), 0.56, _tex("res://assets/textures/vit_face6.png"), 1.0, 0.0, skin_n, 0.28),
        "Char7Face": _mat(Color(0.80, 0.77, 0.74), 0.56, _tex("res://assets/textures/vit_face7.png"), 1.0, 0.0, skin_n, 0.28),
        "Char8Face": _mat(Color(0.81, 0.78, 0.75), 0.54, _tex("res://assets/textures/vit_face8.png"), 1.0, 0.0, skin_n, 0.24),
        "Char9Face": _mat(Color(0.80, 0.77, 0.74), 0.56, _tex("res://assets/textures/vit_face9.png"), 1.0, 0.0, skin_n, 0.28),
        "Char1Socket": _mat(Color(0.58, 0.43, 0.33), 0.74),
        "Char2Socket": _mat(Color(0.53, 0.39, 0.30), 0.74),
        "Char3Socket": _mat(Color(0.62, 0.47, 0.37), 0.72),
        "Char4Socket": _mat(Color(0.60, 0.45, 0.35), 0.74),
        # lower lids face down into shadow (char3 cap) -> lighter tone
        "Char1LoLid": _mat(Color(0.64, 0.47, 0.37), 0.70),
        "Char2LoLid": _mat(Color(0.59, 0.43, 0.34), 0.70),
        "Char3LoLid": _mat(Color(0.68, 0.51, 0.41), 0.68),
        "Char4LoLid": _mat(Color(0.66, 0.49, 0.39), 0.70),
    }
    for hn in ["Char_HairDark", "Char_HairBlack", "Char_HairBrown",
            "Char_HairBrownLight", "Char_Beard", "Char1Lid", "Char2Lid",
            "Char3Lid", "Char4Lid", "CharLash", "Char1LoLid",
            "Char2LoLid", "Char3LoLid", "Char4LoLid", "Char5Hair", "Char6Hair",
            "Char7Hair", "Char8Hair", "Char9Hair", "Char6Stubble",
            "Char9Stubble", "Char8Cap",
            "Char1Socket",
            "Char2Socket", "Char3Socket", "Char4Socket"]:
        (mats[hn] as StandardMaterial3D).cull_mode = \
            BaseMaterial3D.CULL_DISABLED
    for cn in ["Char5Cornea", "Char6Cornea", "Char7Cornea",
            "Char8Cornea", "Char9Cornea"]:
        (mats[cn] as StandardMaterial3D).transparency = \
            BaseMaterial3D.TRANSPARENCY_ALPHA
    # v5.2 wet eye: clearcoat on the domed cornea throws a moving
    # highlight; v5.3 calmer (clearcoat/specular down, iris roughness
    # up) -- full specular washed the pupil out at sun angles and the
    # iris read solid orange-brown (char9). Pupil disc stays matte.
    for en in ["Char6Cornea", "Char7Cornea", "Char8Cornea", "Char9Cornea"]:
        var em := mats[en] as StandardMaterial3D
        em.clearcoat_enabled = true
        em.clearcoat = 0.0  # v5.4j diag tints proved cap is pure specular (albedo-invariant)
        em.clearcoat_roughness = 0.4
        em.metallic_specular = 0.0
        em.roughness = 0.65  # v5.5 single soft catchlight, no pupil split
        em.cull_mode = BaseMaterial3D.CULL_DISABLED
    for en in ["Char6EyeWhite", "Char6Iris", "Char7EyeWhite", "Char7Iris",
            "Char8EyeWhite", "Char8Iris", "Char9EyeWhite", "Char9Iris",
            "Char6Pupil", "Char7Pupil", "Char8Pupil", "Char9Pupil"]:
        var em2 := mats[en] as StandardMaterial3D
        em2.cull_mode = BaseMaterial3D.CULL_DISABLED
        em2.metallic_specular = 0.0  # v5.4j specular cap kill
        em2.texture_filter = \
            BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    # v5.3 hair shell/cards/face anisotropy (with mipmaps now generated
    # in the .import files): kills the striped/blocky shell alias at
    # close zoom and grazing angles. Bucket mats are duplicates of
    # these, and each texture owns its bucket, so the filter survives
    # the body merge.
    for hn2 in ["Char6Hair", "Char7Hair", "Char8Hair", "Char9Hair",
            "Char6Cards", "Char7Cards", "Char8Cards", "Char9Cards",
            "Char7BeardCards", "Char6Face", "Char7Face", "Char8Face",
            "Char9Face"]:
        (mats[hn2] as StandardMaterial3D).texture_filter = \
            BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    for ln in ["Char6Lid", "Char6Lash", "Char7Lid", "Char7Lash",
            "Char8Lid", "Char8Lash", "Char9Lid", "Char9Lash",
            "Char6UpLid", "Char7UpLid", "Char8UpLid", "Char9UpLid"]:
        (mats[ln] as StandardMaterial3D).cull_mode = \
            BaseMaterial3D.CULL_DISABLED
        (mats[ln] as StandardMaterial3D).metallic_specular = 0.18  # v5.4 lid sun sheen fed the orange crescent
    # v5.4f orange cap = sun specular ellipse on the socket shelf
    # (albedo changes never moved its colour); face/skin specular down
    for fn in ["Char6Face", "Char7Face", "Char8Face", "Char9Face",
            "Char6Skin", "Char7Skin", "Char8Skin", "Char9Skin"]:
        (mats[fn] as StandardMaterial3D).metallic_specular = 0.16
    # CD cloth specular calm: sun wash rang ura deta tha (tee/hoodie)
    # CX: Char8Shirt2 per-vertex shading hataya -- bara triangle
    # rectangular saaya patch bana raha tha, ab per-pixel default
    var tee8 := mats["Char8Shirt2"] as StandardMaterial3D
    tee8.emission_enabled = true  # CX2 saaya patch lift
    tee8.emission = Color(0.170, 0.168, 0.160)  # DE2 streak shading lift
    tee8.roughness = 0.96  # DC tee slab sheen kam
    tee8.cull_mode = BaseMaterial3D.CULL_DISABLED  # DC5 tee holes streaks
    tee8.normal_scale = 0.35  # DO drape folds normal
    tee8.emission_energy_multiplier = 0.015  # DO geometry/texture asal, emission aur kam
    # DH hair helmet cap: shell specular/roughness calm (cap sheen),
    # Char1 shell alpha-scissor (mh_hair1 alpha strands kinara tootta)
    for hn3 in ["Char1MhHair", "Char5Hair", "Char7Hair", "Char8Hair", "Char8Cap"]:
        var hsm := mats[hn3] as StandardMaterial3D
        hsm.metallic_specular = 0.05
        hsm.roughness = 0.99
    var ew7 := mats["Char7EyeWhite"] as StandardMaterial3D
    ew7.emission_enabled = true  # DJ socket saaya lift
    ew7.emission = Color(0.10, 0.095, 0.09)
    ew7.emission_energy_multiplier = 0.02  # EA googly pop kam, geometry asal
    var mh1 := mats["Char1MhHair"] as StandardMaterial3D
    mh1.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    mh1.alpha_scissor_threshold = 0.24  # DZ scalp cover
    for cn2 in ["Char6Shirt", "Char6Pants", "Char7Shirt", "Char7Pants",
            "Char8Shirt", "Char8Shirt2", "Char8Pants", "Char8Cap",
            "Char9Shirt", "Char9Shirt2", "Char9Pants"]:
        (mats[cn2] as StandardMaterial3D).metallic_specular = 0.20
    # CE cloth/skin specular calm (sun wash rang ura deta tha)
    for cn3 in ["Char1Shirt", "Char_TeeWhite", "Char_TeeBlack",
            "Char_Denim", "Char_DenimDark", "Char_Hoodie",
            "Char_CargoOlive", "Char_Quilt", "Char_Navy", "Char_Check",
            "Char_Khaki", "Char3Cap", "Char1Skin", "Char2Skin",
            "Char3Skin", "Char4Skin", "Char1MhSkin", "Char2MhSkin",
            "Char3MhSkin", "Char4MhSkin"]:
        (mats[cn3] as StandardMaterial3D).metallic_specular = 0.18
        (mats[cn3] as StandardMaterial3D).texture_filter = \
            BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    for en3 in ["Char1MhEye", "Char2MhEye", "Char3MhEye", "Char4MhEye"]:
        (mats[en3] as StandardMaterial3D).metallic_specular = 0.0
    for hn in ["Char1MhHair", "Char2MhHair", "Char3MhHair", "Char4MhHair",
            "Char1MhCards", "Char2MhCards", "Char3MhCards", "Char4MhCards",
            "Char6Cards", "Char7Cards", "Char8Cards", "Char9Cards",
            "Char7BeardCards"]:
        var hm := mats[hn] as StandardMaterial3D
        hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
        # child AQ: char9 threshold 0.10 -> 0.34 so strand-tip
        # alpha cuts fine strands, not a solid block edge
        # child AU: char9 finer strand cut 0.34 -> 0.40
        # child BA: 0.40 -> 0.46, 6px clumps cut as strands
        # BM: 0.58 cut strand tips, left chunk cores -> 0.50
        hm.alpha_scissor_threshold = 0.50 if hn == "Char9Cards" else (0.34 if hn == "Char7Cards" else (0.48 if hn == "Char8Cards" else (0.30 if hn == "Char1MhCards" else (0.18 if hn.begins_with("Char6") else (0.52 if "MhCards" in hn else (0.38 if hn == "Char1MhHair" else 0.30))))))  # EY2 skin patch cover fuller, slab peeche gaya tha  # EX3 slab aur toote, scalp dark neeche  # EX scalp dark neeche hai, slab strand mein toote  # EU bald patch cover fuller  # DL hair clump strand cut +0.015
        hm.cull_mode = BaseMaterial3D.CULL_DISABLED
    # child F Char5 reference: hi-res textures stay crisp at lobby
    # distance/grazing angles (aniso+mips), cards/tattoo alpha-scissor,
    # open shells double-sided, eye/face specular calmed like chars 6-9
    for c5 in ["Char5Skin", "Char5Face", "Char5Shirt", "Char5Pants",
            "Char5Hair", "Char5Cards", "Char5EyeWhite", "Char5Iris",
            "Char5Corset", "Char5Sleeve", "Char5Wrap", "Char5Tattoo",
            "Char5Glove", "Char5Boot", "Char5Belt"]:
        (mats[c5] as StandardMaterial3D).texture_filter = \
            BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    for c5 in ["Char5Cards", "Char5Tattoo", "Char5Lid", "Char5Lash",
            "Char5Corset", "Char5Belt", "Char5Sleeve", "Char5Wrap",
            "Char5Shoes", "Char5Leather", "Char5Dark", "Char5Glove", "Char5Boot",
            "Char5EyeWhite", "Char5Iris", "Char5Pupil", "Char5Cornea"]:
        (mats[c5] as StandardMaterial3D).cull_mode = \
            BaseMaterial3D.CULL_DISABLED
    for c5 in ["Char5Cards", "Char5Tattoo"]:
        var c5m := mats[c5] as StandardMaterial3D
        c5m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
        # child W: tattoo edge was jagged at 0.30; cards fuller at 0.24
        c5m.alpha_scissor_threshold = 0.24 if c5 == "Char5Cards" else 0.32  # FY centre-top coverage fuller # EU fringe spikes aur chhotay
    for c5 in ["Char5Shirt", "Char5Corset", "Char5Belt"]:
        (mats[c5] as StandardMaterial3D).cull_mode = \
            BaseMaterial3D.CULL_BACK
    (mats["Char5Dark"] as StandardMaterial3D).metallic_specular = 0.18
    (mats["Char5Leather"] as StandardMaterial3D).metallic_specular = 0.22
    (mats["Char5Cornea"] as StandardMaterial3D).metallic_specular = 0.0
    (mats["Char5EyeWhite"] as StandardMaterial3D).metallic_specular = 0.0
    (mats["Char5Iris"] as StandardMaterial3D).metallic_specular = 0.0
    (mats["Char5Face"] as StandardMaterial3D).metallic_specular = 0.16
    (mats["Char5Skin"] as StandardMaterial3D).metallic_specular = 0.06  # DE sliver sheen
    (mats["Char5Lid"] as StandardMaterial3D).metallic_specular = 0.18
    # BQ crown emission lift tried (0.16->0.55): crown pixel
    # metric unchanged (49.9 both), removed -- no glow risk.
    # v2.5 clothing slots: equipped shirt/pants/boots colour replaces
    # the painted sheet material (albedo texture dropped so the colour
    # reads clean on every character; cloth normal keeps fabric feel).
    # Limit: slot recolours the whole garment piece — no new garment
    # geometry (hoodie stays hoodie-shaped, shorts stay shorts).
    var shirt_col: Color = lk.get("shirt_color", Color(0, 0, 0, 0))
    if shirt_col.a > 0.0:
        # v4.7 torn-shirt root cause: recolouring BOTH the outer garment
        # and the inner tee panel one flat colour erased the layering;
        # the black zip/detail strips then read as tears in a flat red
        # slab (lobby crimson shirt). Inner tee (Char_TeeWhite/Black,
        # Char8/9Shirt2) keeps its sheet colour as the under-layer, and
        # the outer garment keeps a light cloth weave texture tinted by
        # the shirt colour instead of flat plastic.
        for mn in ["Char1Shirt", "Char_Hoodie", "Char_Quilt", "Char_Check",
                "Char5Shirt", "Char6Shirt", "Char7Shirt", "Char8Shirt",
                "Char8ShirtFlap", "Char9Shirt", "Char9ShirtFlap"]:
            mats[mn] = _mat(shirt_col, 0.94,
                _tex("res://assets/textures/char_tee_white.jpg"),
                2.6, 0.0, cloth_n, 0.7)
    var pants_col: Color = lk.get("pants_color", Color(0, 0, 0, 0))
    if pants_col.a > 0.0:
        for mn in ["Char_Denim", "Char_DenimDark", "Char_CargoOlive",
                "Char_Navy", "Char_Khaki", "Char5Pants", "Char6Pants",
                "Char7Pants", "Char8Pants", "Char9Pants"]:
            mats[mn] = _mat(pants_col, 0.94, null, 2.4, 0.0, cloth_n, 0.8)
    var cap_col: Color = lk.get("cap_color", Color(0, 0, 0, 0))
    if cap_col.a > 0.0:
        mats["Char8Cap"] = _mat(cap_col, 0.94, null, 2.4, 0.0, cloth_n, 0.6)
        mats["Char3Cap"] = _mat(cap_col, 0.94, null, 2.4, 0.0, cloth_n, 0.6)
    var boots_col: Color = lk.get("boots_color", Color(0, 0, 0, 0))
    if boots_col.a > 0.0:
        for mn in ["Char_Leather", "Char_SneakerDark", "Char_SneakerWhite",
                "Char5Shoes", "Char5Boot", "Char6Shoes", "Char7Shoes",
                "Char8Shoes", "Char9Shoes"]:
            mats[mn] = _mat(boots_col, 0.78, null, 2.2, 0.0, cloth_n, 0.35)
    # v4.7 torn-shirt fix: garment shells are open (open jacket front,
    # sleeve/hem rims); with backface culling the interior showed as
    # black jagged slits/shards in the lobby (crimson shirt). Cloth is
    # double-sided so rims/interior render as cloth, not void. Bucket
    # key already includes cull_mode, merge stays correct.
    for gn in ["Character_Main", "Pants", "Soldier_Clothes",
            "Soldier_Fabric", "Soldier_Jacket", "Char_TeeWhite",
            "Char_TeeBlack", "Char_Denim", "Char_DenimDark", "Char_Hoodie",
            "Char_CargoOlive", "Char_Quilt", "Char_Navy", "Char_Check",
            "Char_Khaki", "Char1Shirt", "Char3Cap", "Char4Gloves",
            "Char5Shirt", "Char5Pants", "Char6Shirt",
            "Char6Pants", "Char7Shirt", "Char7Pants", "Char8Shirt",
            "Char8Shirt2", "Char8Pants", "Char9Shirt", "Char9Shirt2",
            "Char9Pants"]:
        if mats.has(gn):
            (mats[gn] as StandardMaterial3D).cull_mode = \
                BaseMaterial3D.CULL_DISABLED
    # equipped helmet tint on the dome (gold/steel read; default olive)
    var helm_col: Color = lk.get("helmet_color", Color(0, 0, 0, 0))
    if helm_col.a > 0.0 and String(lk.get("helmet_style", "dome")) in ["dome", "visor"]:
        mats["Soldier_Iron"] = _mat(helm_col.darkened(0.10), 0.42, null, 2.0, 0.60)  # v1.5 tinted helmet keeps sheen
    var applied: Array = []
    var baked := ["AK", "GrenadeLauncher", "Knife_1", "Knife_2", "Pistol",
        "Revolver", "Revolver_Small", "RocketLauncher", "ShortCannon",
        "Shotgun", "Shovel", "SMG", "Sniper", "Sniper_2"]
    var stack: Array = [inst]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is BoneAttachment3D and String(n.name) in baked:
            (n as Node3D).visible = false
            continue
        if n is MeshInstance3D:
            var mi := n as MeshInstance3D
            if String(mi.name).begins_with("PerfMerged"):
                continue
            mi.visible = _variant_visible(String(mi.name), lk)
            _gate_deform(mi, int(lk.get("character", 1)))
            if mi.mesh and mi.skin and _surface_count(mi.mesh) > 5:
                mi.mesh = _heavier(mi.mesh)
            if mi.mesh:
                for s in range(_surface_count(mi.mesh)):
                    var src := mi.mesh.surface_get_material(s)
                    if src is StandardMaterial3D and mats.has(src.resource_name):
                        var dup: StandardMaterial3D = mats[src.resource_name].duplicate()
                        dup.resource_name = src.resource_name
                        dup.emission_enabled = true
                        dup.emission = Color(1.0, 0.25, 0.15)
                        dup.emission_energy_multiplier = 0.0
                        mi.set_surface_override_material(s, dup)
                        applied.append(dup)
        if n is Skeleton3D:
            _fix_proportions(n as Skeleton3D)
        for c in n.get_children():
            stack.append(c)
    # v0.9.0 PERFORMANCE: collapse the ~34 visible skinned body surfaces
    # and ~62 gear parts into a handful of material-bucket surfaces.
    # Same triangles/materials (albedo tint + UV scale baked into vertex
    # colours/UVs); measured ~95 visible surfaces/player before.
    # v1.2.0: merged body/gear meshes cached per look signature and
    # prewarmed during loading; spawn reuses them (bucket materials
    # duplicated per player for hit-flash, meshes shared).
    var sig := look_signature(variant, accent, lk, backpack_color)
    var char_id := int(lk.get("character", 1))
    var merged_body := _merge_body(inst, applied, "PerfMergedBody", false, sig,
        char_id >= 1 and char_id <= 4)
    if merged_body and char_id >= 1 and char_id <= 4:
        _add_forearm_tubes(merged_body, char_id, mats, applied)
    elif merged_body and char_id >= 5 and char_id <= 9:
        _add_nail_meshes(merged_body, mats, applied)  # CA nakhun 5-9
    _add_body_lods(inst, lk, mats, applied, variant, accent)
    var gear := _attach_gear(inst, camo, accent, backpack_color, lk)
    _merge_gear(gear, sig)
    # idle-life + cloth-sway rig (replaced cleanly on re-apply)
    var old := inst.get_node_or_null("LifeRig")
    if old:
        inst.remove_child(old)
        old.free()
    if gear.has("skel"):
        var rig := LifeRig.new()
        rig.name = "LifeRig"
        rig.character = int(lk.get("character", 1))  # v3.3 sheet stance
        rig.setup(gear["skel"], gear, lobby)
        inst.add_child(rig)
        inst.set_meta("life_rig", rig)
    return applied

static func _fix_proportions(skel: Skeleton3D) -> void:
    # Stylised model has an oversized head/hands; scale bones toward
    # realistic proportions. Animation clips key position/rotation, so
    # pose scale persists while playing.
    for bone_name in skel.get_bone_count():
        var nm := skel.get_bone_name(bone_name)
        if nm == "Head":  # toon model only; realistic head is mixamorig:Head
            skel.set_bone_pose_scale(bone_name, Vector3.ONE * 0.72)
        elif nm.begins_with("Index") or nm.begins_with("Middle") \
                or nm.begins_with("Pinky") or nm.begins_with("Thumb"):
            skel.set_bone_pose_scale(bone_name, Vector3.ONE * 0.85)

# ---------------- character gate deform (child P + W) ----------------
# Child W (after v5.8, sheet 93-94.5, gate NOT met, char5 weakest):
# side hairline bald patch, char9 icicle fringe, char5 chest patch
# + necklace/pauldron, hands/fingers/joints, toe-box, char9 legs.
# Bind-pose vertex sculpt for chars 5-9, applied before the body
# merge (LOD0 + LOD1/2 share it via the two call sites). Position-
# only functions, so decimated LOD copies deform identically and
# skinning weights/clips are untouched. Clothing stays separate
# rewearable shells: shirt/pants/boots slot recolours ride the same
# geometry. Deformed meshes cached per part+vertex-count.
static var _gate_mesh_cache := {}

static func _gate_ss(a: float, b: float, x: float) -> float:
    var t := clampf((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)

static func _gate_profile(y: float, pts: Array) -> float:
    if y <= float(pts[0][0]):
        return float(pts[0][1])
    for i in range(pts.size() - 1):
        var y0 := float(pts[i][0]); var y1 := float(pts[i + 1][0])
        if y <= y1:
            var t := _gate_ss(y0, y1, y)
            return lerpf(float(pts[i][1]), float(pts[i + 1][1]), t)
    return float(pts[pts.size() - 1][1])

# Child AA: bind-pose arm centreline. Shoulder/elbow/wrist from the
# ref5 builder (cm -> m); the W/P rounds scaled arm cross-sections
# around a centreline with slope -0.42 while the real arm falls at
# -1.20 (upper) / -0.92 (forearm), which sheared every arm, sleeve,
# glove and hand into a flat slab/board. All arm-family deforms now
# scale around this centreline (per-char build width folded in).
static func _gate_arm_c(ax: float, ch: int) -> Vector2:
    var w: float = {5: 1.0, 6: 1.03, 7: 1.19, 8: 1.02, 9: 0.96}[ch]
    var x := ax / w
    var cy := _gate_profile(x, [[0.10, 1.615], [0.183, 1.571],
        [0.355, 1.365], [0.549, 1.187], [0.675, 1.100]])
    var cz := _gate_profile(x, [[0.10, -0.080], [0.183, -0.087],
        [0.355, -0.082], [0.549, -0.037], [0.675, -0.008]])
    return Vector2(cy, cz)

static func _gate_vertex(name: String, ch: int, v: Vector3,
        mat_name: String) -> Vector3:
    var ax := absf(v.x)
    # ---- hair shell / cards / scalp / temple (sheet4 fringe+crown)
    # child W: child P raised the side edge + tapered it inward,
    # which opened a bald temple strip in side view, and the high-
    # frequency fringe teeth read as icicles (char9). Now the side
    # edge drops into a sideburn, the scalp underlay expands so any
    # card gap reads hair, and fringe tips vary gently by clump.
    if ch >= 6 and ("Hair" in name or "Cards" in name
            or "Scalp" in name or "Temple" in name) \
            and not ("Beard" in name):
        var fringe: float = {6: 0.024, 7: 0.027, 8: 0.012, 9: 0.014}[ch]
        var side_dn: float = {6: 0.013, 7: 0.011, 8: 0.015, 9: 0.015}[ch]
        var amp: float = {6: 0.0024, 7: 0.0018, 8: 0.0014, 9: 0.0030}[ch]  # HT char7 speck: crown gap min1mm, amp.0028 dip>gap
        if "Cards" in name:
            # card tips hang below the shell edge (overlap, no gap)
            fringe *= 0.55; side_dn *= 1.15; amp *= 0.7
        if "Scalp" in name:
            fringe *= 0.80; side_dn *= 1.35; amp *= 0.3
        var front := _gate_ss(0.0, 0.05, v.z)
        var low := _gate_ss(1.94, 1.72, v.y)
        # fringe: raise the front edge above the brows, gentle clump
        # variation only (no icicle teeth)
        # child AA: blunt clump edge -- wide low-frequency variation
        # only, and the lowest fringe band is levelled toward a
        # diagonal sweep line so card tips stop reading as teeth
        var teeth := 0.98 + 0.02 * sin(v.x * 22.0 + float(ch) * 2.3)
        # child AI iter2: shell/scalp edge must NOT raise -- it is
        # the solid fill behind the card gaps (teeth)
        if "Cards" in name:
            v.y += fringe * front * _gate_ss(1.96, 1.84, v.y) * teeth
        if front > 0.4 and v.y < 1.945:
            # child AE: AA levelling (0.50/0.28) left char9 fringe
            # teeth. Cards now level hard to a wavy sweep line at
            # brow height (sheet: wavy fringe, not icicles); shell
            # follows softer so the edge keeps clump undulation.
            var sweep_y := 1.868 + 0.010 * _gate_ss(-0.09, 0.09, v.x) \
                * (1.0 if ch in [6, 9] else 0.3)
            if ch == 7:
                # HI: sweep 1.868 = brow top 1.865, centre shell/cards
                # levelled into a black forehead tab; fringe above brow
                # HL: seedhi sweep line = kala cap kinara (logs/
                # hl-measure: fringe ymin centre1.873-76 flat) --
                # diagonal 9mm + clump wave, kinara cap nahi lagega
                # HN: fringe ymin centre1.877 flat + brow proud
                # 7mm = kala cap + shadow eyes (logs/hn-measure)
                # -- sweep 1.884 brow se 16mm oopar, diagonal13
                # HS: centre fringe ymin flat 1.883-86 seedha band
                # (55freq wave period114mm + levelling.92) -- diagonal
                # 17mm + clump wave 95freq/4.5mm + doosra harmonic
                # HT: band ab bhi seedha -- diagonal20 + wave6mm,
                # base1.884 (brow top1.869, min sweep ~1.876 clear)
                sweep_y = 1.884 + 0.020 * _gate_ss(-0.09, 0.09, v.x) \
                    + 0.0060 * sin(v.x * 95.0 + 0.9) \
                    + 0.0025 * sin(v.x * 41.0 + 2.1)
            if ch == 9:
                # child AM: AI sweep sat low on the -x side with
                # 6mm sine teeth; raise + flatten the wave
                sweep_y = 1.870 + 0.0025 * sin(v.x * 48.0 + 1.2) \
                    + 0.004 * _gate_ss(-0.09, 0.09, v.x)
            # HT2 char7 speck: levelling band sweep+55mm crown-front
            # shell ko ~9mm neeche kheench kar head mein dhasata tha
            var lvl := _gate_ss(1.915 if ch == 7 else 1.95, 1.87, v.y) * front  # HT3 speck band aur chhota
            # child AI char9 teeth root cause: gaps between card
            # quads showed forehead skin because the scalp edge
            # sat ABOVE the card tips. Scalp now levels BELOW
            # the sweep line so every card gap reads dark hair;
            # shell follows close behind the cards.
            if "Scalp" in name:
                # HJ: -14mm scalp band char7 centre forehead par kala
                # rectangle strip tha (cards1.880/shell1.877/scalp1.866);
                # char7 scalp shell ke barabar, char9 purana -14mm
                sweep_y -= 0.003 if ch == 7 else 0.014
            elif "Cards" not in name:
                sweep_y -= 0.003
            if "Cards" in name:
                if ch == 9 and v.y < sweep_y - 0.014:
                    # child AM iter3: clamp at sweep+3mm exposed
                    # the shell's authored front opening as a big
                    # skin gap (iter2 shot). Card strips now level
                    # 14mm BELOW the sweep, covering the opening
                    # with a level fringe edge just above the brows
                    # instead of uneven teeth.
                    # child AQ: 2mm low-freq clump variation on
                    # the level edge (flat clamp read as cut teeth)
                    v.y = sweep_y - 0.014 \
                        + 0.002 * sin(v.x * 52.0 + 0.7)
                elif v.y < sweep_y:
                    # HS char7 levelling naram: authored clump
                    # variation zinda rahe, seedha band toote
                    v.y = lerpf(v.y, sweep_y,
                        (0.62 if ch == 7 else 0.92) * lvl)  # HT levelling aur naram
                elif v.y < sweep_y + 0.018:
                    v.y = lerpf(v.y, sweep_y + 0.018, 0.35 * lvl)
            else:
                # solid shell/scalp edge pulled DOWN to just
                # behind the card tips, pushed proud of the
                # forehead skin so card gaps read hair
                if ch == 9:
                    # AM iter2: full pull to below the card tips.
                    # Diag AABBs: cards front z0.082, shell z0.084,
                    # scalp z0.068 -- the solid fill was BURIED in
                    # the forehead skin, so inter-card gaps read
                    # skin no matter the levelling. Push the shell/
                    # scalp fringe band well proud of the forehead
                    # so gaps read hair and the edge reads solid.
                    if v.y < sweep_y + 0.055:
                        v.y = lerpf(v.y, sweep_y, maxf(0.88 * lvl,
                            front * 0.97))
                    # AM iter5: proud shell (iter2-4, +20mm) sat IN
                    # FRONT of the cards and exposed its own authored
                    # centre opening as a skin gap; cards must stay
                    # the front layer covering the opening. Back to
                    # AI's 5mm, fill only between card strips.
                    v.z += 0.005 * front * _gate_ss(1.92, 1.86, v.y)
                elif v.y > sweep_y and v.y < sweep_y + (0.012 if ch == 7 else 0.055):  # HT3 crown speck band
                    v.y = lerpf(v.y, sweep_y,
                        (0.60 if ch == 7 else 0.88) * lvl)  # HT band toote
                    v.z += 0.005 * front * _gate_ss(1.92, 1.86, v.y)
                elif v.y <= sweep_y:
                    v.y = lerpf(v.y, sweep_y,
                        (0.64 if ch == 7 else 0.90) * lvl)  # HT
                    v.z += 0.005 * front * _gate_ss(1.92, 1.86, v.y)
        # sides: edge drops to a tapered sideburn over the temple,
        # strongest at the front-side hairline corner
        var side := _gate_ss(0.050, 0.095, ax) * low
        var temple := side * _gate_ss(-0.06, 0.045, v.z)
        # child AM char9 teeth root cause #2: this sideburn drop
        # ran AFTER fringe levelling and pulled the front fringe
        # corners back down ~20mm, re-cutting the teeth the
        # levelling had just removed. Front fringe band exempt.
        var fringe_exempt := 1.0
        if ch == 9:
            fringe_exempt = 1.0 - front * _gate_ss(1.93, 1.86, v.y)
        v.y -= side_dn * (side * 0.75 + temple * 0.55) * fringe_exempt
        # keep the side panel just outside the head (no bald strip);
        # scalp underlay expands a touch more than shell/cards
        var out_k := 0.055 if "Scalp" in name else 0.028
        v.x *= 1.0 + out_k * low * _gate_ss(0.04, 0.09, ax)
        # child AA: side panel bottom curves in toward the jaw
        # (straight vertical slab edge before, esp. char9)
        v.x *= 1.0 - 0.10 * _gate_ss(1.84, 1.72, v.y) \
            * _gate_ss(0.055, 0.10, ax)
        v.z = -0.03 + (v.z + 0.03) * (1.0 - 0.04 * low)
        # back panel: bottom edge tucks up/in (no straight slab)
        var back := _gate_ss(-0.07, -0.13, v.z) * low
        v.y += 0.030 * back * _gate_ss(1.86, 1.74, v.y)
        v.z += 0.010 * back
        # crown clumps: radial displacement, stronger on top
        var rel := v - Vector3(0, 1.83, -0.03)
        var ang := atan2(v.z + 0.03, v.x)
        var freq := 15.0 if ch == 7 else 11.0
        var clump := sin(ang * freq + v.y * 24.0 + float(ch) * 1.7) * 0.55 \
            + sin(v.x * 92.0 - v.z * 68.0 + float(ch)) * 0.45
        var top := _gate_ss(1.84, 1.95, v.y)
        if rel.length() > 0.01:
            # child AE: no clump displacement on the low front
            # fringe band -- it re-cut the levelled edge into teeth
            var fringe_calm := 1.0 - (0.97 if ch == 9 else 0.85) \
                * front * _gate_ss(1.90, 1.84, v.y)  # AM char9
            v += rel.normalized() * clump * amp * (0.35 + 0.65 * top) * fringe_calm
        if v.y > 1.962:  # crown: less smooth dome
            v.y = 1.962 + (v.y - 1.962) * 0.80
        v.z -= top * 0.007  # sweep back off the forehead
        if ch == 9:  # wavy fringe sweep (AM: 4mm shift opened
            # card/shell gaps at the fringe, now 1.5mm)
            v.x += sin(v.y * 30.0) * 0.0015 * front
            if "Cards" in name:
                # child AU card-geometry silhouette: authored strips
                # sat proud of the shell as chunky slabs at the side/
                # back edges. Pull low side/back card verts 7mm in
                # toward the head centre so they blend into the shell
                # (front fringe layer untouched -- it covers the shell
                # centre opening), and break every straight strip edge
                # with a fine 1.3mm strand groove displacement.
                var edge := low * (1.0 - front * 0.85)
                # child BE crown strips: BA pull-in only hit low
                # side/back (edge=low), crown cards stayed slabs.
                # Crown/non-front cards now also seat 7mm into shell.
                var crown := _gate_ss(1.88, 1.96, v.y) * (1.0 - front * 0.7)
                var rel9 := v - Vector3(0, 1.83, -0.03)
                if rel9.length() > 0.01:
                    # child BI crown chunky: seat crown cards 7mm
                    # into the shell (BE 4mm left slabs proud),
                    # groove deeper/finer, plus a tangential
                    # strand jitter so straight strip edges break
                    # sideways, not only radially.
                    # BM crown blotch/chunky: BI groove 210freq on
                    # sparse card verts aliased into chunky spikes
                    # and the dark shell showed through as a black
                    # blotch. Seat deeper, groove/jitter shallower
                    # + lower freq (strand read, no spike alias).
                    v -= rel9.normalized() * (0.009 * edge + 0.007 * crown)  # BQ: BM 12mm seat exposed dark shell patch; cards cover shell again
                    v += rel9.normalized() * 0.0011 \
                        * sin(ang * 140.0 + v.y * 60.0)  # BQ groove shallower
                    var tang := Vector3(-sin(ang), 0.0, cos(ang))
                    v += tang * 0.0010 * sin(ang * 120.0 + v.y * 42.0) \
                        * (0.4 + 0.6 * crown)
                # side/back tips taper + scalloped bottom (no slab edge)
                v.x *= 1.0 - 0.13 * edge * _gate_ss(1.84, 1.72, v.y) \
                    * _gate_ss(0.055, 0.10, ax)  # child BE
                v.y += 0.005 * sin(ang * 90.0 + 1.1) * edge \
                    * _gate_ss(1.86, 1.74, v.y)  # child BE scallop
        return v
    if ch == 5 and ("Hair" in name or "Scalp" in name \
            or "Cards" in name):
        return v  # BY diagonal pointed bob baked, purana groove/fringe deform hataya
    if false and ch == 5 and ("Hair" in name):
        # side-part copper bob (reference): part on -x, fringe sweeps
        # to +x and stays longer there; pointed jaw-length tips curve
        # forward, part side tucks back behind the ear. Child W:
        # cards now deform with the shell (they hung as a separate
        # helmet layer), tips drop/point, side panel stays out.
        var front5 := _gate_ss(0.0, 0.045, v.z)
        var low5 := _gate_ss(1.94, 1.72, v.y)
        var k := 0.85 if "Scalp" in name else 1.0
        if "Cards" in name:
            k = 1.06
        v.y += k * front5 * low5 \
            * (0.052 - 0.042 * _gate_ss(-0.08, 0.09, v.x))
        v.x += k * front5 * _gate_ss(1.80, 1.95, v.y) * 0.018
        # child AA de-slab: fringe edge levelled to the diagonal
        # part line (sphere-ring steps read as a torn hairline),
        # bottom edge scalloped into clump tips, side panel curves
        # in at the jaw like the reference bob
        if front5 > 0.35 and v.y > 1.83 and v.y < 1.97:
            # child AE: AA 0.52 band left a torn step where the
            # band ended. Wider band, harder pull, and the target
            # carries a gentle scallop so it reads as clump tips
            # on the diagonal part line, not a cut.
            var fringe_y := 1.945 - 0.045 * _gate_ss(-0.085, 0.095, v.x) \
                + 0.002 * sin(v.x * 70.0 + 0.8)
            var band := _gate_ss(0.085, 0.010, absf(v.y - fringe_y))
            v.y = lerpf(v.y, fringe_y + 0.008, 0.88 * band * front5)
        var ang_b := atan2(v.z + 0.03, v.x)
        var scallop := 0.5 + 0.5 * sin(ang_b * 26.0 + 1.3)
        v.y -= k * 0.011 * scallop * _gate_ss(1.80, 1.68, v.y) \
            * _gate_ss(0.045, 0.10, ax)
        v.x *= 1.0 - 0.13 * _gate_ss(1.82, 1.69, v.y) \
            * _gate_ss(0.05, 0.105, ax)
        # crown volume: lift the part-side top, flatten the slab side
        v.y += 0.008 * _gate_ss(1.90, 1.97, v.y) \
            * (1.0 - _gate_ss(-0.02, 0.10, v.x))
        var tuck := _gate_ss(-0.05, -0.105, v.x) * low5
        v.z -= 0.022 * tuck
        # pointed tips: front-side bottom corners drop and taper in
        var tip5 := _gate_ss(0.055, 0.10, ax) * _gate_ss(1.84, 1.70, v.y)
        v.y -= 0.020 * tip5 * (0.45 + 0.55 * front5)
        v.x *= 1.0 - 0.16 * tip5
        v.x *= 1.0 - 0.05 * low5 * _gate_ss(0.04, 0.09, ax)
        v.z += low5 * front5 * 0.012  # jaw tips curve forward
        var rel5 := v - Vector3(0, 1.83, -0.03)
        if rel5.length() > 0.01:
            var ang5 := atan2(v.z + 0.03, v.x)
            # child AA: deeper strand grooves + clump undulation
            var groove_calm := 1.0 - 0.7 * front5 * _gate_ss(1.93, 1.86, v.y)
            # child BI: BE groove read as wood grain on the bob;
            # finer + shallower strand displacement
            v += rel5.normalized() * (sin(ang5 * 96.0 + v.y * 14.0) * 0.0020
                + sin(ang5 * 19.0 - v.y * 6.0) * 0.0018) * k * groove_calm  # BQ bob strand relief (flat kam, wood grain nahi)
        if v.y > 1.955:
            v.y = 1.955 + (v.y - 1.955) * 0.80
        return v
    # ---- brows: arched, tapered ends (was a flat slab)
    # child W: keep more thickness (thin straight brows read drawn-on)
    if ch == 5 and "Brow" in name:
        return v  # BY brow baked
    if "Brow" in name:
        # child AA sheet identity: 5 soft arch, 6 straight strong,
        # 7 heavy low, 8 high arch, 9 slim slight arch
        # child AM identity pass 3: brow contrast widened
        var arch: float = {5: 0.0072, 6: 0.0002, 7: 0.0,  # EU brow arc khatam
            8: 0.0015, 9: 0.0042}[ch]  # ET2 char8 brow triangle flat
        var thick: float = {5: 0.96, 6: 1.52, 7: 1.18,
            8: 0.62, 9: 0.90}[ch]  # ET2 char8 brow aur patli
        var drop: float = {5: 0.0014, 6: -0.0032, 7: -0.0045,  # FQ brow wedge: drop kam, patla band eye top ke oopar
            8: -0.0010, 9: -0.0010}[ch]  # HQ brow aur down  # HP brow eye se 22mm oopar floating tha, drop kam
        var u := clampf((ax - 0.040) / 0.030, -1.2, 1.2)
        # child AE: brow set/spacing per sheet (7 close+low,
        # 8 wide+high, 9 slim set, 5 soft, 6 straight)
        var brow_x: float = {5: 0.0355, 6: 0.041, 7: 0.0360,
            8: 0.0415, 9: 0.0385}[ch]  # HQ brow set andar  # child BA pass 6
        v.x = signf(v.x) * (brow_x + (ax - 0.040) * 0.92)
        var bfac := (thick - 0.75 * absf(u)) if ch != 7 else (1.35 - 0.55 * absf(u))  # FQ 1.55 flat wedge tha, taper band; FQ2 centre thora bhari
        v.y = 1.855 + (v.y - 1.855) * bfac \
            + (1.0 - u * u) * arch - 0.0015 + drop
        v.z = 0.082 + (v.z - 0.082) * (1.0 if ch == 7 else 1.15) - u * u * 0.0045  # FQ ch7 z-stretch proud wedge
        return v
    # ---- child AI faces identity: eye set/size + mouth width
    # per sheet (all five shared one eye/mouth placement, so
    # faces read as one family). 6 narrow/deep, 7 small/deep/low
    # under the heavy brow, 8 large/wide/high, 9 slim set.
    if ("Eye" in name or "Iris" in name or "Pupil" in name
            or "Cornea" in name or "Lid" in name or "Lash" in name
            or "Sock" in name or "Wet" in name) and "Eyelet" not in name:
        if ch == 5:
            return v  # BY aankhen chhoti/gehri baked
        # child AM identity pass 3: eye set spread widened
        var eye_s: float = {5: 1.08, 6: 0.80, 7: 1.00,  # DA slit khuli
            8: 1.00, 9: 0.85}[ch]  # ES char8 ring aur kam, eye_s 1.04->1.00
        var eye_dx: float = {5: -0.001, 6: -0.0035, 7: 0.0,  # ES char7 eye centre GLB par
            8: 0.0040, 9: 0.0015}[ch]  # HQ googly set kam  # child BA pass 6
        var eye_dy: float = {5: 0.0012, 6: -0.0020, 7: 0.0005,  # DA3 forehead dash fix
            8: 0.0040, 9: -0.0005}[ch]  # HQ eye height kam  # child BA pass 6
        var eye_dz: float = {5: 0.0012, 6: -0.0060, 7: -0.0005,  # DA
            8: 0.0015, 9: -0.0030}[ch]  # HQ eye proud kam  # child BA pass 6
        if "LoLid" in name:
            v.y = 1.826 + (v.y - 1.826) * 0.52
            v.z -= 0.0022
        elif "LoLash" in name:
            v.y = 1.824 + (v.y - 1.827) * 0.14
            v.x *= 0.72
            v.z -= 0.0045
        elif "UpLid" in name:
            v.y += 0.0035
            v.z -= 0.0012
        elif "Wet" in name:
            v.y = 1.827 + (v.y - 1.827) * 0.58
            v.z -= 0.0016
        elif "UpLash" in name:
            v.y = 1.832 + (v.y - 1.832) * 0.68
        var ecx := 0.0375 * signf(v.x)
        v.x = ecx + eye_dx * signf(v.x) + (v.x - ecx) * eye_s
        v.y = 1.830 + eye_dy + (v.y - 1.830) * eye_s
        if ch == 7:
            # DA slit: uniform scale aankh band rakhta tha --
            # EyeWhite vertical khula, pupil nisbat chhota,
            # lids alag (shards nahi, dz peechay hai)
            var sy7 := 1.02 if "Eye" in name else (1.00 if "Pupil" in name else 1.0)  # DR slit finish
            v.y = 1.830 + eye_dy + (v.y - 1.830 - eye_dy) * sy7
            if "UpLid" in name:
                v.y += -0.002  # FQ uplid brow-top safed dash tha, lift wapas
            elif "Pupil" in name:
                v.y += 0.0  # DC pupil geometry centre par
        v.z += eye_dz
        return v
    if ch == 5 and ("Mouth" in name or "Lip" in name):
        return v  # BY hont bharay baked
    if "Mouth" in name or "Lip" in name:
        var mouth_s: float = {5: 0.90, 6: 1.26, 7: 0.76,
            8: 0.76, 9: 1.32}[ch]  # child BA pass 6
        v.x *= mouth_s
        v.y += {5: 0.0018, 6: -0.0018, 7: -0.003, 8: 0.003,
            9: -0.002}[ch]  # child AU mouth height identity
        v.z += {5: 0.0016, 6: 0.0004, 7: -0.0016, 8: 0.0028,
            9: -0.0016}[ch]
        return v
    # ---- eye ring: thin the lower lid/lash/wet shells
    if "LoLid" in name:
        v.y = 1.826 + (v.y - 1.826) * 0.52
        v.z -= 0.0022
        return v
    if "LoLash" in name:
        # child AA: dotted lower-lash ring tucked behind the lid
        v.y = 1.824 + (v.y - 1.827) * 0.14
        v.x *= 0.72
        v.z -= 0.0045
        return v
    if "UpLid" in name:
        # child AA: lid rim was covering the iris top (sleepy read)
        v.y += 0.0035
        v.z -= 0.0012
        return v
    if "Wet" in name:
        v.y = 1.827 + (v.y - 1.827) * 0.58
        v.z -= 0.0016
        return v
    if "UpLash" in name:
        v.y = 1.832 + (v.y - 1.832) * 0.68
        return v
    # ---- char8 cap / brim / ponytail
    if false and ch == 8 and "Cap" in name:  # CD cap profile Blender baked
        if v.y > 1.94:
            v.y = 1.94 + (v.y - 1.94) * 0.78
        v.x *= 1.03
        return v
    if ch == 8 and "Brim" in name:
        var bu := clampf(ax / 0.078, 0.0, 1.0)
        v.y -= bu * bu * 0.003 + _gate_ss(0.10, 0.17, v.z) * 0.001  # EM underside band: side/tip drop aur kam
        return v
    if false and ch == 8 and "Ponytail" in name:  # CD ponytail moti baked
        var ps := _gate_profile(v.y, [[1.40, 0.72], [1.58, 0.88],
            [1.74, 1.0], [1.88, 0.94]])
        v.x *= ps
        v.z = -0.165 + (v.z + 0.165) * ps
        return v
    # ---- char5 tank: fitted profile, bust, scoop (was a cylinder)
    if ch == 5 and name == "Char5Shirt":
        return v  # CA tank fit/armhole/folds Blender baked, cylinder-shrink deform hataya
    if false and ch == 5 and name == "Char5Shirt":
        var xs := _gate_profile(v.y, [[1.04, 0.98], [1.12, 0.90],
            [1.20, 0.855], [1.30, 0.885], [1.38, 0.945], [1.44, 0.975],
            [1.50, 0.92], [1.58, 0.88]])
        var zs := _gate_profile(v.y, [[1.04, 0.97], [1.20, 0.905],
            [1.34, 0.95], [1.44, 1.0], [1.54, 0.92]])
        v.x *= xs
        v.z = -0.03 + (v.z + 0.03) * zs
        var front := _gate_ss(0.0, 0.05, v.z)
        var bust := exp(-pow((ax - 0.072) / 0.055, 2.0)) \
            * exp(-pow((v.y - 1.435) / 0.070, 2.0))
        v.z += 0.017 * bust * front
        v.z -= 0.006 * exp(-pow((v.y - 1.355) / 0.030, 2.0)) * front
        # child AA scoop: the W dip (-64mm centre) tore the edge
        # into jagged teeth where chest skin crossed the shell.
        # Top band now blends to an analytic scoop curve (centre
        # 1.492 at the pendant, rising to the straps at 1.545),
        # and the shell is pushed 4mm proud of the chest in the
        # band so the intersection line is clean, not torn.
        var scoop_y := 1.498 + 0.050 * _gate_ss(0.0, 0.115, ax)
        var top_band := _gate_ss(1.42, 1.52, v.y) \
            * _gate_ss(-0.02, 0.04, v.z)
        if v.y > scoop_y - 0.07:
            # remap the top rows onto the analytic curve so the
            # 64-seg edge steps stop reading as jagged teeth; the
            # dark binding band in the texture finishes the edge
            var tt := clampf((v.y - (scoop_y - 0.07)) / 0.07, 0.0, 1.0)
            v.y = lerpf(v.y, scoop_y - 0.07 + tt * 0.07, 0.85 * top_band)
        v.z += 0.007 * top_band
        # armhole tuck
        var arm := _gate_ss(0.115, 0.165, ax) * _gate_ss(1.44, 1.56, v.y)
        v.x *= 1.0 - 0.07 * arm
        v.y -= 0.012 * arm
        # soft cloth wrinkle at the waist, hem flare
        var ang := atan2(v.z + 0.03, v.x)
        var wr := sin(ang * 18.0 + v.y * 26.0) * 0.0013 \
            * exp(-pow((v.y - 1.22) / 0.10, 2.0))
        var rel := Vector3(v.x, 0, v.z + 0.03)
        if rel.length() > 0.01:
            v += rel.normalized() * wr
        if v.y < 1.08:
            v.x *= 1.02
            v.y += 0.008 * front * _gate_ss(1.08, 1.04, v.y)
        return v
    if ch == 5 and ("Strap" in name):
        return v  # CA strap kandhay par seat + tank merge baked, seat deform hataya
    if false and ch == 5 and ("Strap" in name):
        # child AE: AA moved the ribbon inboard (cx 0.088), squeezed
        # z x0.70 and lifted the front +55mm -- a vertical fin with
        # a bare skin gap to the pauldron. The authored ribbon
        # already follows the shoulder (front 1.493/z0.092, top
        # 1.618, back 1.528); keep it, widen a touch so its outer
        # edge meets the pauldron inner edge, seat the top 6mm
        # down onto the trapezius, front/back ends merge down
        # into the tank.
        var cx := 0.110 * signf(v.x)
        v.x = cx + (v.x - cx) * 1.00  # child BI strap block tang (BE 1.04)
        # child AI strap gap: strap weights Spine2/Shoulder,
        # pauldron Shoulder/Arm, so idle pose pulled them apart
        # at the bind touch point (x0.144). Outer-top corner now
        # extends 24mm out + 10mm up UNDER the pauldron dome,
        # so pose separation stays covered.
        # child AM strap triangle: AI extension covered the top
        # touch point only; the front leg top (y1.42-1.52, z front)
        # still left a bare skin triangle between strap outer edge
        # and the pauldron front point in idle pose. Wider/taller
        # under-extension, front leg included.
        var under := _gate_ss(0.100, 0.144, ax) * _gate_ss(1.42, 1.54, v.y)
        v.x += signf(v.x) * 0.026 * under  # child BA
        v.y += 0.016 * under
        # child AQ sliver: front under-extension reaches further
        # under the pauldron front point (skin sliver over tattoo)
        v.x += signf(v.x) * 0.008 * under * _gate_ss(0.0, 0.06, v.z)  # child BA
        # AE iter2: in idle pose the ribbon floated as a handle
        # above the trapezius (weight split spine/shoulder);
        # seat it 22mm down into the shoulder line
        v.y -= 0.034 + 0.010 * _gate_ss(1.56, 1.615, v.y)
        # AE iter3: front/back legs ended mid-air over the tank;
        # extend them down into the tank body
        v.y -= 0.045 * _gate_ss(0.05, 0.092, v.z)  # front merges scoop
        v.z += 0.006 * _gate_ss(0.05, 0.092, v.z)
        v.y -= 0.035 * _gate_ss(-0.11, -0.148, v.z)  # back merges tank
        # outer edge drops slightly over the shoulder point
        v.y -= 0.010 * _gate_ss(0.115, 0.145, ax) * _gate_ss(1.55, 1.61, v.y)
        # child AM strap triangle face: the widened front/back
        # legs hung as flat triangular slabs in front of the tank
        # in idle pose (weight split). Taper the lower legs toward
        # the strap centreline and tuck them back into the tank
        # surface so they read as a strap merging into the top.
        var leg := _gate_ss(0.05, 0.092, absf(v.z)) \
            * _gate_ss(1.52, 1.44, v.y)
        # AM iter2 widening left flat triangular fins hanging in
        # front of the tank (AQ chest shot). Child AQ: shorten
        # harder, taper, and tuck the leg end INTO the tank body
        # so the point is buried and the strap merges at the scoop.
        v.x = cx + (v.x - cx) * (1.0 - 0.62 * leg)  # child BI leg taper
        v.y += 0.078 * leg
        v.z -= signf(v.z) * 0.044 * leg
        # child AQ flat-face fix: curve the ribbon around the chest
        # (edges roll back, centre proud) + crown over the shoulder
        var su := clampf((ax - 0.110) / 0.052, -1.2, 1.2)
        v.z -= signf(v.z) * 0.030 * su * su \
            * _gate_ss(0.03, 0.09, absf(v.z))
        v.y += 0.008 * maxf(1.0 - su * su, 0.0) \
            * _gate_ss(1.54, 1.60, v.y)
        return v
    if ch == 5 and name == "Char5Corset":
        return v  # CA corset tank par fit baked, board-gap deform hataya
    if false and ch == 5 and name == "Char5Corset":
        # child AA: reference corset is a wide tan band under the
        # bust (W shrank it to a dark narrow belt). Taller, top
        # edge rises at the sides, waist curve kept.
        v.y = 1.292 + (v.y - 1.251) * 1.02
        v.x *= 0.96 - 0.040 * exp(-pow((v.y - 1.292) / 0.05, 2.0))
        v.z = -0.035 + (v.z + 0.035) * 0.97
        if v.z > 0.055:
            v.z = 0.055 + (v.z - 0.055) * 0.82
        v.y += 0.014 * _gate_ss(0.06, 0.16, ax) \
            * _gate_ss(1.30, 1.35, v.y)
        return v
    if ch == 5 and ("Lace" in name or "Eyelet" in name):
        return v  # CA laces corset surface par baked
    if false and ch == 5 and ("Lace" in name or "Eyelet" in name):
        v.y = 1.292 + (v.y - 1.251) * 1.02
        v.x *= 0.90
        v.z += 0.006
        return v
    if ch == 5 and ("Sleeve" in name or "Wrap" in name):
        return v  # CA sleeve/wrap arm fit baked
    if false and ch == 5 and ("Sleeve" in name or "Wrap" in name):
        # child AA: scale around the real arm centreline; sleeve
        # (right) bells at the cuff like the reference, wrap (left)
        # gets banded ridges + taper to the wrist
        var c := _gate_arm_c(ax, ch)
        var s := _gate_profile(ax, [[0.20, 0.92], [0.36, 0.90],
            [0.46, 0.88], [0.56, 0.92], [0.62, 1.02]])
        if "Wrap" in name:
            s = _gate_profile(ax, [[0.36, 0.94], [0.46, 0.90],
                [0.56, 0.86]])
            s *= 1.0 + 0.045 * sin(ax * 150.0)  # wrap bands
        else:
            s *= 1.0 + 0.018 * sin(ax * 80.0)  # soft cloth folds
        # taper the cut top edge into the arm (no flat ring cap)
        var top_ax := 0.40 if "Wrap" in name else 0.27
        s *= _gate_profile(ax, [[top_ax - 0.09, 0.44],  # child BI slab top taper
            [top_ax, 1.0], [0.70, 1.0]])
        v.y = c.x + (v.y - c.x) * s
        v.z = c.y + (v.z - c.y) * s
        # child BA shoulder slab: top ring drops/rounds into the
        # deltoid instead of a flat grey block edge
        v.y -= 0.030 * _gate_ss(top_ax + 0.09, top_ax, ax)  # child BI
        # child BI strap-block: flat front/back faces of the sleeve
        # top ring roll back around the arm (block -> cuff curve);
        # BE only rolled the front, back stayed a slab in side view
        var roll := _gate_ss(top_ax + 0.10, top_ax, ax)
        v.z -= 0.028 * roll * _gate_ss(0.0, 0.06, v.z - c.y)
        v.z += 0.020 * roll * _gate_ss(0.0, -0.06, v.z - c.y)
        v.x += signf(v.x) * 0.012 * roll
        return v
    if ch == 5 and "Pauldron" in name:
        return v  # BY chhota pauldron baked, dome remap hataya
    if false and ch == 5 and "Pauldron" in name:
        # child AE: AA mapped the flat authored cap (x .132-.256,
        # y 1.553-1.609) onto a diagonal -- still a slug floating
        # off the deltoid with a see-through gap to the torso.
        # Now an elliptical dome over the shoulder point: inner
        # edge overlaps the strap outer edge, crown at the
        # shoulder, outer/front/back edges wrap down the deltoid
        # and tuck in, rim as a lower wider band.
        var rim := "Rim" in name
        var px := 0.180  # child AQ further inboard over the strap
        var pz := -0.086
        var ex := (v.x - px) / 0.068
        var ez2 := (v.z - pz) / 0.066
        var r2 := clampf(ex * ex + ez2 * ez2, 0.0, 1.6)
        # AE iter2: first dome dropped 150mm at the rim corner
        # and read as a pointed cone in pose. Flatter crown,
        # edge-only drop, smaller footprint.
        # child AI pauldron rim: rim authored below the dome
        # (y1.494 vs dome 1.538) hung as a dark wedge under the
        # front edge. Dome sits lower/flatter on the deltoid,
        # footprint wider; rim tucks INSIDE the dome footprint
        # as a lower band only peeking at the edge.
        var dome := 1.590 - 0.044 * pow(r2, 1.25) \
            - 0.012 * _gate_ss(0.20, 0.26, v.x) \
            + 0.009 * _gate_ss(pz, pz + 0.052, v.z) * clampf(r2, 0.0, 1.0)  # child AQ: AI +20mm front lift opened the skin sliver under the front point
        v.y = dome + (v.y - 1.589) * 0.30 - (0.004 if rim else 0.0) \
            - (0.006 * _gate_ss(-0.01, 0.05, v.z) if rim else 0.0)  # child BA rim drop 13->6mm (AU hid tattoo)
        var wrap := 1.0 - 0.08 * _gate_ss(0.35, 1.2, r2)
        v.x = px + (v.x - px) * (0.88 if rim else 1.06) * wrap
        # child AM: footprint forward (+18mm, z x1.10) so the front
        # point reaches over the strap front leg -- the skin
        # triangle lived in the z gap (pauldron front z-0.034 vs
        # strap front z0.092); rim band wider to cover the seam
        v.z = pz + (v.z - pz) * (1.04 if rim else 1.20) * wrap + 0.026  # child AQ front point over strap leg
        return v
    if ch == 5 and "Necklace" in name:
        # child W: cord loop -> V down the chest to the pendant
        # (was a horizontal ring floating at the neck)
        var fr := _gate_ss(-0.045, 0.005, v.z)
        var dip := fr * (1.0 - _gate_ss(0.0, 0.085, ax))
        v.y -= 0.115 * dip
        v.z += 0.072 * dip + 0.018 * fr
        v.x *= 0.88 - 0.10 * dip
        v.y -= 0.020 * fr * _gate_ss(0.03, 0.085, ax)
        return v
    if ch == 5 and "Pendant" in name:
        # child W: flat ring on the tank -> vertical ring facing
        # front at the scoop point (reference)
        var py := 1.498 + (v.z - 0.079) * 0.92
        var pz := 0.094 + (v.y - 1.516) * 0.55
        v.y = py
        v.z = pz
        v.x *= 0.88
        return v
    if ch == 5 and "UpperArm" in name:
        # child AA: this 3-ring tube (r=59mm) was THE slab -- a
        # straight board wider than the arm with flat caps, scaled
        # around the wrong centreline. Now: deltoid ball at the
        # shoulder, taper to the elbow, ends rounded by profile,
        # radius just proud of the body arm skin.
        # CY spike root: _gate_arm_c cy ~1.51 lekin Char5 bind cap
        # centre ~1.41 hai -- scale cap ko oopar utha kar pauldron/
        # sleeve se alag karta tha (safed spike). Centre asal par.
        var c2 := _gate_arm_c(ax, ch)
        c2.x -= 0.10  # CY Char5 cap centreline asal bind par
        var as2 := _gate_profile(ax, [[0.13, 0.56], [0.183, 0.78],
            [0.23, 0.76], [0.30, 0.69], [0.355, 0.62], [0.40, 0.52]])
        v.y = c2.x + (v.y - c2.x) * as2
        v.z = c2.y + (v.z - c2.y) * as2
        return v
    if ch == 5 and "Tattoo" in name:
        # child AA: hug the new tapered deltoid (was floating on
        # the slab, reading as a printed board)
        var c3 := _gate_arm_c(ax, ch)
        c3.x -= 0.10  # CY tattoo centreline bhi asal cap par
        var ts := _gate_profile(ax, [[0.14, 0.80], [0.23, 0.90],
            [0.32, 0.82]])  # child BA ink prouder
        v.x = 0.215 + (v.x - 0.215) * 0.94  # child BA
        v.y = c3.x + (v.y - c3.x) * ts
        v.z = c3.y + (v.z - c3.y) * ts
        # child AU sliver: tattoo top edge stopped short of the
        # pauldron underside, leaving a bare skin strip over the
        # ink. Top rows lift 22mm up under the rim (front rows
        # most, where the sliver showed) and tuck inboard.
        var ttop := _gate_ss(1.46, 1.56, v.y)
        v.y += 0.010 * ttop * (0.55 + 0.45 * _gate_ss(-0.09, -0.03, v.z))  # child BA lift 22->10mm
        v.x -= 0.004 * ttop
        return v
    if ch == 5 and "Glove" in name:
        return v  # CA fingerless glove shell baked, disc recentre hataya
    if false and ch == 5 and "Glove" in name:
        # child AE: glove sat ~40mm above the palm centre (hand
        # verts cy 1.111 at ax .56-.63, glove cy 1.17) and read
        # beside the hand in pose. Recentre on the palm, flatten.
        if "Cuff" in name:
            v.y -= 0.020
            v.z += 0.008
        else:
            v.y = 1.115 + (v.y - 1.170) * 0.85
            v.z = -0.012 + (v.z + 0.028) * 0.70
        return v
    if ch == 9 and ("Glove" in name or mat_name == "Char9Gloves"):
        # CA: kaala glove DISC (thumb ke saath tairta oval) khatam --
        # shell ko dorsal palm pad mein badla: palm centre par chipka,
        # patla, ungliyon ke base se pehle khatam (fingerless read).
        v.y = 1.125 + (v.y - 1.145) * 0.25
        v.z = -0.020 + (v.z + 0.010) * 0.30
        v.x = signf(v.x) * (0.600 + (ax - 0.600) * 0.55)
        return v
    # ---- sheet4 sleeves / tee panels / mask (child AA chest) ----
    if ch >= 6 and "Sleeve" in name:
        var c6 := _gate_arm_c(ax, ch)
        var ss6 := _gate_profile(ax, [[0.10, 0.96], [0.30, 0.94],
            [0.45, 0.90], [0.65, 0.86]])
        ss6 *= 1.0 + 0.016 * sin(ax * 85.0 + float(ch))
        v.y = c6.x + (v.y - c6.x) * ss6
        v.z = c6.y + (v.z - c6.y) * ss6
        return v
    if false and ch >= 8 and "Tee" in name:  # CD tee panel tang/curved + flaps baked, rectangle deform hataya
        # child AE: panel read as a flat black/white rectangle
        # card on the chest, detached from the gaiter above.
        # Wider (fills the open shirt front, sheet), top rises
        # to merge under the gaiter, sides wrap back, hem drops.
        var tw := _gate_profile(v.y, [[1.14, 0.98], [1.30, 1.14],
            [1.45, 1.20], [1.58, 1.10]])
        v.x *= tw
        if ch == 9:
            v.y = 1.365 + (v.y - 1.365) * 1.06
        v.z += 0.014 - 0.042 * pow(clampf(ax / 0.092, 0.0, 1.0), 2.0)
        v.z += 0.010 * exp(-pow((v.y - 1.44) / 0.09, 2.0)) \
            * (1.0 - clampf(ax / 0.092, 0.0, 1.0))
        return v
    if ch == 9 and "Mask" in name:
        # child AE: sheet mask is a neck gaiter pulled down
        # around the neck over the black tee -- AA shrank it to
        # a black oval blob floating on the throat. Wrap the
        # shell around the neck: front sits on the tee top,
        # sides sweep back, top edge below the jaw, bottom
        # edge merges into the tee.
        var mx := clampf(ax / 0.061, 0.0, 1.0)
        v.x *= 1.18
        v.y = 1.588 + (v.y - 1.570) * 0.82 - 0.016 * mx * mx
        v.z = 0.058 + (v.z - 0.093) * 0.62 - 0.105 * mx * mx
        return v
    if ch == 5 and name == "Char5Pants" and v.y < 0.30:
        return v  # CA pants skinny fit baked
    if false and ch == 5 and name == "Char5Pants" and v.y < 0.30:
        var pcx := 0.155 * signf(v.x)
        var ps5 := _gate_profile(v.y, [[0.12, 0.82], [0.22, 0.92],
            [0.30, 1.0]])
        v.x = pcx + (v.x - pcx) * ps5
        v.z = -0.05 + (v.z + 0.05) * ps5
        return v
    # ---- boots / shoes / soles (all chars): real boot foot
    if ch == 5 and "Boot" in name:
        return v  # CA boot shaft/foot shell fit baked
    if "BootTop" in name or (ch >= 6 and "Boot" in name):
        # child AA: shaft centre follows the leg line and tapers
        # to the ankle (was a straight slab tube, flat top edge)
        var cxb := signf(v.x) * _gate_profile(v.y,
            [[0.04, 0.168], [0.16, 0.158], [0.31, 0.146]])
        v.y = 0.045 + (v.y - 0.071) * 1.09
        var bs := _gate_profile(v.y, [[0.04, 0.80], [0.14, 0.86],
            [0.24, 0.93], [0.31, 1.0]])
        v.x = cxb + (v.x - cxb) * bs
        v.z = -0.052 + (v.z + 0.052) * bs + 0.018
        # top edge scallop (front higher, sides dip)
        if v.y > 0.26:
            v.y += 0.010 * _gate_ss(0.0, 0.05, v.z) \
                - 0.006 * _gate_ss(0.05, 0.10, absf(v.x - cxb))
        # child W: shaft top flares a touch, front tongue rises
        if v.y > 0.24:
            v.y += 0.012 * _gate_ss(0.0, 0.05, v.z)
        return v
    if "Toe" in name or "Sole" in name:
        # child W: toe cap was a flat pale disc detached from the
        # shoe; now a raised vamp/toe-box meeting the sole, front
        # pulled back and rounded, sole shortened to match
        var cxt := 0.186 * signf(v.x)
        if "Toe" in name:
            if v.z > 0.06:
                var tf := _gate_ss(0.06, 0.18, v.z)
                v.y += 0.020 * (1.0 - tf) * _gate_ss(0.01, 0.045, v.y)
                v.y -= 0.010 * tf * tf
                v.x = cxt + (v.x - cxt) * (1.03 - 0.36 * tf)  # BQ toe bevel (BM 1.04-0.33tf)
            if v.z > 0.115:
                v.z = 0.115 + (v.z - 0.115) * 0.72
        else:
            if v.z > 0.10:
                v.z = 0.10 + (v.z - 0.10) * 0.78
                v.x = cxt + (v.x - cxt) * 1.04
        if v.y < 0.012:
            v.y = maxf(v.y, 0.0) * 0.35
        return v
    # ---- head: jaw taper + chin (child W; eyes/brows separate,
    # only the lower face moves so seating is untouched)
    if ch == 5 and "Head" in name:
        return v  # BY face morph + neck skirt baked, jaw taper/clamp hataya
    if "Head" in name:
        # child AA sheet identity (was one jaw taper for all five,
        # so every face read as the same Vitruvian family member):
        # 5 soft female jaw, 6 square athletic, 7 wide heavy,
        # 8 narrow female chin + cheek, 9 slim long face
        var jaw_k: float = {5: 0.155, 6: -0.065, 7: -0.135,
            8: 0.195, 9: 0.145}[ch]  # child BA pass 6
        var cheek_k: float = {5: 0.034, 6: 0.052, 7: 0.082,
            8: 0.062, 9: -0.042}[ch]  # child BA pass 6
        # child AQ head-width identity (6/7 broader, 8/9 narrower);
        # fades out at the crown so hair seating is untouched
        var head_w: float = {5: 0.975, 6: 1.042, 7: 1.075,
            8: 0.945, 9: 0.962}[ch]  # child BA pass 6
        v.x *= lerpf(1.0, head_w, _gate_ss(1.95, 1.82, v.y))
        var chin_k: float = {5: 0.003, 6: 0.006, 7: 0.004,
            8: 0.002, 9: 0.005}[ch]
        if v.y < 1.76 and ax > 0.045:
            var jt := _gate_ss(1.76, 1.66, v.y) \
                * _gate_ss(0.045, 0.085, ax)
            v.x *= 1.0 - jaw_k * jt
        # cheekbones: widen + forward at y~1.80, sides only
        var cheek_y: float = {5: 1.805, 6: 1.795, 7: 1.785,
            8: 1.815, 9: 1.800}[ch]  # child BE pass 7
        var ck := exp(-pow((v.y - cheek_y) / 0.035, 2.0)) \
            * _gate_ss(0.05, 0.09, ax)
        v.x *= 1.0 + cheek_k * ck
        v.z += 0.35 * cheek_k * ck * _gate_ss(-0.02, 0.05, v.z)
        # temple narrowing (8/9) vs full temples (7)
        var tmp_k: float = {5: 0.02, 6: 0.0, 7: -0.015,
            8: 0.035, 9: 0.03}[ch]
        v.x *= 1.0 - tmp_k * exp(-pow((v.y - 1.875) / 0.04, 2.0)) \
            * _gate_ss(0.06, 0.10, ax)
        if v.y > 1.66 and v.y < 1.72 and ax < 0.035 and v.z > 0.03:
            v.z += chin_k
        # char9 longer face: chin drops a touch; char8 shorter
        if ax < 0.06 and v.y < 1.72:
            v.y += {5: 0.002, 6: -0.003, 7: 0.005, 8: 0.009,
                9: -0.014}[ch] * _gate_ss(1.72, 1.66, v.y)  # BA pass 6
        # child AE sheet identity, front face: per-char nose
        # (5 small straight, 6 strong bridge, 7 broad, 8 small
        # upturned, 9 long slim), brow ridge (7 heavy, 8 soft),
        # lip fullness (5/8 fuller, 7 thin under beard). Centre
        # strip only, so eye/brow seating is untouched.
        if v.z > 0.03 and ax < 0.055:
            var nose_k: float = {5: 0.0006, 6: 0.0135, 7: 0.0100,
                8: -0.0012, 9: 0.0115}[ch]  # child BA pass 6
            var nose_w: float = {5: 0.013, 6: 0.017, 7: 0.038,
                8: 0.0115, 9: 0.0115}[ch]
            v.z += nose_k * exp(-pow(ax / nose_w, 2.0)) \
                * exp(-pow((v.y - 1.795) / 0.045, 2.0))
            var ridge_k: float = {5: -0.0012, 6: 0.0055, 7: 0.0088,
                8: -0.0028, 9: 0.0038}[ch]  # child BA pass 6
            v.z += ridge_k * exp(-pow((ax - 0.042) / 0.026, 2.0)) \
                * exp(-pow((v.y - 1.845) / 0.022, 2.0))
            var lip_k: float = {5: 0.003, 6: 0.001, 7: -0.001,
                8: 0.0035, 9: 0.0015}[ch]
            v.z += lip_k * exp(-pow(ax / 0.024, 2.0)) \
                * exp(-pow((v.y - 1.748) / 0.016, 2.0))
            # philtrum/jaw centre definition differs per sheet
            v.z -= 0.002 * exp(-pow(ax / 0.012, 2.0)) \
                * exp(-pow((v.y - 1.725) / 0.014, 2.0)) \
                * (1.0 if ch in [6, 7] else 0.3)
        # child BE jaw-side spikes: sparse head-shell verts below
        # the jaw angle stuck out as pale shards (char5 worst).
        # Lower side verts blend in/down into the neck line.
        var jaw_side := _gate_ss(1.72, 1.64, v.y) \
            * _gate_ss(0.048, 0.088, ax)
        var js_k: float = {5: 0.0, 6: 0.05, 7: 0.04, 8: 0.10,
            9: 0.08}[ch]
        v.x *= 1.0 - js_k * jaw_side
        # BE iter3: y-drop tore the head-shell bottom ring into
        # a jagged collar (iter2 shot) -- x-only tuck now
        # child BI jaw spikes: BE left char5 at BA level (tuck
        # tore the collar). Soft radial clamp instead: below the
        # jaw angle, verts further than ~58mm from the neck axis
        # ease toward that radius (smooth in r, wide y band, so
        # neighbouring verts move together -- no torn ring).
        if ch == 5:
            var clamp_k := _gate_ss(1.74, 1.62, v.y) \
                * _gate_ss(1.52, 1.60, v.y) \
                * _gate_ss(0.035, 0.065, ax)
            var rel_j := Vector2(v.x, v.z + 0.02)
            var r_j := rel_j.length()
            if r_j > 0.046 and clamp_k > 0.0:
                var r_new := lerpf(r_j,
                    0.046 + (r_j - 0.046) * 0.24, 0.95 * clamp_k)  # BQ pale skirt tighter (BI 50mm/0.30)
                rel_j *= r_new / r_j
                v.x = rel_j.x
                v.z = rel_j.y - 0.02
        # child BE identity pass 7: forehead slope + chin
        # projection + cheek height differ per sheet (pass 6
        # widened widths; profile still read one family).
        if v.z > 0.02 and ax < 0.075:
            var fore_k: float = {5: -0.002, 6: 0.004, 7: 0.006,
                8: -0.004, 9: 0.001}[ch]
            v.z += fore_k * exp(-pow((v.y - 1.885) / 0.035, 2.0))
            var chin_z: float = {5: 0.001, 6: 0.005, 7: 0.003,
                8: -0.001, 9: 0.004}[ch]
            v.z += chin_z * exp(-pow(ax / 0.028, 2.0)) \
                * exp(-pow((v.y - 1.685) / 0.025, 2.0))
        # child BI identity pass 8: chin width, jaw-angle height
        # and nose-tip height per sheet (pass 7 did forehead/
        # chin projection/cheek height; front silhouette still
        # read one family). 5 pointed chin, 6 square, 7 widest
        # + low jaw angle, 8 smallest chin + high angle, 9 slim.
        var chin_w: float = {5: 0.90, 6: 1.09, 7: 1.14,
            8: 0.86, 9: 0.94}[ch]
        v.x *= lerpf(1.0, chin_w, exp(-pow((v.y - 1.682) / 0.030, 2.0))
            * (1.0 - _gate_ss(0.035, 0.070, ax)))
        var jaw_dy: float = {5: 0.004, 6: -0.002, 7: -0.006,
            8: 0.006, 9: 0.001}[ch]
        v.y += jaw_dy * exp(-pow((ax - 0.072) / 0.028, 2.0)) \
            * exp(-pow((v.y - 1.705) / 0.045, 2.0))
        if v.z > 0.04 and ax < 0.030:
            var tip_dy: float = {5: 0.002, 6: -0.001, 7: -0.003,
                8: 0.004, 9: -0.002}[ch]
            v.y += tip_dy * exp(-pow(ax / 0.016, 2.0)) \
                * exp(-pow((v.y - 1.788) / 0.022, 2.0))
        # BM identity pass 9: forehead width + nasolabial/cheek
        # hollow + chin cleft strength per sheet (pass 8 did chin
        # width/jaw height/nose tip; upper face still one family).
        var fore_w: float = {5: 0.97, 6: 1.03, 7: 1.06,
            8: 0.94, 9: 0.96}[ch]
        v.x *= lerpf(1.0, fore_w, exp(-pow((v.y - 1.885) / 0.038, 2.0))
            * _gate_ss(0.035, 0.080, ax))
        if v.z > 0.02:
            var hollow_k: float = {5: 0.001, 6: 0.0025, 7: -0.001,
                8: 0.002, 9: 0.003}[ch]
            v.z -= hollow_k * exp(-pow((ax - 0.045) / 0.020, 2.0)) \
                * exp(-pow((v.y - 1.755) / 0.028, 2.0))
            var cleft_k: float = {5: 0.0, 6: 0.0018, 7: 0.0012,
                8: 0.0, 9: 0.0008}[ch]
            v.z -= cleft_k * exp(-pow(ax / 0.008, 2.0)) \
                * exp(-pow((v.y - 1.682) / 0.014, 2.0))
        # BQ identity pass 10: mouth width + nostril flare +
        # eye-socket depth per sheet (pass 9 did forehead/hollow/
        # cleft; mouth/nose-base/socket still one family).
        var mouth_w: float = {5: 0.94, 6: 1.06, 7: 1.10,
            8: 0.90, 9: 1.00}[ch]
        v.x *= lerpf(1.0, mouth_w, exp(-pow((v.y - 1.748) / 0.018, 2.0))
            * _gate_ss(0.008, 0.030, ax)
            * (1.0 - _gate_ss(0.040, 0.065, ax))
            * _gate_ss(0.02, 0.05, v.z))
        if v.z > 0.03:
            var flare_k: float = {5: 0.0, 6: 0.0012, 7: 0.0022,
                8: -0.0006, 9: 0.0004}[ch]
            v.x += signf(v.x) * flare_k \
                * exp(-pow((ax - 0.020) / 0.010, 2.0)) \
                * exp(-pow((v.y - 1.782) / 0.014, 2.0))
            var sock_k: float = {5: 0.0006, 6: 0.0018, 7: 0.0024,
                8: -0.0008, 9: 0.0012}[ch]
            v.z -= sock_k * exp(-pow((ax - 0.040) / 0.024, 2.0)) \
                * exp(-pow((v.y - 1.828) / 0.026, 2.0))
        return v
    # ---- body: chest, hands/fingers, joints, feet + ankle
    if "Body" in name:
        # child BE chest natural: subtle pec swell + sternum
        # groove (6/7/9), soft upper chest (8); under clothes
        # shells, visible at neckline/tee edge only.
        if ch >= 6 and v.y > 1.30 and v.y < 1.62 and ax < 0.20 \
                and v.z > 0.0:
            var pec_k: float = {6: 0.010, 7: 0.013, 8: 0.006,
                9: 0.008}[ch]
            v.z += pec_k * exp(-pow((ax - 0.075) / 0.055, 2.0)) \
                * exp(-pow((v.y - 1.46) / 0.075, 2.0))
            v.z -= 0.004 * exp(-pow(ax / 0.018, 2.0)) \
                * exp(-pow((v.y - 1.47) / 0.09, 2.0))
            # child BI clavicle groove above the pec swell
            v.z -= 0.004 * exp(-pow((ax - 0.085) / 0.045, 2.0)) \
                * exp(-pow((v.y - 1.545) / 0.020, 2.0))  # BM clavicle
            # BM lower-pec edge shadow line (natural chest read)
            v.z -= 0.003 * exp(-pow((ax - 0.075) / 0.050, 2.0)) \
                * exp(-pow((v.y - 1.395) / 0.018, 2.0))  # BQ lower-pec
        # child W char5 chest patch: the front chest surface hung
        # in front of the tank scoop as a mottled bib. Below the
        # neckline curve it now sits behind the tank; the visible
        # upper chest/neck keeps its shape (clean skin texture).
        if ch == 5 and v.y > 1.28 and v.y < 1.66 and ax < 0.175 \
                and v.z > -0.09:
            # child AU chest bib root cause (GLB audit): the body
            # has NO front-chest verts between y1.42-1.55 -- big
            # triangles run from the y1.552 chest ring straight to
            # the armhole side verts (x0.167), crossing the tank
            # scoop as a flat skin bib with a torn intersection
            # edge, and the ring itself is a stepped polygon around
            # the neck. Fix: remap the ring onto a smooth curve
            # just above the analytic scoop (y = scoop+10mm, z a
            # smooth sternum profile), recess below-scoop skin
            # 30mm behind the tank (AA 16mm still poked through in
            # patches), and tuck the armhole side verts in/back
            # behind strap+tank so no skin spike crosses the grey
            # shoulder panel.
            var neck_y := 1.500 + 0.050 * _gate_ss(0.0, 0.115, ax)
            var ring := _gate_ss(1.60, 1.565, v.y) \
                * _gate_ss(1.50, 1.545, v.y) \
                * (1.0 - _gate_ss(0.09, 0.13, ax)) \
                * _gate_ss(-0.01, 0.02, v.z)
            v.y = lerpf(v.y, neck_y + 0.010, 0.88 * ring)
            v.z = lerpf(v.z, 0.030 - 0.55 * ax * ax, 0.65 * ring)
            var under := _gate_ss(neck_y + 0.02, neck_y - 0.05, v.y)
            v.z -= 0.030 * under * _gate_ss(-0.01, 0.05, v.z)
            var armhole := _gate_ss(0.12, 0.16, ax) \
                * _gate_ss(1.52, 1.47, v.y)
            v.x *= 1.0 - 0.07 * armhole
            v.z -= 0.022 * armhole
            # sternum/collarbone softening above the scoop
            v.z -= 0.004 * exp(-pow((v.y - 1.545) / 0.03, 2.0)) \
                * (1.0 - _gate_ss(0.02, 0.09, ax))
            # child AU iter2 throat edge: chest triangles met the
            # neck cylinder in a stepped line across the throat.
            # Front verts in the throat band blend onto a smooth
            # sternum-to-neck z profile so the surface is continuous.
            var throat := _gate_ss(1.545, 1.585, v.y) \
                * _gate_ss(1.66, 1.625, v.y) \
                * (1.0 - _gate_ss(0.055, 0.095, ax)) \
                * _gate_ss(-0.01, 0.02, v.z)
            v.z = lerpf(v.z, 0.036 - 0.85 * ax * ax, 0.70 * throat)
            # child BA throat jagged root cause: body chest shell
            # top edge intersected the head/neck mesh in a stepped
            # torn line (tone mismatch made it read worse). Upper
            # throat verts now tuck radially inside the neck
            # cylinder so the seam hides under the neck surface.
            var tuck := _gate_ss(1.555, 1.625, v.y) \
                * (1.0 - _gate_ss(0.090, 0.140, ax)) \
                * _gate_ss(-0.14, -0.06, v.z)
            v.x *= 1.0 - 0.0 * tuck  # BY skirt seam dhakta hai, tuck hataya
            v.z = -0.02 + (v.z + 0.02) * (1.0 - 0.0 * tuck)  # BY
            v.y -= 0.0 * tuck  # BY
            # child BI jaw spikes root: the tan jagged collar in
            # the BE/BI jawside+neckfront shots is THIS body top
            # ring (y~1.58-1.64) sitting outside the head neck;
            # the trap clamp below never runs for char5 (early
            # return). Soft radial clamp of the upper ring into
            # the neck radius so the seam hides under the head
            # mesh (smooth in r + wide y band = no torn ring).
            # BM iter2: BI ring gate excluded front-centre verts
            # (ax>30mm), so the tan collar front never moved.
            # Centre included now; skirt flare tried + reverted
            # (pale jagged flare worse in jawside shot).
            var ring_k := _gate_ss(1.40, 1.56, v.y) \
                * (1.0 - _gate_ss(0.085, 0.115, ax))
            var rel_r := Vector2(v.x, v.z + 0.02)
            var r_r := rel_r.length()
            # BM: ring tucks under the head skirt (r38mm, -20mm)
            if false and r_r > 0.038 and ring_k > 0.0:  # BY ring clamp hataya
                var r_rn := lerpf(r_r,
                    0.038 + (r_r - 0.038) * 0.18, 0.97 * ring_k)  # BQ iter2 gentler cone (iter1 36mm/0.14 steep jagged edge)
                rel_r *= r_rn / r_r
                v.x = rel_r.x
                v.z = rel_r.y - 0.02
                v.y -= 0.022 * ring_k  # BQ iter2 drop
            return v
        # neck/traps: widen the neck base into the shoulders
        if v.y > 1.52 and v.y < 1.70 and ax > 0.03 and ax < 0.20:
            var tr := exp(-pow((v.y - 1.575) / 0.055, 2.0)) \
                * _gate_ss(0.03, 0.10, ax)
            v.x *= 1.0 + 0.02 * tr
            v.y -= 0.008 * tr
            if ch == 5:
                # child AU neck spike: sparse trap triangles ended
                # in a skin point behind the jaw. Side neck verts
                # pull in + slope down into the shoulder line.
                var spike := _gate_ss(0.065, 0.105, ax) \
                    * _gate_ss(1.70, 1.60, v.y)
                v.x *= 1.0 - 0.17 * spike  # child BE iter4 = BA
                v.y -= 0.020 * spike
                v.z -= 0.008 * spike * _gate_ss(0.0, -0.05, v.z)
                # child BI: same soft radial clamp as the head
                # shell, so the body trap point behind the jaw
                # eases into the neck radius instead of spiking
                var rel_t := Vector2(v.x, v.z + 0.02)
                var r_t := rel_t.length()
                if r_t > 0.075 and spike > 0.0:
                    var r_tn := lerpf(r_t,
                        0.075 + (r_t - 0.075) * 0.55, 0.8 * spike)
                    rel_t *= r_tn / r_t
                    v.x = rel_t.x
                    v.z = rel_t.y - 0.02
            return v
        if ax > 0.48 and v.y > 1.00 and v.y < 1.34 and absf(v.z) < 0.14:
            # child AA: scale around the real hand centreline
            # (W used a flat y=1.165 pivot: fingers sheared thin).
            # Wrist taper, palm thickness, knuckle swell, fingers
            # tapered with a slight natural curl.
            var hc := _gate_arm_c(ax, ch)
            var fx := 0.48 + (ax - 0.48) * 0.90
            v.x = signf(v.x) * fx
            var palm := _gate_ss(0.62, 0.54, ax)
            var wrist := 1.0 - 0.13 \
                * exp(-pow((ax - 0.53) / 0.028, 2.0))
            var knuckle := 1.0 + 0.09 \
                * exp(-pow((ax - 0.595) / 0.030, 2.0))
            var tip_t := _gate_ss(0.58, 0.69, ax)
            var hs := wrist * knuckle * (1.0 - 0.27 * tip_t)  # BQ body-hand tip (BM 0.25)
            v.z = hc.y + (v.z - hc.y) * hs * (1.0 + 0.08 * palm)
            v.y = hc.x + (v.y - hc.x) * hs
            v.z += 0.014 * tip_t * tip_t  # finger curl forward
            v.y -= 0.005 * tip_t
            return v
        if ax > 0.14 and ax < 0.56 and v.y > 1.10 and v.y < 1.68:
            # child AA: deltoid swell, elbow taper, forearm muscle
            # around the real centreline (elbow at ax~0.355, not
            # 0.42 as W assumed)
            var ac := _gate_arm_c(ax, ch)
            var a_s := 1.0 \
                + 0.090 * exp(-pow((ax - 0.215) / 0.055, 2.0)) \
                - 0.115 * exp(-pow((ax - 0.355) / 0.030, 2.0)) \
                + 0.07 * exp(-pow((ax - 0.43) / 0.045, 2.0)) \
                - 0.06 * exp(-pow((ax - 0.53) / 0.03, 2.0))  # BE joints
            v.y = ac.x + (v.y - ac.x) * a_s
            v.z = ac.y + (v.z - ac.y) * a_s
            return v
        if v.y > 0.40 and v.y < 0.78 and ax > 0.05 and ax < 0.24:
            # knee taper + patella front, calf swell below
            var kcx := 0.145 * signf(v.x)
            var ks := 1.0 - 0.08 * exp(-pow((v.y - 0.575) / 0.042, 2.0)) \
                + 0.08 * exp(-pow((v.y - 0.44) / 0.070, 2.0))  # BE knee/calf
            v.x = kcx + (v.x - kcx) * ks
            v.z = -0.045 + (v.z + 0.045) * ks
            if v.z > 0.0:
                v.z += 0.013 * exp(-pow((v.y - 0.575) / 0.034, 2.0))  # BQ patella (BM 12mm/36mm)
            return v
        if ch == 5 and mat_name == "Char5Shoes" and v.y < 0.10:
            # bare-foot mesh -> boot foot. Child W: individual toe
            # bumps merged into one rounded toe-box (toes poked out
            # of the boot front), vamp cap smooth, flat sole.
            var cxf := 0.186 * signf(v.x)
            v.x = cxf + (v.x - cxf) * 1.07
            if v.z > 0.055:
                var tf2 := _gate_ss(0.055, 0.14, v.z)
                v.z = 0.055 + (v.z - 0.055) * 0.36
                v.x = cxf + (v.x - cxf) * (1.0 - 0.46 * tf2)
                # cap the top into a smooth toe-box dome
                var cap_y := 0.058 - 0.034 * tf2
                if v.y > cap_y:
                    v.y = cap_y + (v.y - cap_y) * 0.30
                if v.y > 0.018:
                    v.y += 0.012 * (1.0 - tf2)
            if v.z > -0.03 and v.z < 0.055 and v.y > 0.035:
                v.y += 0.030  # vamp rises to meet the boot shaft
            if v.z < -0.075:
                v.z = -0.075 + (v.z + 0.075) * 0.72  # heel block
            if v.y < 0.012:
                v.y = maxf(v.y, 0.0) * 0.35
            return v
        if v.y < 0.18 and ax > 0.08 and v.y > 0.02:
            # ankle taper tucks inside boot/shoe (no skin gap)
            var cxa := 0.16 * signf(v.x)
            var ank := 0.88 if ch == 5 else 0.92
            v.x = cxa + (v.x - cxa) * ank
            v.z = -0.04 + (v.z + 0.04) * ank
            return v
    if false and ch >= 6 and ("Calf" in name or "Thigh" in name):  # CD taangein moti baked
        # child W: char9 legs were sticks; fuller thigh/calf,
        # ankle stays slim
        var ccx := 0.135 * signf(v.x)
        var cs := _gate_profile(v.y, [[0.08, 1.02], [0.30, 1.42],
            [0.50, 1.30], [0.58, 1.18], [0.75, 1.38], [0.99, 1.20]])
        v.x = ccx + (v.x - ccx) * cs
        v.z = -0.05 + (v.z + 0.05) * cs
        return v
    return v

static func _gate_deform(mi: MeshInstance3D, ch: int) -> void:
    if ch < 5 or ch > 9 or mi.mesh == null:
        return
    var name := String(mi.name)
    var arrays0 := _surface_arrays(mi.mesh, 0)
    if arrays0.is_empty() or arrays0[Mesh.ARRAY_VERTEX] == null:
        return
    var key := name + "|" + str((arrays0[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
    if _gate_mesh_cache.has(key):
        mi.mesh = _gate_mesh_cache[key]
        return
    var out := ArrayMesh.new()
    for surf in range(_surface_count(mi.mesh)):
        var arrays := _surface_arrays(mi.mesh, surf)
        if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
            continue
        var src_mat := mi.mesh.surface_get_material(surf)
        var mat_name := src_mat.resource_name if src_mat else ""
        var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
        var moved := PackedVector3Array()
        moved.resize(verts.size())
        var any := false
        for i in range(verts.size()):
            moved[i] = _gate_vertex(name, ch, verts[i], mat_name)
            if moved[i] != verts[i]:
                any = true
        # clean array set only: the GLB carries COLOR_1..8 /
        # TEXCOORD_1..3 custom attributes; passing those back
        # through add_surface_from_arrays corrupts skinning
        # (head/hands/feet collapsed in the first gate round)
        var clean := []
        clean.resize(Mesh.ARRAY_MAX)
        for slot in [Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR,
                Mesh.ARRAY_TEX_UV, Mesh.ARRAY_BONES,
                Mesh.ARRAY_WEIGHTS, Mesh.ARRAY_INDEX]:
            clean[slot] = arrays[slot]
        arrays = clean
        arrays[Mesh.ARRAY_VERTEX] = moved
        # child W: head keeps authored normals (recomputed
        # smooth normals darkened every face brown)
        if any and "Head" not in name \
                and arrays[Mesh.ARRAY_NORMAL] != null:
            # smooth normals from the deformed triangles
            var normals := PackedVector3Array()
            normals.resize(verts.size())
            var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] \
                if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
            var tri_count := idx.size() / 3 if not idx.is_empty() \
                else verts.size() / 3
            for t in range(tri_count):
                var i0 := idx[t * 3] if not idx.is_empty() else t * 3
                var i1 := idx[t * 3 + 1] if not idx.is_empty() else t * 3 + 1
                var i2 := idx[t * 3 + 2] if not idx.is_empty() else t * 3 + 2
                var fn := (moved[i1] - moved[i0]).cross(moved[i2] - moved[i0])
                normals[i0] += fn; normals[i1] += fn; normals[i2] += fn
            for i in range(normals.size()):
                normals[i] = normals[i].normalized() \
                    if normals[i].length() > 0.00001 else Vector3.UP
            arrays[Mesh.ARRAY_NORMAL] = normals
        out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
        if src_mat:
            out.surface_set_material(out.get_surface_count() - 1, src_mat)
    _gate_mesh_cache[key] = out
    mi.mesh = out

# ---------------- heavier build (baked in Blender v0.6.0) ----------------
static func _heavier(src: Mesh) -> Mesh:
    # v0.4 widened bind-pose vertices here at runtime; v0.6 bakes that
    # widen (plus extra torso/arm/thigh mass) into soldier_realistic.glb
    # via Blender, so the mesh is used as-is. Kept as a seam in apply().
    return src

# ---------------- beard / face / gear (original geometry) ----------------
static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material,
        scale := Vector3.ONE, rot := Vector3.ZERO) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    mi.mesh = mesh
    mi.position = pos
    mi.scale = scale
    mi.rotation = rot
    if mesh is PrimitiveMesh:
        (mesh as PrimitiveMesh).material = mat
    elif mesh is ArrayMesh:
        (mesh as ArrayMesh).surface_set_material(0, mat)  # v3.6 lid shell
    parent.add_child(mi)
    return mi

static func _sphere(seg := 14, rings := 10) -> SphereMesh:
    # v1.0.0: was 24x16 (~720 tris) even for 3 cm eyeballs; eyes/lids
    # and the pack body read identical at these counts
    var m := SphereMesh.new()
    m.radius = 0.5
    m.height = 1.0
    m.radial_segments = seg
    m.rings = rings
    return m

## v3.6 almond eyelid shell (unit space: x -0.5..0.5 across, y 0 top
## to -1 rim, z bulge). Node scale (width, open_h, depth); blink grows
## scale.y so the rim sweeps down over the eyeball. Replaces the flat
## sphere lids that read as pale bands + under-eye lines.
static func _lid_shell_mesh() -> ArrayMesh:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var cols := 13
    var rows := 7
    var pts: Array = []
    for r in range(rows):
        var v := float(r) / float(rows - 1)  # 0 top -> 1 rim
        var row: Array = []
        for c in range(cols):
            var u := -1.0 + 2.0 * float(c) / float(cols - 1)
            # HK blink disc: band lid pale/grey disc read tha --
            # geometry: rim almond (centre gehra, corners oopar),
            # width rim par taper, z bulge 0.55->0.34 (4-5mm proud
            # cap), corners peeche tuck, fold crease groove shading
            var x := u * 0.5 * (1.0 - 0.24 * v * u * u)
            var y := -v * (1.0 - 0.38 * u * u) - 0.10 * (1.0 - u * u) * v
            var z := 0.34 * (1.0 - u * u) * sin(v * PI * 0.72) - 0.58 * u * u \
                - 0.10 * exp(-pow((v - 0.35) / 0.12, 2.0)) * (1.0 - u * u)
            row.append(Vector3(x, y, z))
        pts.append(row)
    for r in range(rows - 1):
        for c in range(cols - 1):
            var a: Vector3 = pts[r][c]
            var b: Vector3 = pts[r][c + 1]
            var d: Vector3 = pts[r + 1][c]
            var e: Vector3 = pts[r + 1][c + 1]
            st.add_vertex(a); st.add_vertex(d); st.add_vertex(b)
            st.add_vertex(b); st.add_vertex(d); st.add_vertex(e)
    st.generate_normals()
    return st.commit()

static func _box(size: Vector3) -> BoxMesh:
    var m := BoxMesh.new()
    m.size = size
    return m

static func _cyl(r: float, h: float, seg := 14) -> CylinderMesh:
    var m := CylinderMesh.new()
    m.top_radius = r
    m.bottom_radius = r
    m.height = h
    m.radial_segments = seg
    return m

static func _attach(skel: Skeleton3D, bone: String, gear_name: String) -> Node3D:
    for c in skel.get_children():
        if c.name == gear_name:
            skel.remove_child(c)
            c.free()
    var att := BoneAttachment3D.new()
    att.name = gear_name
    att.bone_name = bone
    skel.add_child(att)
    var holder := Node3D.new()
    holder.scale = Vector3.ONE * 100.0  # rig node is 0.01 -> holder metres
    att.add_child(holder)
    return holder

static func _muted(c: Color, sat := 0.45, val := 0.72) -> Color:
    return Color.from_hsv(c.h, c.s * sat, clampf(c.v * val, 0.05, 0.85))


static func _helmet_dressing(head: Node3D, camo: Texture2D,
        cloth_n: Texture2D) -> void:
    var band := TorusMesh.new()
    band.inner_radius = 0.100
    band.outer_radius = 0.114
    band.rings = 20
    band.ring_segments = 8
    _part(head, band, Vector3(0, 0.165, 0.032),
        _mat(Color(0.72, 0.74, 0.68), 0.94, camo, 3.0, 0.0, cloth_n, 0.6),
        Vector3(1.0, 0.62, 1.10))
    _part(head, _box(Vector3(0.046, 0.036, 0.030)), Vector3(0, 0.194, 0.114),
        _mat(Color(0.20, 0.21, 0.20), 0.88, null, 2.0, 0.0, cloth_n, 0.4),  # v2.1 matte: merges w/ rails
        Vector3.ONE, Vector3(0.35, 0, 0))
    # v1.1: side accessory rails + ear covers so the dome reads as a
    # ballistic helmet, not a smooth cap (PUBG Lv2/3 silhouette)
    var rail_mat := _mat(Color(0.16, 0.17, 0.15), 0.88, null, 2.0, 0.0, cloth_n, 0.4)  # v2.1 matte polymer: one cloth bucket
    for side in [-1.0, 1.0]:
        _part(head, _box(Vector3(0.018, 0.030, 0.150)),
            Vector3(side * 0.112, 0.168, 0.010), rail_mat,
            Vector3.ONE, Vector3(0.06, 0, side * 0.10))
        _part(head, _box(Vector3(0.020, 0.085, 0.105)),
            Vector3(side * 0.108, 0.105, 0.005), rail_mat,
            Vector3.ONE, Vector3(0, 0, side * 0.06))
        _part(head, _box(Vector3(0.014, 0.022, 0.060)),
            Vector3(side * 0.118, 0.190, -0.045), rail_mat)

## Gear finish material: weapon-skin pattern at gear UV scale (primitive
## UVs are 0..1 per face, so scale up), factory = plain coloured matte.
static func _gear_mat(finish: String, role: String, base: Color,
        cloth_n: Texture2D) -> StandardMaterial3D:
    if finish == "factory" or not WeaponSkins.FINISHES.has(finish):
        return _mat(base, 0.72 if role == "main" else 0.85, null, 2.0,
            0.25 if role == "main" else 0.1, cloth_n, 0.35)
    var m := WeaponSkins.material_for(finish, role).duplicate() \
        as StandardMaterial3D
    m.resource_name = "Gear_" + finish + "_" + role
    m.uv1_scale = Vector3(2.4, 2.4, 2.4)
    return m

## v2.5 equipped cosmetics on the 4 characters: cap / helmet / mask on
## the head holder, backpack on Spine2, gloves on the hand bones.
## Helmet wins over cap (never both). Colours come from the look dict.
## CYBER-CARBON RIG backpack (design A final): rounded carbon shell,
## angled side armour with LED edge lines, SYS ONLINE panel, circuit
## LED pattern, molle field, side pouch(es), compression + shoulder
## straps with buckles, top handle. Back face is -Z. Level ladder:
## Lv1 compact / Lv2 + side pouch / Lv3 full rig, both pouches.
static func _cyber_pack(pack: Node3D, level: int, led: Color) -> void:
    var dims := {1: Vector3(0.30, 0.40, 0.16),
        2: Vector3(0.35, 0.48, 0.19), 3: Vector3(0.40, 0.56, 0.23)}
    var dim: Vector3 = dims[level]
    var W := dim.x
    var H := dim.y
    var D := dim.z
    var cz := -0.03  # body centre z; back face below
    var back := cz - D * 0.5
    var carbon_tex := _tex("res://assets/textures/carbon_weave.png")
    var carbon := _mat(Color(0.60, 0.62, 0.68), 0.46, carbon_tex, 5.5, 0.16)  # AJ bareek weave
    var carbon_dark := _mat(Color(0.42, 0.44, 0.50), 0.50, carbon_tex, 5.5, 0.14)
    var fabric := _mat(Color(0.055, 0.060, 0.070), 0.92)
    var panel := _mat(Color(0.035, 0.040, 0.048), 0.58, null, 2.0, 0.25)
    var strap := _mat(Color(0.075, 0.080, 0.090), 0.88)
    var glow := _mat(led, 0.12)
    glow.emission_enabled = true
    glow.emission = led
    glow.emission_energy_multiplier = 1.05  # child AJ: 1.55 par LED safed phat-ta tha
    var sys := _mat(Color.WHITE, 0.35,
        _tex("res://assets/textures/sys_online.png"), 1.0, 0.1)
    sys.emission_enabled = true
    sys.emission = Color.WHITE
    sys.emission_texture = _tex("res://assets/textures/sys_online.png")
    sys.emission_energy_multiplier = 0.55  # child AJ: panel parhna asaan
    sys.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
    sys.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    # main rounded shell + top dome cap + LED zip ring
    _part(pack, _sphere(26, 18), Vector3(0, 0, cz), carbon, dim)
    _part(pack, _sphere(24, 14), Vector3(0, H * 0.40, cz), carbon_dark,
        Vector3(W * 0.94, 0.15, D * 0.94))
    var ring := TorusMesh.new()
    ring.inner_radius = W * 0.40
    ring.outer_radius = W * 0.40 + 0.007
    ring.rings = 36
    ring.ring_segments = 6
    _part(pack, ring, Vector3(0, H * 0.335, cz), glow,
        Vector3(1.0, 0.55, D / W))
    # angled side armour plates + LED edge lines (design A silhouette)
    for side in [-1.0, 1.0]:
        _part(pack, _box(Vector3(0.028, H * 0.66, D * 0.80)),
            Vector3(side * (W * 0.5 - 0.012), -H * 0.04, cz), carbon_dark,
            Vector3.ONE, Vector3(0, side * 0.10, -side * 0.05))
        _part(pack, _box(Vector3(0.007, H * 0.52, 0.007)),
            Vector3(side * (W * 0.5 + 0.004), H * 0.02, back + 0.018), glow,
            Vector3.ONE, Vector3(0, 0, -side * 0.10))
        _part(pack, _box(Vector3(0.007, H * 0.20, 0.007)),
            Vector3(side * (W * 0.44), -H * 0.36, back + 0.010), glow,
            Vector3.ONE, Vector3(0, 0, side * 0.55))
        # side compression strap + buckle + cyan tick
        _part(pack, _box(Vector3(0.016, 0.034, D * 0.92)),
            Vector3(side * (W * 0.5 + 0.002), H * 0.10, cz), strap)
        _part(pack, _box(Vector3(0.022, 0.052, 0.070)),
            Vector3(side * (W * 0.5 + 0.006), H * 0.10, cz - D * 0.18), panel)
        _part(pack, _box(Vector3(0.024, 0.010, 0.040)),
            Vector3(side * (W * 0.5 + 0.006), H * 0.10, cz - D * 0.18), glow)
    # inset back panel (molle field) + SYS ONLINE display
    _part(pack, _sphere(20, 14), Vector3(0, -H * 0.12, back + 0.01),
        carbon_dark, Vector3(W * 0.78, H * 0.66, 0.07))  # rounded rear shell
    _part(pack, _box(Vector3(W * 0.58, H * 0.58, 0.018)),
        Vector3(0, -H * 0.14, back - 0.020), panel)
    var sys_w := 0.105 if level == 1 else 0.125
    _part(pack, _box(Vector3(sys_w + 0.018, sys_w * 0.62 + 0.018, 0.010)),
        Vector3(0, H * 0.315, back - 0.006), carbon_dark)
    var sys_quad := QuadMesh.new()
    sys_quad.size = Vector2(sys_w, sys_w * 0.62)
    _part(pack, sys_quad, Vector3(0, H * 0.315, back - 0.014), sys,
        Vector3.ONE, Vector3(0, PI, 0))
    # circuit LED pattern under the panel (angular hex traces)
    var cy := H * 0.16
    var traces := [
        [-0.055, 0.030, 0.075, 0.65], [0.055, 0.030, 0.075, -0.65],
        [-0.085, -0.012, 0.060, 0.0], [0.085, -0.012, 0.060, 0.0],
        [-0.055, -0.052, 0.075, -0.65], [0.055, -0.052, 0.075, 0.65],
        [0.0, 0.052, 0.070, 0.0], [0.0, -0.075, 0.070, 0.0]]
    if level == 1:
        traces = traces.slice(0, 6)
    var tscale := W / 0.35
    for t in traces:
        _part(pack, _box(Vector3(t[2] * tscale, 0.006, 0.006)),
            Vector3(t[0] * tscale, cy + t[1], back - 0.032), glow,
            Vector3.ONE, Vector3(0, 0, t[3]))
    for dot in [[-0.115, 0.030], [0.115, 0.030], [-0.115, -0.052],
            [0.115, -0.052]]:
        _part(pack, _sphere(8, 6),
            Vector3(dot[0] * tscale, cy + dot[1], back - 0.032), glow,
            Vector3(0.013, 0.013, 0.008))
    # molle webbing rows with stitch dividers
    var rows: int = 3 + level
    for r in range(rows):
        var ry := -H * 0.06 - float(r) * (H * 0.085)
        _part(pack, _box(Vector3(W * 0.60, 0.024, 0.012)),
            Vector3(0, ry, back - 0.032), strap)
        for dv in range(-2, 3):
            _part(pack, _box(Vector3(0.009, 0.028, 0.015)),
                Vector3(float(dv) * W * 0.15, ry, back - 0.033), fabric)
    # side pouch(es): Lv2 right, Lv3 both (rounded, LED stripe, zip)
    var pouch_sides: Array = [] if level == 1 else ([1.0] if level == 2
        else [-1.0, 1.0])
    for side in pouch_sides:
        var px: float = side * (W * 0.5 + 0.038)
        _part(pack, _sphere(18, 14), Vector3(px, -H * 0.20, cz - 0.01),
            carbon_dark, Vector3(0.078, 0.20, 0.135))
        _part(pack, _sphere(16, 10), Vector3(px, -H * 0.20 + 0.085, cz - 0.01),
            carbon, Vector3(0.10, 0.07, 0.14))
        _part(pack, _box(Vector3(0.008, 0.009, 0.105)),
            Vector3(px + side * 0.046, -H * 0.20 + 0.01, cz - 0.01), glow)
        _part(pack, _box(Vector3(0.008, 0.15, 0.008)),
            Vector3(px + side * 0.044, -H * 0.20, cz - 0.055), fabric)
    if level == 1:
        # flat utility pocket, left side
        _part(pack, _sphere(14, 10),
            Vector3(-(W * 0.5 + 0.018), -H * 0.22, cz), carbon_dark,
            Vector3(0.05, 0.15, 0.11))
    # bottom compression straps + buckles with LED ticks
    for side in [-1.0, 1.0]:
        _part(pack, _box(Vector3(0.034, H * 0.20, 0.012)),
            Vector3(side * W * 0.27, -H * 0.42, back - 0.006), strap)
        _part(pack, _box(Vector3(0.052, 0.045, 0.020)),
            Vector3(side * W * 0.27, -H * 0.47, back - 0.010), panel)
        _part(pack, _box(Vector3(0.030, 0.008, 0.022)),
            Vector3(side * W * 0.27, -H * 0.47, back - 0.010), glow)
    if level >= 3:
        _part(pack, _box(Vector3(W * 0.44, 0.009, 0.008)),
            Vector3(0, -H * 0.505, back + 0.03), glow)  # base LED bar
    # top carry handle (posts + grip)
    for side in [-1.0, 1.0]:
        _part(pack, _cyl(0.011, 0.055, 8),
            Vector3(side * 0.055, H * 0.5 + 0.018, cz), strap,
            Vector3.ONE, Vector3(0, 0, side * 0.35))
    _part(pack, _cyl(0.013, 0.115, 10),
        Vector3(0, H * 0.5 + 0.048, cz), strap,
        Vector3.ONE, Vector3(0, 0, PI / 2.0))
    # padded shoulder straps: over-shoulder run + chest front with
    # LED piping and chest strap. Pack holder sits -15cm z from
    # Spine2, so chest front is local z ~0.32 (vest pouches 0.20
    # world); straps sit proud of the vest without clipping pouches.
    for side in [-1.0, 1.0]:
        _part(pack, _box(Vector3(0.060, 0.024, 0.34)),
            Vector3(side * 0.13, H * 0.44, 0.15), fabric,
            Vector3.ONE, Vector3(0.10, 0, 0))
        _part(pack, _box(Vector3(0.060, 0.38, 0.026)),
            Vector3(side * 0.13, 0.03, 0.325), fabric,
            Vector3.ONE, Vector3(-0.10, 0, side * 0.04))
        _part(pack, _box(Vector3(0.007, 0.34, 0.007)),
            Vector3(side * 0.162, 0.03, 0.338), glow,
            Vector3.ONE, Vector3(-0.10, 0, side * 0.04))
        _part(pack, _box(Vector3(0.050, 0.060, 0.018)),
            Vector3(side * 0.13, -0.13, 0.345), panel)
    _part(pack, _box(Vector3(0.21, 0.028, 0.014)),
        Vector3(0, -0.02, 0.352), strap)
    _part(pack, _box(Vector3(0.045, 0.038, 0.020)),
        Vector3(0.03, -0.02, 0.356), panel)
    _part(pack, _box(Vector3(0.024, 0.008, 0.022)),
        Vector3(0.03, -0.02, 0.356), glow)
    # child AJ detail: zipper pulls, molle stitch lines, drain
    # grommets, strap adjuster sliders, side reflective ticks
    for side in [-1.0, 1.0]:
        _part(pack, _box(Vector3(0.010, 0.045, 0.006)),
            Vector3(side * W * 0.30, H * 0.30, back - 0.020), panel,
            Vector3.ONE, Vector3(0, 0, side * 0.35))  # zip pull
        _part(pack, _cyl(0.009, 0.006, 10),
            Vector3(side * W * 0.32, -H * 0.475, back - 0.012), panel,
            Vector3.ONE, Vector3(PI / 2.0, 0, 0))  # drain grommet
        _part(pack, _box(Vector3(0.052, 0.040, 0.016)),
            Vector3(side * 0.13, 0.14, 0.340), panel)  # strap adjuster
        _part(pack, _box(Vector3(0.036, 0.008, 0.018)),
            Vector3(side * 0.13, 0.14, 0.340), glow)
        _part(pack, _box(Vector3(0.006, 0.050, 0.012)),
            Vector3(side * (W * 0.5 + 0.010), -H * 0.28, cz + D * 0.30),
            glow)  # side reflective tick
    for r in range(rows):
        var sy2 := -H * 0.06 - float(r) * (H * 0.085) + 0.014
        _part(pack, _box(Vector3(W * 0.60, 0.003, 0.004)),
            Vector3(0, sy2, back - 0.039), fabric)  # stitch line
    # child BJ bag polish (design A locked): back-panel frame + seam
    # piping, lid zipper track, molle end caps, skid ribs, strap piping
    for side in [-1.0, 1.0]:
        _part(pack, _box(Vector3(0.008, H * 0.58, 0.008)),
            Vector3(side * W * 0.305, -H * 0.14, back - 0.030), carbon)
        for r in range(rows):
            _part(pack, _box(Vector3(0.014, 0.030, 0.016)),
                Vector3(side * W * 0.305,
                    -H * 0.06 - float(r) * (H * 0.085), back - 0.032),
                panel)  # molle end cap
        _part(pack, _box(Vector3(0.006, 0.36, 0.006)),
            Vector3(side * 0.098, 0.03, 0.338), glow,
            Vector3.ONE, Vector3(-0.10, 0, side * 0.04))  # strap piping
    _part(pack, _box(Vector3(W * 0.62, 0.008, 0.008)),
        Vector3(0, H * 0.155, back - 0.030), carbon)  # panel top frame
    _part(pack, _box(Vector3(W * 0.62, 0.008, 0.008)),
        Vector3(0, -H * 0.435, back - 0.030), carbon)  # panel base frame
    for i in range(9):  # lid zipper teeth under the LED ring
        _part(pack, _box(Vector3(0.012, 0.010, 0.006)),
            Vector3(-W * 0.32 + i * W * 0.08, H * 0.295, back - 0.012),
            panel)
    # child BN bag polish: lid zip pulls + side compression buckles
    for side in [-1.0, 1.0]:
        _part(pack, _box(Vector3(0.008, 0.040, 0.006)),
            Vector3(side * W * 0.18, H * 0.265, back - 0.016), glow,
            Vector3.ONE, Vector3(0, 0, side * 0.30))  # zip pull tab
        _part(pack, _box(Vector3(0.012, 0.052, 0.040)),
            Vector3(side * (W * 0.5 + 0.012), -H * 0.05, cz + D * 0.10),
            panel)  # compression buckle
        _part(pack, _box(Vector3(0.014, 0.010, 0.026)),
            Vector3(side * (W * 0.5 + 0.012), -H * 0.05, cz + D * 0.10),
            glow)
    # child BR bag polish (design A locked): corner guards + lid seam
    for side in [-1.0, 1.0]:
        _part(pack, _box(Vector3(0.030, 0.060, 0.030)),
            Vector3(side * W * 0.44, -H * 0.46, back - 0.020), panel,
            Vector3.ONE, Vector3(0, 0, side * 0.12))  # corner guard
        _part(pack, _box(Vector3(0.006, 0.030, 0.006)),
            Vector3(side * W * 0.18, H * 0.238, back - 0.014), panel)  # zip anchor
    _part(pack, _box(Vector3(W * 0.66, 0.005, 0.005)),
        Vector3(0, H * 0.288, back - 0.018), carbon)  # lid seam line
    for i in range(5):  # bottom skid ribs
        _part(pack, _box(Vector3(W * 0.50, 0.010, 0.014)),
            Vector3(0, -H * 0.505, cz - D * 0.30 + i * D * 0.15), panel)

## Child AJ plate-carrier vest: bag pehne hue character par front
## plate + mag pouches + cummerbund (pehle chars 1-9 par vest ka
## koi visual hi nahi tha, sirf damage number tha; sheet look bina
## bag ke waisa hi rehta hai). Bag A cyber family: carbon plate,
## LED piping bag ke led rang ki. Holder Spine2 origin par hai,
## front +z; bag chest straps (z~0.175) plate ke upar rehti hain,
## pouches un se aage (z~0.21).
static func _vest_carrier(skel: Skeleton3D, lk: Dictionary,
        led: Color, cloth_n: Texture2D,
        holders: Dictionary) -> void:
    var vest := _attach(skel, "mixamorig_Spine2", "GearVest")
    holders["vest"] = vest
    var character := int(lk.get("character", 1))
    # child AN: flat strike-face slab boxy tha, pouches gun ke peeche
    # neeche chhupte thay, chars 5-9 par verify nahi tha, vest skin
    # helmet finish follow nahi karta tha. Ab curved segmented plate
    # (centre + do side panels wrap), pouches oopar/aage mag tips ke
    # saath, per-char width, plate/pouch finish = helmet finish.
    var pw: float = {5: 0.310, 6: 0.302, 7: 0.330, 8: 0.286,
        9: 0.296}.get(character, 0.335)
    # child AR vest levels: Lv1 halki/tang plate 2 pouches, Lv2 asal,
    # Lv3 chaudi plate + gardan guard + groin flap
    var vest_level: int = {"vest1": 1, "vest2": 2, "vest3": 3}.get(
        String(lk.get("vest_style", "auto")), 2)
    pw *= {1: 0.92, 2: 1.0, 3: 1.07}[vest_level]
    var carbon_tex := _tex("res://assets/textures/carbon_weave.png")
    # vest item ki apni finish jeet-ti hai; factory ho to helmet
    # finish follow (AN vest-skin usool barqarar)
    var vfin := String(lk.get("vest_finish", "factory"))
    var hfin := vfin if vfin != "factory" else String(
        lk.get("helmet_finish", "factory"))
    var plate := _gear_mat(hfin, "main", Color(0.30, 0.32, 0.36), cloth_n) \
        if hfin != "factory" else _mat(Color(0.30, 0.32, 0.36), 0.52,
        carbon_tex, 5.5, 0.14)
    var accent := _gear_mat(hfin, "accent", Color(0.16, 0.17, 0.18),
        cloth_n)
    var fabric := _mat(Color(0.075, 0.082, 0.088), 0.92, null, 2.0, 0.0,
        cloth_n, 0.5)
    var pouch_mat := _gear_mat(hfin, "dark", Color(0.11, 0.115, 0.12),
        cloth_n) if hfin != "factory" else _mat(Color(0.11, 0.115, 0.12),
        0.88, null, 2.0, 0.0, cloth_n, 0.5)
    var webbing := _mat(Color(0.16, 0.17, 0.18), 0.9, null, 2.0, 0.0,
        cloth_n, 0.4)
    var stitch := _mat(Color(0.42, 0.44, 0.46), 0.9)
    var glow := _mat(led, 0.12)
    glow.emission_enabled = true
    glow.emission = led
    glow.emission_energy_multiplier = 1.05
    # curved segmented front plate: centre panel + wrap side panels +
    # tapered upper chest (flat slab khatam)
    _part(vest, _sphere(24, 16), Vector3(0, -0.048, 0.148), plate,
        Vector3(pw * 0.76, 0.365, 0.082))
    for side in [-1.0, 1.0]:
        _part(vest, _sphere(20, 14),
            Vector3(side * pw * 0.360, -0.050, 0.126), plate,
            Vector3(pw * 0.48, 0.345, 0.070),
            Vector3(0, -side * 0.46, 0))
        # side edge LED piping panel seam par
        _part(vest, _box(Vector3(0.007, 0.270, 0.007)),
            Vector3(side * pw * 0.405, -0.048, 0.158), glow,
            Vector3.ONE, Vector3(0, -side * 0.46, side * 0.05))
    _part(vest, _sphere(22, 12), Vector3(0, 0.098, 0.140), plate,
        Vector3(pw * 0.88, 0.155, 0.066), Vector3(-0.20, 0, 0))
    _part(vest, _sphere(20, 12), Vector3(0, -0.198, 0.142), plate,
        Vector3(pw * 0.78, 0.120, 0.064), Vector3(0.16, 0, 0))
    # top edge LED piping teen segments mein (curve follow)
    _part(vest, _box(Vector3(pw * 0.46, 0.008, 0.008)),
        Vector3(0, 0.140, 0.166), glow)
    for side in [-1.0, 1.0]:
        _part(vest, _box(Vector3(pw * 0.30, 0.008, 0.008)),
            Vector3(side * pw * 0.345, 0.128, 0.150), glow,
            Vector3.ONE, Vector3(0, -side * 0.46, -side * 0.10))
    # admin / ID patch + velcro strips + LED line
    _part(vest, _box(Vector3(0.105, 0.052, 0.012)),
        Vector3(0, 0.072, 0.190), fabric)
    _part(vest, _box(Vector3(0.070, 0.010, 0.014)),
        Vector3(0, 0.072, 0.192), glow)
    for side in [-1.0, 1.0]:
        _part(vest, _box(Vector3(0.038, 0.030, 0.010)),
            Vector3(side * 0.082, 0.072, 0.184), accent,
            Vector3.ONE, Vector3(0, -side * 0.18, 0))
    # molle rows with stitch dividers (plate belly)
    for r in range(3):
        var ry := 0.012 - r * 0.036
        _part(vest, _box(Vector3(pw * 0.72, 0.019, 0.010)),
            Vector3(0, ry, 0.192), webbing)
        for dv in range(-2, 3):
            _part(vest, _box(Vector3(0.008, 0.023, 0.012)),
                Vector3(float(dv) * pw * 0.17, ry, 0.193), stitch)
    # mag pouches: oopar uthay, mag tips flap se bahar, stitch,
    # pull tab, LED tick -- gun ke neeche bhi parhe jate hain.
    # Child AR: Lv1 par do pouches; char7 (chaura torso, AN gap)
    # pouches aage + phailay hue taake gun/shirt ke peeche na chhupain.
    var pouch_xs: Array = [-0.058, 0.058] if vest_level == 1 \
        else [-0.104, 0.0, 0.104]
    var pouch_z := 0.014 if character == 7 else 0.0
    if character == 7 and vest_level > 1:
        pouch_xs = [-0.114, 0.0, 0.114]
    for x in pouch_xs:
        _part(vest, _sphere(16, 12), Vector3(x, -0.132, 0.192 + pouch_z),
            pouch_mat, Vector3(0.092, 0.158, 0.066))
        _part(vest, _box(Vector3(0.060, 0.052, 0.034)),
            Vector3(x, -0.058, 0.196 + pouch_z), accent,
            Vector3.ONE, Vector3(0.08, 0, 0))  # mag tip
        _part(vest, _box(Vector3(0.064, 0.009, 0.038)),
            Vector3(x, -0.034, 0.198 + pouch_z), webbing)  # baseplate
        _part(vest, _box(Vector3(0.096, 0.042, 0.068)),
            Vector3(x, -0.082, 0.194 + pouch_z), fabric, Vector3.ONE,
            Vector3(0.06, 0, 0))  # flap
        _part(vest, _box(Vector3(0.026, 0.052, 0.010)),
            Vector3(x, -0.112, 0.228 + pouch_z), webbing)  # pull tab
        _part(vest, _box(Vector3(0.030, 0.008, 0.012)),
            Vector3(x, -0.192, 0.220 + pouch_z), glow)
        for side in [-1.0, 1.0]:
            _part(vest, _box(Vector3(0.004, 0.110, 0.006)),
                Vector3(x + side * 0.038, -0.140, 0.222 + pouch_z),
                stitch)
    # comms pouch (right chest) + antenna + cable loop
    _part(vest, _sphere(14, 10), Vector3(pw * 0.40, 0.018, 0.150),
        pouch_mat, Vector3(0.062, 0.115, 0.058), Vector3(0, -0.40, 0))
    _part(vest, _cyl(0.0035, 0.150, 6), Vector3(pw * 0.44, 0.135, 0.138),
        fabric, Vector3.ONE, Vector3(0, 0, -0.10))
    var cable := TorusMesh.new()
    cable.inner_radius = 0.026
    cable.outer_radius = 0.031
    cable.rings = 16
    cable.ring_segments = 6
    _part(vest, cable, Vector3(pw * 0.36, 0.088, 0.168), fabric,
        Vector3.ONE, Vector3(0.3, -0.4, 0))
    # side cummerbund: elastic segments + side plate + side pouch
    for side in [-1.0, 1.0]:
        _part(vest, _sphere(18, 12),
            Vector3(side * (pw * 0.5 + 0.006), -0.058, 0.045), plate,
            Vector3(0.052, 0.205, 0.235))
        for r in range(3):
            _part(vest, _box(Vector3(0.012, 0.017, 0.195)),
                Vector3(side * (pw * 0.5 + 0.030), 0.002 - r * 0.044,
                    0.045), webbing)
        _part(vest, _sphere(14, 10),
            Vector3(side * (pw * 0.5 + 0.024), -0.168, 0.078),
            pouch_mat, Vector3(0.056, 0.122, 0.104))
        _part(vest, _box(Vector3(0.010, 0.009, 0.070)),
            Vector3(side * (pw * 0.5 + 0.052), -0.132, 0.078), glow)
        # padded shoulder strap: teen segments + buckle (slab nahi)
        for seg in range(3):
            _part(vest, _box(Vector3(0.062, 0.017, 0.052)),
                Vector3(side * 0.128, 0.166 - seg * 0.010,
                    0.108 - seg * 0.052), fabric,
                Vector3.ONE, Vector3(0.22 + seg * 0.10, 0, side * 0.04))
        _part(vest, _box(Vector3(0.046, 0.036, 0.016)),
            Vector3(side * 0.128, 0.128, 0.142), accent)
        _part(vest, _box(Vector3(0.028, 0.008, 0.018)),
            Vector3(side * 0.128, 0.128, 0.144), glow)
    # waist belt + buckle pouches ke neeche
    _part(vest, _box(Vector3(pw * 0.84, 0.034, 0.016)),
        Vector3(0, -0.238, 0.168), fabric)
    _part(vest, _box(Vector3(0.052, 0.040, 0.020)),
        Vector3(0, -0.238, 0.172), accent)
    _part(vest, _box(Vector3(0.030, 0.009, 0.022)),
        Vector3(0, -0.238, 0.174), glow)
    # drag handle + chem light
    _part(vest, _box(Vector3(0.090, 0.018, 0.014)),
        Vector3(0, 0.152, 0.160), webbing)
    var chem := _mat(led, 0.3)
    chem.emission_enabled = true
    chem.emission = led
    chem.emission_energy_multiplier = 0.8
    _part(vest, _cyl(0.007, 0.072, 8), Vector3(-pw * 0.40, 0.036, 0.178),
        chem, Vector3.ONE, Vector3(0, 0, 0.30))
    # child BJ vest polish (level logic untouched, Lv2 faisla pending):
    # plate rim segments, admin stitch border, pouch flap stitch,
    # cummerbund buckle, belt keepers, shoulder-pad stitch lines
    for side in [-1.0, 1.0]:
        _part(vest, _box(Vector3(0.008, 0.300, 0.008)),
            Vector3(side * pw * 0.385, -0.048, 0.172), accent,
            Vector3.ONE, Vector3(0, -side * 0.46, side * 0.05))
        _part(vest, _box(Vector3(0.040, 0.052, 0.018)),
            Vector3(side * (pw * 0.5 + 0.034), -0.058, 0.120), accent,
            Vector3.ONE, Vector3(0, -side * 0.5, 0))  # cummerbund buckle
        _part(vest, _box(Vector3(0.020, 0.044, 0.020)),
            Vector3(side * pw * 0.30, -0.238, 0.170), webbing)  # keeper
        for seg in range(3):
            _part(vest, _box(Vector3(0.054, 0.004, 0.006)),
                Vector3(side * 0.128, 0.176 - seg * 0.010,
                    0.118 - seg * 0.052), webbing,
                Vector3.ONE, Vector3(0.22 + seg * 0.10, 0, side * 0.04))
    for bx in [-0.046, 0.046]:
        _part(vest, _box(Vector3(0.004, 0.046, 0.004)),
            Vector3(bx, 0.072, 0.197), stitch)  # admin patch stitch
    for x in pouch_xs:
        _part(vest, _box(Vector3(0.082, 0.004, 0.004)),
            Vector3(x, -0.066, 0.230 + pouch_z), webbing)  # flap stitch
        for rib in range(3):
            _part(vest, _box(Vector3(0.056, 0.004, 0.006)),
                Vector3(x, -0.040 + rib * 0.007, 0.218 + pouch_z),
                webbing)  # mag baseplate ribs
    # child BN vest polish: plate top piping + pouch drain grommets
    for seg in range(5):
        _part(vest, _box(Vector3(pw * 0.16, 0.006, 0.006)),
            Vector3((seg - 2) * pw * 0.17, 0.104, 0.190 - abs(seg - 2) * 0.010),
            accent, Vector3.ONE, Vector3(0, (seg - 2) * -0.22, 0))
    for x in pouch_xs:
        _part(vest, _cyl(0.006, 0.006, 10),
            Vector3(x, -0.118, 0.222 + pouch_z), accent,
            Vector3.ONE, Vector3(PI / 2.0, 0, 0))  # drain grommet
    # child BR vest polish (level logic untouched): bottom piping,
    # pouch pull tabs
    for seg in range(5):
        _part(vest, _box(Vector3(pw * 0.16, 0.005, 0.005)),
            Vector3((seg - 2) * pw * 0.17, -0.150,
                0.186 - abs(seg - 2) * 0.010), accent,
            Vector3.ONE, Vector3(0, (seg - 2) * -0.22, 0))
    for x in pouch_xs:
        _part(vest, _box(Vector3(0.010, 0.030, 0.005)),
            Vector3(x, -0.082, 0.234 + pouch_z), webbing,
            Vector3.ONE, Vector3(0.18, 0, 0))  # pouch pull tab
    if vest_level >= 3:
        # gardan guard + groin flap: Lv3 silhouette alag parhta hai
        _part(vest, _sphere(18, 10), Vector3(0, 0.178, 0.118), plate,
            Vector3(pw * 0.52, 0.075, 0.058), Vector3(-0.35, 0, 0))
        _part(vest, _box(Vector3(pw * 0.40, 0.008, 0.008)),
            Vector3(0, 0.196, 0.140), glow, Vector3.ONE,
            Vector3(-0.35, 0, 0))
        _part(vest, _sphere(16, 10), Vector3(0, -0.292, 0.150),
            pouch_mat, Vector3(pw * 0.46, 0.115, 0.052),
            Vector3(0.22, 0, 0))
        _part(vest, _box(Vector3(0.034, 0.008, 0.010)),
            Vector3(0, -0.322, 0.176), glow, Vector3.ONE,
            Vector3(0.22, 0, 0))

static func _attach_cosmetics(skel: Skeleton3D, head: Node3D,
        lk: Dictionary, cloth_n: Texture2D, backpack_color: Color,
        holders: Dictionary) -> void:
    var helm_style := String(lk.get("helmet_style", "none"))
    # legacy styles map onto level shapes: dome=Lv2, visor=Lv3
    var helm_level: int = {"helm1": 1, "helm2": 2, "helm3": 3,
        "dome": 2, "visor": 3}.get(helm_style, 0)
    if helm_level > 0 or helm_style in ["cap", "boonie"]:
        var hc: Color = lk.get("helmet_color", Color(0, 0, 0, 0))
        if hc.a <= 0.0:
            hc = Color(0.42, 0.46, 0.40)
        var hfin := String(lk.get("helmet_finish", "factory"))
        var hm := _gear_mat(hfin, "main", hc.darkened(0.22), cloth_n)
        var ha := _gear_mat(hfin, "accent", hc.darkened(0.30), cloth_n)
        var hd := _gear_mat(hfin, "dark", Color(0.13, 0.14, 0.13), cloth_n)
        # v4.0 (Omer): realistic PUBG helmet shapes — rounded shells,
        # bands, rails, straps; boxy plates khatam.
        if helm_level == 1:
            # Lv1 open steel pot: shallow dome, rolled brim, chin strap
            _part(head, _sphere(24, 16), Vector3(0, 0.208, 0.002), hm,
                Vector3(0.258, 0.180, 0.270))
            var brim1 := TorusMesh.new()
            brim1.inner_radius = 0.118
            brim1.outer_radius = 0.148
            brim1.rings = 28
            brim1.ring_segments = 10
            _part(head, brim1, Vector3(0, 0.166, 0.004), ha,
                Vector3(1.0, 0.35, 1.06))
            _part(head, _sphere(16, 10), Vector3(0, 0.168, 0.140), ha,
                Vector3(0.150, 0.018, 0.070))  # front peak
            for side in [-1.0, 1.0]:
                _part(head, _box(Vector3(0.014, 0.110, 0.020)),
                    Vector3(side * 0.104, 0.100, 0.010), hd,
                    Vector3.ONE, Vector3(0, 0, side * 0.08))  # chin strap
                _part(head, _sphere(10, 8), Vector3(side * 0.122, 0.180, 0.030),
                    hd, Vector3(0.018, 0.018, 0.018))  # rivet
                _part(head, _sphere(10, 8), Vector3(side * 0.118, 0.180, -0.055),
                    hd, Vector3(0.016, 0.016, 0.016))  # AJ rear rivet
            # child AJ Lv1: chin cup + liner band + front stamp plate
            _part(head, _sphere(14, 10), Vector3(0, 0.038, 0.085), hd,
                Vector3(0.075, 0.038, 0.045))
            _part(head, _box(Vector3(0.052, 0.020, 0.008)),
                Vector3(0, 0.196, 0.132), ha, Vector3.ONE,
                Vector3(0.42, 0, 0))
            # child BJ Lv1: dome seam, liner band, strap buckles
            for seg in range(3):
                _part(head, _box(Vector3(0.012, 0.008, 0.075)),
                    Vector3(0, 0.292 - abs(seg - 1) * 0.018,
                        -0.070 + seg * 0.070), ha,
                    Vector3.ONE, Vector3((seg - 1) * 0.55, 0, 0))
            var liner1 := TorusMesh.new()
            liner1.inner_radius = 0.112
            liner1.outer_radius = 0.128
            liner1.rings = 26
            liner1.ring_segments = 8
            _part(head, liner1, Vector3(0, 0.150, 0.004), hd,
                Vector3(1.0, 0.42, 1.06))
            for side in [-1.0, 1.0]:
                _part(head, _box(Vector3(0.020, 0.030, 0.026)),
                    Vector3(side * 0.104, 0.062, 0.018), ha,
                    Vector3.ONE, Vector3(0, 0, side * 0.08))
                _part(head, _sphere(8, 6),
                    Vector3(side * 0.018, 0.200, 0.134), hd,
                    Vector3(0.010, 0.010, 0.010))  # BN stamp screw
            var brim_edge := TorusMesh.new()  # BN rolled brim edge
            brim_edge.inner_radius = 0.140
            brim_edge.outer_radius = 0.150
            brim_edge.rings = 28
            brim_edge.ring_segments = 8
            _part(head, brim_edge, Vector3(0, 0.162, 0.004), hd,
                Vector3(1.0, 0.30, 1.06))
        elif helm_level == 2:
            # Lv2 ballistic: deep rounded dome, band, ear covers, rails
            _part(head, _sphere(26, 18), Vector3(0, 0.196, 0.004), hm,
                Vector3(0.272, 0.216, 0.284))
            var band2 := CylinderMesh.new()
            band2.top_radius = 0.140
            band2.bottom_radius = 0.146
            band2.height = 0.034
            band2.radial_segments = 28
            _part(head, band2, Vector3(0, 0.158, 0.006), ha,
                Vector3(1.0, 1.0, 1.05))
            _part(head, _box(Vector3(0.050, 0.040, 0.030)),
                Vector3(0, 0.222, 0.126), hd, Vector3.ONE,
                Vector3(0.3, 0, 0))  # NVG mount
            _part(head, _box(Vector3(0.020, 0.014, 0.012)),
                Vector3(0, 0.238, 0.132), ha)  # NVG shoe
            for side in [-1.0, 1.0]:
                _part(head, _sphere(16, 12), Vector3(side * 0.108, 0.108, 0.004),
                    hm, Vector3(0.045, 0.115, 0.125))  # rounded ear cover
                _part(head, _box(Vector3(0.018, 0.026, 0.150)),
                    Vector3(side * 0.120, 0.178, 0.006), hd,
                    Vector3.ONE, Vector3(0.06, 0, side * 0.08))  # rail
                for ri in range(4):  # rail slots
                    _part(head, _box(Vector3(0.006, 0.028, 0.012)),
                        Vector3(side * 0.130, 0.178, -0.048 + ri * 0.032), ha)
                _part(head, _box(Vector3(0.014, 0.100, 0.018)),
                    Vector3(side * 0.096, 0.062, 0.052), hd,
                    Vector3.ONE, Vector3(0.15, 0, side * 0.10))  # strap
            _part(head, _sphere(16, 12), Vector3(0, 0.172, -0.128), ha,
                Vector3(0.150, 0.075, 0.045))  # rear counterweight pouch
            # child AJ Lv2: velcro patch panel, ear-cover vents,
            # chin buckle, bungee cords over the dome
            _part(head, _box(Vector3(0.085, 0.045, 0.010)),
                Vector3(0, 0.238, -0.105), hd, Vector3.ONE,
                Vector3(-0.55, 0, 0))
            for side in [-1.0, 1.0]:
                for vi in range(3):
                    _part(head, _box(Vector3(0.008, 0.010, 0.055)),
                        Vector3(side * 0.130, 0.085 + vi * 0.022, 0.004),
                        hd)
                _part(head, _box(Vector3(0.010, 0.012, 0.150)),
                    Vector3(side * 0.055, 0.292, 0.0), hd,
                    Vector3.ONE, Vector3(0, 0, side * 0.10))
            _part(head, _box(Vector3(0.040, 0.026, 0.018)),
                Vector3(0.055, 0.045, 0.075), hd, Vector3.ONE,
                Vector3(0.2, -0.4, 0))  # chin buckle
            # child BJ Lv2: top velcro panel, rail end caps, ear rim,
            # NVG screws, rear pouch flap + strap, chin pad
            _part(head, _box(Vector3(0.070, 0.008, 0.110)),
                Vector3(0, 0.287, -0.010), hd, Vector3.ONE,
                Vector3(0.06, 0, 0))
            for side in [-1.0, 1.0]:
                for ez in [-0.072, 0.084]:
                    _part(head, _box(Vector3(0.022, 0.032, 0.014)),
                        Vector3(side * 0.120, 0.178, ez), ha,
                        Vector3.ONE, Vector3(0.06, 0, side * 0.08))
                _part(head, _box(Vector3(0.008, 0.100, 0.010)),
                    Vector3(side * 0.132, 0.108, 0.058), hd)
                _part(head, _sphere(8, 6),
                    Vector3(side * 0.020, 0.230, 0.140), ha,
                    Vector3(0.012, 0.012, 0.012))  # NVG screw
            _part(head, _box(Vector3(0.120, 0.040, 0.012)),
                Vector3(0, 0.196, -0.148), hd, Vector3.ONE,
                Vector3(-0.30, 0, 0))  # rear pouch flap
            _part(head, _box(Vector3(0.030, 0.070, 0.010)),
                Vector3(0, 0.160, -0.154), ha, Vector3.ONE,
                Vector3(-0.15, 0, 0))  # pouch strap
            _part(head, _sphere(14, 10), Vector3(0, 0.030, 0.082), hd,
                Vector3(0.080, 0.040, 0.048))  # chin pad
            # child BN Lv2: band stitch segments + rail screw dots
            for seg in range(7):
                var ba := (seg - 3) * 0.42
                _part(head, _box(Vector3(0.020, 0.004, 0.004)),
                    Vector3(sin(ba) * 0.144, 0.146, 0.006 + cos(ba) * 0.150),
                    ha, Vector3.ONE, Vector3(0, ba, 0))
            for side in [-1.0, 1.0]:
                for rz in [-0.040, 0.052]:
                    _part(head, _sphere(8, 6),
                        Vector3(side * 0.131, 0.190, rz), ha,
                        Vector3(0.010, 0.010, 0.010))  # rail screw
            # child BR Lv2: band lower edge strip (segments, curve follow)
            for seg in range(7):
                var ea := (seg - 3) * 0.42
                _part(head, _box(Vector3(0.052, 0.006, 0.006)),
                    Vector3(sin(ea) * 0.145, 0.140,
                        0.006 + cos(ea) * 0.151), hd,
                    Vector3.ONE, Vector3(0, ea, 0))
        elif helm_level == 3:
            # Lv3 fortress (Spetsnaz read): big shell, brow band, dark
            # visor slit, curved jaw guard (no chin block), rails
            _part(head, _sphere(28, 20), Vector3(0, 0.200, 0.002), hm,
                Vector3(0.288, 0.230, 0.298))
            var band3 := CylinderMesh.new()
            band3.top_radius = 0.148
            band3.bottom_radius = 0.154
            band3.height = 0.040
            band3.radial_segments = 30
            _part(head, band3, Vector3(0, 0.154, 0.006), ha,
                Vector3(1.0, 1.0, 1.05))
            _part(head, _sphere(20, 12), Vector3(0, 0.190, 0.116), hm,
                Vector3(0.205, 0.055, 0.065))  # rounded brow plate
            _part(head, _box(Vector3(0.150, 0.020, 0.016)),
                Vector3(0, 0.160, 0.140), hd)  # visor slit
            _part(head, _box(Vector3(0.054, 0.044, 0.032)),
                Vector3(0, 0.240, 0.120), hd, Vector3.ONE,
                Vector3(0.3, 0, 0))  # NVG mount
            for side in [-1.0, 1.0]:
                _part(head, _sphere(18, 14), Vector3(side * 0.112, 0.098, 0.010),
                    hm, Vector3(0.052, 0.135, 0.135))  # cheek shell
                _part(head, _box(Vector3(0.018, 0.030, 0.160)),
                    Vector3(side * 0.128, 0.188, 0.002), hd,
                    Vector3.ONE, Vector3(0.06, 0, side * 0.08))  # rail
                for ri in range(4):
                    _part(head, _box(Vector3(0.006, 0.032, 0.012)),
                        Vector3(side * 0.138, 0.188, -0.052 + ri * 0.034), ha)
                # curved jaw guard segments wrapping to the chin
                _part(head, _sphere(14, 10), Vector3(side * 0.080, 0.042, 0.088),
                    hm, Vector3(0.075, 0.078, 0.040),
                    Vector3(0.10, -side * 0.45, 0))
            _part(head, _sphere(16, 12), Vector3(0, 0.034, 0.100), hm,
                Vector3(0.108, 0.058, 0.040))  # rounded chin guard
            _part(head, _sphere(16, 12), Vector3(0, 0.150, -0.136), ha,
                Vector3(0.165, 0.085, 0.050))  # rear pouch
            # child AJ Lv3: tinted visor glass, jaw vents, brow screws,
            # side lamp + rear ID patch
            var visor := _mat(Color(0.10, 0.22, 0.28), 0.10, null, 1.0, 0.55)
            _part(head, _box(Vector3(0.138, 0.015, 0.006)),
                Vector3(0, 0.160, 0.149), visor)
            for side in [-1.0, 1.0]:
                for vi in range(3):
                    _part(head, _box(Vector3(0.030, 0.008, 0.008)),
                        Vector3(side * 0.068, 0.052 + vi * 0.018, 0.118),
                        hd, Vector3.ONE, Vector3(0, -side * 0.35, 0))
                _part(head, _sphere(8, 6),
                    Vector3(side * 0.085, 0.205, 0.118), hd,
                    Vector3(0.014, 0.014, 0.014))  # brow screw
            _part(head, _box(Vector3(0.030, 0.024, 0.040)),
                Vector3(0.142, 0.185, 0.055), hd)  # side lamp body
            _part(head, _box(Vector3(0.020, 0.016, 0.006)),
                Vector3(0.142, 0.185, 0.078),
                _mat(Color(0.95, 0.88, 0.62), 0.25))
            _part(head, _box(Vector3(0.070, 0.038, 0.008)),
                Vector3(0, 0.205, -0.148), hd, Vector3.ONE,
                Vector3(-0.35, 0, 0))  # rear ID patch
            # child BJ Lv3: visor frame rim, jaw vent frames, top panel,
            # rear pouch flap, lamp switch
            _part(head, _box(Vector3(0.156, 0.006, 0.008)),
                Vector3(0, 0.172, 0.148), hd)
            _part(head, _box(Vector3(0.156, 0.006, 0.008)),
                Vector3(0, 0.148, 0.148), hd)
            for side in [-1.0, 1.0]:
                _part(head, _box(Vector3(0.006, 0.030, 0.008)),
                    Vector3(side * 0.078, 0.160, 0.148), hd)
                _part(head, _box(Vector3(0.042, 0.052, 0.008)),
                    Vector3(side * 0.068, 0.070, 0.112), ha,
                    Vector3.ONE, Vector3(0, -side * 0.35, 0))
            _part(head, _box(Vector3(0.080, 0.008, 0.120)),
                Vector3(0, 0.297, -0.010), hd, Vector3.ONE,
                Vector3(0.06, 0, 0))  # top velcro panel
            _part(head, _box(Vector3(0.130, 0.042, 0.012)),
                Vector3(0, 0.178, -0.158), hd, Vector3.ONE,
                Vector3(-0.30, 0, 0))  # rear pouch flap
            _part(head, _box(Vector3(0.012, 0.010, 0.020)),
                Vector3(0.158, 0.185, 0.055), ha)  # lamp switch
            # child BN Lv3: brow edge strip + chin-guard vent slots
            _part(head, _box(Vector3(0.170, 0.006, 0.010)),
                Vector3(0, 0.214, 0.132), hd, Vector3.ONE,
                Vector3(0.35, 0, 0))
            for vi in range(3):
                _part(head, _box(Vector3(0.040, 0.006, 0.006)),
                    Vector3(0, 0.020 + vi * 0.016, 0.122), hd)
            # child BR Lv3: jaw-guard side vent slots + brow screws
            for side in [-1.0, 1.0]:
                for vi in range(2):
                    _part(head, _box(Vector3(0.006, 0.006, 0.044)),
                        Vector3(side * 0.128, 0.036 + vi * 0.020, 0.062),
                        hd, Vector3.ONE, Vector3(0, side * 0.35, 0))
                _part(head, _sphere(8, 6),
                    Vector3(side * 0.072, 0.218, 0.128), ha,
                    Vector3(0.010, 0.010, 0.010))  # brow screw
        else:  # cap / boonie helmet items read as a soft cap
            _part(head, _sphere(20, 14), Vector3(0, 0.205, 0.0), hm,
                Vector3(0.250, 0.142, 0.260))
            var bw := 0.20 if helm_style == "boonie" else 0.155
            _part(head, _box(Vector3(bw, 0.014, 0.115)),
                Vector3(0, 0.172, 0.155), hm, Vector3.ONE, Vector3(0.16, 0, 0))
    elif String(lk.get("cap_style", "none")) != "none":
        var cc: Color = lk.get("cap_color", Color.GRAY)
        var cm := _mat(cc, 0.94, null, 2.4, 0.0, cloth_n, 0.6)
        _part(head, _sphere(20, 14), Vector3(0, 0.208, 0.0), cm,
            Vector3(0.252, 0.144, 0.262))
        _part(head, _box(Vector3(0.155, 0.014, 0.120)),
            Vector3(0, 0.174, 0.158), cm, Vector3.ONE, Vector3(0.16, 0, 0))
        _part(head, _box(Vector3(0.155, 0.030, 0.012)),
            Vector3(0, 0.185, -0.118), cm)
    if String(lk.get("mask_style", "none")) != "none":
        var mc: Color = lk.get("mask_color", Color.GRAY)
        var mm := _mat(mc, 0.92, null, 2.4, 0.0, cloth_n, 0.6)
        for i in range(-1, 2):
            var ang := float(i) * 0.55
            _part(head, _box(Vector3(0.075, 0.095, 0.014)),
                Vector3(sin(ang) * 0.108, 0.028, 0.038 + cos(ang) * 0.098),
                mm, Vector3.ONE, Vector3(0.10, -ang, 0))
        _part(head, _box(Vector3(0.012, 0.030, 0.150)),
            Vector3(0.098, 0.055, 0.010), mm)
        _part(head, _box(Vector3(0.012, 0.030, 0.150)),
            Vector3(-0.098, 0.055, 0.010), mm)
    var pack_style := String(lk.get("backpack_style", "none"))
    # legacy styles map onto level shapes
    var pack_level: int = {"bag1": 1, "bag2": 2, "bag3": 3, "box": 2,
        "trek": 3, "assault": 3, "carbon": 2, "neon": 3}.get(pack_style, 0)
    if pack_level > 0:
        # FINAL design A (Omer 12 Dec): CYBER-CARBON RIG — black carbon
        # shell, cyan LED lines, SYS ONLINE panel, molle front, side
        # pouch, straps. Lv1/2/3 same family, size/detail ladder;
        # skins are cyan-family LED variants (cyan / ice / teal).
        var pfin := String(lk.get("backpack_finish", "factory"))
        var led: Color = {"cyber_ice": Color(0.45, 0.85, 1.0),
            "cyber_teal": Color(0.0, 0.90, 0.62)}.get(pfin,
            Color(0.0, 0.75, 1.0))
        if pack_style == "neon":
            led = Color(0.0, 0.90, 0.62)
        var pack := _attach(skel, "mixamorig_Spine2", "GearBackpack")
        pack.position = Vector3(0, -16.0, -15.0)  # cm in attachment space
        holders["pack"] = pack
        _cyber_pack(pack, pack_level, led)
    # child AR: vest alag inventory item -- bag ke baghair bhi aata
    # hai, vest_none par bag ke saath bhi nahi. "auto" purana usool
    # (sirf bag ke saath) un looks ke liye jo item se nahi aaye.
    var vest_style := String(lk.get("vest_style", "auto"))
    if vest_style in ["vest1", "vest2", "vest3"] \
            or (vest_style == "auto" and pack_level > 0):
        var vled: Color = {"cyber_ice": Color(0.45, 0.85, 1.0),
            "cyber_teal": Color(0.0, 0.90, 0.62)}.get(
            String(lk.get("backpack_finish", "factory")),
            Color(0.0, 0.75, 1.0))
        _vest_carrier(skel, lk, vled, cloth_n, holders)
    if String(lk.get("gloves_style", "none")) != "none":
        var gc: Color = lk.get("gloves_color", Color.GRAY)
        var gm := _mat(gc, 0.85, null, 2.0, 0.0, cloth_n, 0.4)
        for bone_name in ["mixamorig_RightHand", "mixamorig_LeftHand"]:
            if skel.find_bone(bone_name) < 0:
                continue
            var holder := _attach(skel, bone_name,
                "GearGlove" + bone_name.right(4))
            _part(holder, _sphere(14, 10), Vector3.ZERO, gm,
                Vector3(0.105, 0.065, 0.125))

static func _attach_gear(inst: Node, camo: Texture2D, accent: Color,
        backpack_color: Color, lk := {}) -> Dictionary:
    var character := int(lk.get("character", 1))
    var helm_style := String(lk.get("helmet_style", "none"))
    if character >= 1 and character <= 9 and helm_style == "none":
        helm_style = "cap" if character == 3 else "bare"  # sheet look
    var skel: Skeleton3D = null
    var stack: Array = [inst]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is Skeleton3D:
            skel = n
            break
        for c in n.get_children():
            stack.append(c)
    if skel == null or skel.find_bone("mixamorig_Head") < 0:
        return {}
    var gear := {"skel": skel, "sway": [], "eyelids": []}
    var cloth_n := _tex("res://assets/textures/cloth_folds_normal.png")
    var skin_n := _tex("res://assets/textures/skin_normal.png")
    var skin_tex := _tex("res://assets/textures/skin.jpg")
    # --- eyes on Head bone (holder +z = forward, +y = up). Beard, hair,
    # moustache, nose, brows and ears are baked Blender geometry (v0.6).
    # v2.6 per-character eyes/lids from the sheets: iris colour, female
    # lashes + slightly larger eyes, lid tone matching painted skin
    var iris_col: Color = {1: Color(0.30, 0.19, 0.11), 2: Color(0.20, 0.13, 0.08),
        3: Color(0.34, 0.22, 0.14), 4: Color(0.40, 0.27, 0.16)}.get(
        character, Color(0.38, 0.23, 0.12))
    var lid_col: Color = {1: Color(0.84, 0.68, 0.56), 2: Color(0.78, 0.60, 0.48),
        3: Color(0.88, 0.72, 0.62), 4: Color(0.87, 0.70, 0.59),
        6: Color(0.62, 0.52, 0.46), 7: Color(0.58, 0.48, 0.42),
        8: Color(0.68, 0.58, 0.51), 9: Color(0.63, 0.53, 0.47)}.get(
        character, Color(0.86, 0.70, 0.57))  # v5.4k sheet4 lid tones desaturated
    var eye_w := 0.034 if character == 3 else 0.032
    var eye_h := 0.026 if character == 3 else 0.024
    var skin_shadow := _mat(lid_col, 0.62, skin_tex, 1.0, 0.0, skin_n, 0.5)
    var head := _attach(skel, "mixamorig_Head", "GearBeard")
    # v2.8: characters have baked hm08 eyeballs in real sockets — the old
    # runtime eye stack sat on the cheeks, so only the blinking lid (and
    # char3 lash) is kept, repositioned to the hm08 socket (eye centre
    # ~x+-0.037 y0.131 z0.113 in holder metres). Soldier keeps full stack.
    var mh := character >= 1 and character <= 9
    # HJ blink verify: lid x baked eye centre se (gate deform ke baad
    # 6:0.034 8:0.043, Char5 widen ke baad 0.041) -- shared 0.037
    # Char5/8 par 4-6mm off-centre tha
    var eye_x: float = {1: 0.032, 2: 0.034, 3: 0.032, 4: 0.031,
        5: 0.040, 6: 0.034, 7: 0.042, 8: 0.040, 9: 0.037}.get(  # HQ blink eye set
        character, 0.037)
    # HI measured baked-eye centre vs Head bone bind (holder m,
    # logs/hi-measure4.log): Char5 eye y0.047 (shared 0.112 sat the
    # blink lid 71mm above the eye = pale slit crescents on the bob),
    # Char7 face proud z0.202 (lid buried in forehead). Per-char now.
    # HJ: Char5 face-shear fix ke baad eye z 0.116->0.106, Char7
    # shelf pullback ke baad 0.202->0.162 (logs/hj-measure-final);
    # 6/8/9 gate eye_dy/dz bhi shamil (6:-2/-6mm, 8:+6.5/+3.2mm);
    # HJ blink shot: lid z (eye_z+11.5mm) pupil front se peeche tha
    # 6/8/9 par (band aankh phir bhi dikhti thi) -- eye_z pupil-front
    # naap par (6:0.119 8:0.133 9:0.122 local)
    # HK: Char5 upper-head lift +55mm GLB mein (eye cen bind
    # 1.765->1.820, baqi chars ~1.830) -- blink eye_y 0.047->0.102
    var eye_y: float = {1: 0.131, 2: 0.129, 3: 0.128, 4: 0.130,
        5: 0.102, 6: 0.110, 7: 0.121, 8: 0.1165, 9: 0.112}.get(  # HQ blink eye_y
        character, 0.128)
    # HK2: Char7 eye stack GLB sink dz-8mm, blink eye_z bhi -8mm
    # HN: Char5 eye stack GLB dz+8mm net (face plane se peeche tha),
    # Char7 dz+3mm -- blink lid z bhi utna hi aage
    var eye_z: float = {1: 0.099, 2: 0.108, 3: 0.108, 4: 0.106,
        5: 0.115, 6: 0.108, 7: 0.157, 8: 0.120, 9: 0.111}.get(  # HQ blink eye_z
        character, 0.1215)
    for side in [-1.0, 1.0]:
        if not mh:
            # eye: smaller + inset into the sculpted socket (was googly in v0.5)
            _part(head, _sphere(), Vector3(side * eye_x, eye_y, eye_z),
                _mat(Color(0.90, 0.87, 0.82), 0.16), Vector3(eye_w, eye_h, 0.018))  # v1.8 eye spec
            _part(head, _sphere(), Vector3(side * eye_x, eye_y, eye_z + 0.010),
                _mat(iris_col, 0.12), Vector3(0.0155, 0.0155, 0.009))  # v1.8 iris reads at lobby distance
            _part(head, _sphere(), Vector3(side * eye_x, eye_y, eye_z + 0.015),
                _mat(Color(0.02, 0.015, 0.015), 0.12), Vector3(0.008, 0.008, 0.005))
            var hl := _mat(Color(1, 1, 1), 0.1)
            hl.emission_enabled = true
            hl.emission = Color(1, 1, 1)
            hl.emission_energy_multiplier = 0.85
            _part(head, _sphere(), Vector3(side * (eye_x - 0.004), eye_y + 0.005, eye_z + 0.0175), hl,
                Vector3(0.004, 0.004, 0.0025))
        # v3.6: baked GLB upper/lower lid shells + lash strip carry the
        # static eye read; runtime keeps ONLY the blinking almond shell
        # (sphere lids/lash/under-eye bands removed — they were the
        # pale stripe + paint-line look). Soldier keeps sphere lid.
        var lid: MeshInstance3D
        if mh:
            var lid_mat := skin_shadow.duplicate() as StandardMaterial3D
            lid_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
            lid_mat.albedo_texture = null
            # v5.4k THE orange crescent: this runtime blink shell
            # (default lid_col x warm multiplier = orange-brown) sat
            # proud over chars6-9 baked lids as a smooth cap; every
            # builder/material fix missed it. Sheet4: desaturated
            # shadow tone, shell tucked up/thinner when open so it
            # only reads during the blink sweep.
            # HK lid width baked eye xw naap par (logs/hk-measure2:
            # 1:25 5:29 6:36 7:29 8:18 9:34mm, clamp 24-30) --
            # shared 27/28mm disc eye se chauda tha; depth kam
            var lid_w: float = {1: 0.022, 2: 0.026, 3: 0.026, 4: 0.026,  # HP almond eye25 se patla
                5: 0.031, 6: 0.030, 7: 0.029, 8: 0.024, 9: 0.030}.get(
                character, 0.027)  # HN lid eye xw par: 1:25->24 almond, 5:31, 8:24
            # HK measured lid tone (logs/hk-measure3): face texture
            # mean x material albedo x0.92 -- purana lid Char5 par
            # grey/desaturated tha (face .757/.414/.244 vs lid
            # .516/.406/.319). Smooth shell specular bhi calm.
            lid_mat.roughness = 0.88
            lid_mat.metallic_specular = 0.05
            # HN char1 tone measured face tex mean x albedo
            # 0.736/0.528/0.402 (logs/hn-measure2) ka 0.82x
            var lid_tone: Color = {1: Color(0.46, 0.31, 0.22),  # HP pale almond tone gehra
                5: Color(0.696, 0.381, 0.224),
                6: Color(0.473, 0.317, 0.221),
                7: Color(0.409, 0.269, 0.190),
                8: Color(0.552, 0.411, 0.303),
                9: Color(0.521, 0.358, 0.251)}.get(character, Color(0, 0, 0, 0))
            if lid_tone.a > 0.0:
                lid_mat.albedo_color = lid_tone
            if character >= 5:
                if lid_tone.a <= 0.0:
                    lid_mat.albedo_color = Color(lid_col.r * 0.60,
                        lid_col.g * 0.58, lid_col.b * 0.56)  # v5.7 blink cap was dark eye lobe (v5.4k .47 too dark)
                lid = _part(head, _lid_shell_mesh(),
                    Vector3(side * eye_x, eye_y + 0.0155, eye_z + 0.0115),
                    lid_mat, Vector3(lid_w, 0.0052, 0.0075))
            else:
                if lid_tone.a <= 0.0:
                    lid_mat.albedo_color = Color(lid_col.r * 0.72, lid_col.g * 0.56,
                        lid_col.b * 0.45)  # v3.7 warm blink tone (was grey)
                # HL droopy lid root (logs/hl-measure): chars1-4 open
                # rim eye_y+11.5-1.1*6.0=+5.1mm, eye top +10mm --
                # band shell iris ka oopar aadha hissa dhakta tha
                # (pale droopy). Ab chars5-9 jaisa: rim +9.5mm.
                # HN pale almond: shell patli (depth7.5->6.0,
                # open_h5.2->4.6 rim +9.9mm), band disc kam
                # HP char1 almond: shell aur patli/oonchi (2-4 wahi)
                var lid_h := 0.0042 if character == 1 else 0.0046
                var lid_d := 0.0050 if character == 1 else 0.0060
                var lid_y := 0.0155 if character == 1 else 0.0150
                lid = _part(head, _lid_shell_mesh(),
                    Vector3(side * eye_x, eye_y + lid_y, eye_z + 0.0115),
                    lid_mat, Vector3(lid_w, lid_h, lid_d))
        else:
            lid = _part(head, _sphere(),
                Vector3(side * eye_x, eye_y + 0.0080, eye_z + 0.012),
                skin_shadow, Vector3(0.036, 0.0085, 0.016))
        lid.set_meta("perf_keep", true)  # blinking: stays its own mesh
        lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        lid.visibility_range_end = 11.0  # v2.1 blink unreadable past 11 m
        # HL: chars1-4 lid pos +3.5mm oopar, closed sweep bhi
        # bara (21.5mm + 3.5mm drop) taake band aankh poori dhake
        gear["eyelids"].append([lid, lid.position, lid.scale,
            (0.0215 if character <= 4 else 0.0185) if mh else 0.023,
            (0.0035 if character <= 4 else 0.002) if mh else 0.008])
        # helmet chin strap, outside the baked beard (dome/visor only)
        if helm_style in ["dome", "visor", "helm2", "helm3"]:
            _part(head, _box(Vector3(0.014, 0.125, 0.030)),
                Vector3(side * 0.105, 0.058, 0.060),
                _mat(Color(0.14, 0.15, 0.13), 0.88, null, 2.0, 0.0, cloth_n, 0.4),
                Vector3.ONE, Vector3(0.10, 0, side * 0.05))
    # v1.1 beard shape: darker tapered cheek/jaw wedges over the baked
    # beard so it reads as a shaped beard with a jaw line, not a blob;
    # sideburn strips connect beard to helmet edge.
    if character == 0 and String(lk.get("beard_style", "full")) != "clean":
        # v2.6: char2 beard shape is Blender clumps; runtime wedges were
        # boxy cheek slabs, kept only for the legacy soldier look
        var beard_mat := _mat(Color(0.68, 0.55, 0.45), 0.94,  # v1.8 wedges match baked beard, not black boxes
            _tex("res://assets/textures/hair_strands.jpg"), 5.0)
        for side in [-1.0, 1.0]:
            _part(head, _box(Vector3(0.030, 0.110, 0.070)),
                Vector3(side * 0.082, 0.045, 0.075), beard_mat, Vector3.ONE,
                Vector3(0.10, side * 0.35, side * 0.12))
            _part(head, _box(Vector3(0.018, 0.075, 0.040)),
                Vector3(side * 0.096, 0.110, 0.045), beard_mat, Vector3.ONE,
                Vector3(0, side * 0.2, side * 0.05))
        _part(head, _box(Vector3(0.085, 0.055, 0.035)),
            Vector3(0, -0.012, 0.098), beard_mat, Vector3.ONE, Vector3(0.35, 0, 0))
    # helmet dressing: camo band + NVG mount (dome/visor only, v0.8)
    if helm_style in ["dome", "visor"]:
        _helmet_dressing(head, camo, cloth_n)
    if helm_style == "visor":
        # v1.2 curved lens: five smoked panels stepped around the face
        # arc (centre proud, wings wrapping back to the temples) with
        # frame rails following the same arc, a soft nose notch and
        # straps running back to the helmet rails. v1.1's two flat
        # panels read as a hinged slab from every 3/4 angle.
        var lens_mat := _mat(Color(0.16, 0.13, 0.09, 0.90), 0.06)
        lens_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        lens_mat.metallic = 0.25
        var frame_mat := _mat(Color(0.10, 0.11, 0.10), 0.88, null, 2.0, 0.0, cloth_n, 0.4)  # v2.1 one cloth bucket
        var arc_r := 0.110  # lens arc radius around the eye line (v2.8 hm08 fit)
        for i in range(-2, 3):
            var ang := float(i) * 0.42  # -0.84..0.84 rad of wrap
            var lx := sin(ang) * arc_r
            var lz := 0.032 + cos(ang) * arc_r
            var seg_w := 0.052 if i == 0 else 0.047
            _part(head, _box(Vector3(seg_w, 0.054, 0.010)),
                Vector3(lx, 0.130, lz), lens_mat, Vector3.ONE,
                Vector3(0.12, -ang, 0))
            _part(head, _box(Vector3(seg_w + 0.006, 0.015, 0.018)),
                Vector3(lx, 0.161, lz - 0.002), frame_mat, Vector3.ONE,
                Vector3(0.12, -ang, 0))
            if i != 0:  # lower rail leaves a nose notch at centre
                _part(head, _box(Vector3(seg_w, 0.013, 0.016)),
                    Vector3(lx, 0.100, lz - 0.002), frame_mat, Vector3.ONE,
                    Vector3(0.12, -ang, float(i) * 0.05))
        # amber glint strip along the lens top edge (catches the sun)
        var glint := _mat(Color(0.62, 0.42, 0.20), 0.15)  # v1.8 goggle glint muted
        glint.metallic = 0.4
        for i in range(-1, 2):
            var gang := float(i) * 0.42
            _part(head, _box(Vector3(0.046, 0.006, 0.012)),
                Vector3(sin(gang) * arc_r, 0.152, 0.034 + cos(gang) * arc_r),
                glint, Vector3.ONE, Vector3(0.12, -gang, 0))
        for side in [-1.0, 1.0]:
            # strap from the wing corner back along the helmet side,
            # in two segments so it hugs the shell curve
            _part(head, _box(Vector3(0.015, 0.036, 0.085)),
                Vector3(side * 0.099, 0.138, 0.082), frame_mat, Vector3.ONE,
                Vector3(0, side * 0.32, 0))
            _part(head, _box(Vector3(0.015, 0.034, 0.110)),
                Vector3(side * 0.106, 0.142, 0.008), frame_mat, Vector3.ONE,
                Vector3(0, side * 0.06, 0))
        _part(head, _box(Vector3(0.024, 0.016, 0.016)),
            Vector3(0, 0.158, 0.154), frame_mat, Vector3.ONE, Vector3(0.12, 0, 0))
    if character >= 1 and character <= 9:
        # v2.5: equipped cap/helmet/mask/backpack/gloves attach as real
        # geometry (defaults are "none" = sheet look). No vest/belt kit.
        var holders := {"head": head}
        _attach_cosmetics(skel, head, lk, cloth_n, backpack_color, holders)
        gear["holders"] = holders
        return gear
    # --- vest front: mag pouches, admin pouch, radio + antenna (Spine2)
    var pack_base := backpack_color if backpack_color.a > 0.0 else accent
    var pouch_mat := _mat(Color(0.46, 0.54, 0.38).lerp(_muted(pack_base), 0.25), 0.94, camo, 3.2, 0.0, cloth_n, 0.7)
    var vest_mat := _mat(Color(0.38, 0.45, 0.32), 0.92, camo, 2.8, 0.0, cloth_n, 0.65)
    var webbing := _mat(Color(0.17, 0.18, 0.15), 0.92, null, 3.0, 0.0, cloth_n, 0.5)
    var vest := _attach(skel, "mixamorig_Spine2", "GearVest")
    for i in range(3):
        var x := -0.115 + float(i) * 0.115
        var pouch := _part(vest, _box(Vector3(0.096, 0.170, 0.056)),
            Vector3(x, -0.165, 0.200), pouch_mat, Vector3.ONE, Vector3(0.05, 0, 0))
        gear["sway"].append([pouch, 0.8, 95.0, float(i) * 0.9])
        var flap := _part(vest, _box(Vector3(0.102, 0.055, 0.062)),
            Vector3(x, -0.088, 0.202), vest_mat, Vector3.ONE, Vector3(0.05, 0, 0))
        gear["sway"].append([flap, 1.0, 80.0, float(i) * 0.9 + 0.4])
        _part(vest, _box(Vector3(0.030, 0.150, 0.012)), Vector3(x, -0.160, 0.232), webbing)
    _part(vest, _box(Vector3(0.175, 0.105, 0.042)), Vector3(0, 0.015, 0.210), vest_mat)
    _part(vest, _box(Vector3(0.160, 0.028, 0.046)), Vector3(0, 0.058, 0.210), webbing)
    # chem-light stick, muted accent (small colour read, PUBG-style)
    var chem := _mat(_muted(accent, 0.8, 0.95), 0.4)
    chem.emission_enabled = true
    chem.emission = _muted(accent, 0.9, 1.0)
    chem.emission_energy_multiplier = 0.35
    _part(vest, _cyl(0.008, 0.085, 8), Vector3(0.155, 0.020, 0.207), chem,
        Vector3.ONE, Vector3(0, 0, 0.25))
    # radio pouch + whip antenna (biggest sway read)
    _part(vest, _box(Vector3(0.075, 0.150, 0.055)), Vector3(-0.208, -0.060, 0.112),
        pouch_mat, Vector3.ONE, Vector3(0, 0.5, 0))
    var antenna := _part(vest, _cyl(0.0035, 0.340, 6), Vector3(-0.218, 0.175, 0.090),
        _mat(Color(0.10, 0.10, 0.10), 0.6), Vector3.ONE, Vector3(-0.05, 0, 0.07))
    antenna.set_meta("perf_keep", true)  # whip sway stays independent
    antenna.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    antenna.visibility_range_end = 13.0  # v2.1 whip sub-pixel past 13 m
    gear["sway"].append([antenna, 1.6, 38.0, 2.2])
    # --- belt + jacket hem panels (Spine = waist)
    var belt := _attach(skel, "mixamorig_Spine", "GearBelt")
    var belt_ring := TorusMesh.new()
    belt_ring.inner_radius = 0.197
    belt_ring.outer_radius = 0.230
    belt_ring.rings = 22
    belt_ring.ring_segments = 8
    _part(belt, belt_ring, Vector3(0, 0.055, 0.005), webbing,
        Vector3(1.14, 0.55, 0.94))
    _part(belt, _box(Vector3(0.075, 0.045, 0.020)), Vector3(0, 0.055, 0.218),
        _mat(Color(0.32, 0.33, 0.32), 0.4, null, 1.0, 0.65))
    for spec in [[-0.250, 0.02, 0.5], [0.250, 0.02, -0.5], [-0.14, -0.188, 2.6], [0.14, -0.188, -2.6]]:
        var bp := _part(belt, _box(Vector3(0.095, 0.135, 0.055)),
            Vector3(spec[0], -0.015, spec[1]), pouch_mat, Vector3.ONE, Vector3(0, spec[2], 0))
        gear["sway"].append([bp, 1.0, 85.0, spec[2] * 1.3])
    # jacket hem: cloth panels around the waist, each spring-swayed
    var hem_mat := _mat(Color(0.56, 0.58, 0.52), 0.95, camo, 2.4, 0.0, cloth_n, 0.85)
    for i in range(8):
        var ang := float(i) / 8.0 * TAU + 0.20
        var px := sin(ang) * 0.254
        var pz := cos(ang) * 0.202
        var panel := _part(belt, _box(Vector3(0.145, 0.175, 0.014)),
            Vector3(px, -0.085, pz), hem_mat, Vector3.ONE,
            Vector3(cos(ang) * 0.14, ang, -sin(ang) * 0.14))
        gear["sway"].append([panel, 1.25, 62.0, ang * 1.6])
    # --- backpack on Spine2 (holder +z = forward, so rear parts sit at -z)
    var pack_mat := _mat(Color(0.43, 0.51, 0.37).lerp(_muted(pack_base), 0.30), 0.94, camo, 2.6, 0.0, cloth_n, 0.7)
    var flap_mat := _mat(Color(0.28, 0.32, 0.25).lerp(_muted(pack_base), 0.30), 0.92, camo, 2.6, 0.0, cloth_n, 0.7)
    var strap_mat := _mat(Color(0.16, 0.17, 0.15), 0.92, null, 3.0, 0.0, cloth_n, 0.5)
    var roll_mat := _mat(Color(0.36, 0.40, 0.30), 0.95, camo, 2.0, 0.0, cloth_n, 0.8)
    var pack := _attach(skel, "mixamorig_Spine2", "GearBackpack")
    gear["holders"] = {"head": head, "vest": vest, "belt": belt, "pack": pack}
    pack.position = Vector3(0, -20.0, -17.5)  # attachment space is cm
    # v0.8 Blender backpack variants (trek/carbon/assault GLBs); canvas
    # and neon keep the code-built pack below (neon adds glow strips)
    var pack_style := String(lk.get("backpack_style", "box"))
    if pack_style in ["trek", "carbon", "assault"]:
        var packed = load("res://assets/models_v08/backpack_%s.glb" % pack_style)
        if packed:
            var pnode: Node3D = packed.instantiate()
            pnode.position = Vector3(0, -0.01, -0.015)
            pack.add_child(pnode)
            var accent_mat := _mat(_muted(pack_base, 0.7, 0.95), 0.5, null, 1.0, 0.3)
            var main_mat := pack_mat
            if pack_style == "carbon":
                main_mat = _mat(Color(0.14, 0.15, 0.17).lerp(_muted(pack_base), 0.25), 0.55, null, 2.0, 0.2, cloth_n, 0.3)
            var pack_mats := {"PackMain": main_mat, "PackFlap": flap_mat,
                "PackStrap": strap_mat, "PackAccent": accent_mat}
            var pstack: Array = [pnode]
            while not pstack.is_empty():
                var pn: Node = pstack.pop_back()
                if pn is MeshInstance3D and (pn as MeshInstance3D).mesh:
                    var pmi := pn as MeshInstance3D
                    for si in range(_surface_count(pmi.mesh)):
                        var src := pmi.mesh.surface_get_material(si)
                        if src is StandardMaterial3D and pack_mats.has(src.resource_name):
                            pmi.set_surface_override_material(si,
                                pack_mats[src.resource_name])
                for c in pn.get_children():
                    pstack.append(c)
            # v1.1: GLB packs read as a flat slab from behind (TPP).
            # Narrow/taper the silhouette and dress the rear face with
            # MOLLE rows, vertical compression straps and a patch,
            # placed from the model's own AABB so every variant fits.
            pnode.scale = Vector3(0.90, 1.03, 0.92)
            var rear := AABB()
            var first := true
            var astack: Array = [pnode]
            while not astack.is_empty():
                var an: Node = astack.pop_back()
                if an is MeshInstance3D and (an as MeshInstance3D).mesh:
                    var ab: AABB = (an as MeshInstance3D).get_aabb()
                    rear = ab if first else rear.merge(ab)
                    first = false
                for c2 in an.get_children():
                    astack.append(c2)
            if not first:
                var rz := rear.position.z * 0.92 - 0.012
                var rw := rear.size.x * 0.90
                var rcy := rear.position.y + rear.size.y * 0.5
                for i in range(4):
                    _part(pack, _box(Vector3(rw * 0.78, 0.026, 0.014)),
                        Vector3(0, rcy - rear.size.y * 0.30 + float(i) * rear.size.y * 0.17, rz),
                        strap_mat)
                for side in [-1.0, 1.0]:
                    _part(pack, _box(Vector3(0.038, rear.size.y * 0.82, 0.014)),
                        Vector3(side * rw * 0.30, rcy, rz - 0.004), strap_mat)
                    _part(pack, _box(Vector3(0.055, 0.075, 0.030)),
                        Vector3(side * rw * 0.30, rcy - rear.size.y * 0.34, rz - 0.008),
                        _mat(Color(0.30, 0.31, 0.30), 0.45, null, 1.0, 0.6))
                _part(pack, _box(Vector3(0.110, 0.065, 0.016)),
                    Vector3(0, rcy + rear.size.y * 0.36, rz),
                    _mat(_muted(pack_base, 0.85, 1.0), 0.9, camo, 3.0, 0.0, cloth_n, 0.6))
                # v1.2 soft sag over the hard GLB shell: drooped bottom
                # bulge, slumped rear pouch and a rolled flap edge, so
                # the pack hangs like loaded cloth instead of a crate.
                var sag := _part(pack, _sphere(16, 10),
                    Vector3(0, rear.position.y + rear.size.y * 0.16, rz + 0.045),
                    pack_mat, Vector3(rw * 0.88, rear.size.y * 0.42, 0.20))
                gear["sway"].append([sag, 0.8, 58.0, 1.9])
                var slump := _part(pack, _sphere(14, 10),
                    Vector3(0, rcy - rear.size.y * 0.08, rz - 0.020),
                    pouch_mat, Vector3(rw * 0.62, rear.size.y * 0.52, 0.13),
                    Vector3(0.10, 0, 0.03))
                gear["sway"].append([slump, 0.95, 62.0, 2.4])
                _part(pack, _cyl(0.032, rw * 0.80, 10),
                    Vector3(0, rear.position.y + rear.size.y * 0.97, rz + 0.05),
                    flap_mat, Vector3.ONE, Vector3(0, 0, PI / 2.0))
            gear["sway"].append([pnode, 0.45, 70.0, 0.7])
            return gear
    # v1.2 soft sag: weight sits LOW - a drooped bottom bulge hanging
    # past the belt line, narrower slumped shoulders, flap rolled over
    # the top with its edge curling down the rear face.
    var sag_low := _part(pack, _sphere(20, 12), Vector3(0, -0.13, -0.015),
        pack_mat, Vector3(0.41, 0.40, 0.24), Vector3(0.06, 0, 0.02))
    gear["sway"].append([sag_low, 0.55, 55.0, 0.5])
    _part(pack, _sphere(18, 12), Vector3(0, 0.10, 0.015), pack_mat, Vector3(0.32, 0.30, 0.185))
    _part(pack, _sphere(14, 10), Vector3(0.02, -0.30, -0.03), pack_mat,
        Vector3(0.34, 0.20, 0.20))  # bottom droop below the main volume
    var pack_flap := _part(pack, _sphere(16, 10), Vector3(0, 0.215, -0.03),
        flap_mat, Vector3(0.37, 0.15, 0.23), Vector3(-0.22, 0, 0.02))
    _part(pack, _cyl(0.030, 0.32, 10), Vector3(0, 0.155, -0.135),
        flap_mat, Vector3.ONE, Vector3(0, 0, PI / 2.0))  # rolled flap edge
    # grab handle + MOLLE rows + morale patch on the rear face
    _part(pack, _box(Vector3(0.13, 0.025, 0.035)), Vector3(0, 0.295, -0.03), strap_mat)
    for i in range(3):
        _part(pack, _box(Vector3(0.27, 0.026, 0.014)),
            Vector3(0, -0.20 + float(i) * 0.085, -0.185), strap_mat)
    _part(pack, _box(Vector3(0.105, 0.062, 0.016)), Vector3(0, 0.11, -0.178),
        _mat(_muted(pack_base, 0.85, 1.0), 0.9, camo, 3.0, 0.0, cloth_n, 0.6))
    gear["sway"].append([pack_flap, 0.65, 75.0, 0.2])
    var rear_pouch := _part(pack, _sphere(16, 11), Vector3(0, -0.09, -0.125),
        pouch_mat, Vector3(0.27, 0.28, 0.11), Vector3(0.09, 0, -0.03))
    gear["sway"].append([rear_pouch, 0.9, 62.0, 1.1])
    var top_pouch := _part(pack, _sphere(14, 9), Vector3(0, 0.085, -0.14),
        pouch_mat, Vector3(0.19, 0.11, 0.07), Vector3(0.12, 0, 0.04))
    gear["sway"].append([top_pouch, 1.0, 78.0, 1.6])
    # compression straps across the rear pouch
    for sy in [-0.14, 0.02]:
        _part(pack, _box(Vector3(0.27, 0.032, 0.012)), Vector3(0, sy, -0.175), strap_mat)
    for side in [-1.0, 1.0]:
        var side_pouch := _part(pack, _sphere(14, 10),
            Vector3(side * 0.21, -0.11, -0.01), pouch_mat,
            Vector3(0.11, 0.29, 0.18), Vector3(0.05, 0, side * 0.07))
        gear["sway"].append([side_pouch, 0.95, 72.0, side * 2.4])
        var strap := _part(pack, _box(Vector3(0.055, 0.42, 0.025)),
            Vector3(side * 0.13, 0.13, 0.365), strap_mat)
        gear["sway"].append([strap, 0.5, 110.0, side * 0.8])
        _part(pack, _box(Vector3(0.05, 0.07, 0.03)), Vector3(side * 0.11, 0.16, -0.145),
            _mat(Color(0.30, 0.31, 0.30), 0.45, null, 1.0, 0.6))
    var roll := _part(pack, _cyl(0.078, 0.37, 14), Vector3(0, 0.27, -0.035),
        roll_mat, Vector3.ONE, Vector3(0, 0, PI / 2.0))
    gear["sway"].append([roll, 0.55, 65.0, 2.9])
    # bedroll straps
    for sx in [-0.11, 0.11]:
        _part(pack, _box(Vector3(0.035, 0.175, 0.175)), Vector3(sx, 0.27, -0.035), strap_mat)
    if pack_style == "neon":
        var neon := _mat(Color(0.25, 0.95, 0.55), 0.35)
        neon.emission_enabled = true
        neon.emission = Color(0.25, 0.95, 0.55)
        neon.emission_energy_multiplier = 1.6
        for ny in [-0.16, 0.02, 0.20]:
            _part(pack, _box(Vector3(0.30, 0.018, 0.014)),
                Vector3(0, ny, -0.185), neon)
        for side in [-1.0, 1.0]:
            _part(pack, _box(Vector3(0.014, 0.34, 0.014)),
                Vector3(side * 0.20, -0.02, -0.10), neon)
    return gear


# ---------------- v0.9.0 draw-call merging ----------------
## Bucket key: surfaces sharing textures + near-equal PBR params merge;
## albedo tint is baked into vertex colours and UV scale into UVs, so
## e.g. all camo parts collapse to one surface regardless of tint.
static func _bucket_key(sm: StandardMaterial3D, snap := 0.15) -> String:
    return "%s|%s|%s|%s|%s|%.2f|%.2f|%d|%.2f|%d|%d|%d" % [
        sm.albedo_texture.resource_path if sm.albedo_texture else "",
        sm.normal_texture.resource_path if sm.normal_texture else "",
        sm.metallic_texture.resource_path if sm.metallic_texture else "",
        sm.roughness_texture.resource_path if sm.roughness_texture else "",
        sm.emission_texture.resource_path if sm.emission_texture else "",
        snappedf(sm.roughness, snap), snappedf(sm.metallic, snap + 0.05),
        1 if sm.emission_enabled else 0,
        snappedf(sm.emission_energy_multiplier, 0.25) if sm.emission_enabled else 0.0,
        sm.transparency, sm.cull_mode, sm.shading_mode]

## Surface count without touching RenderingServer: PrimitiveMesh
## .get_surface_count() queries the RS mesh RID; primitives always
## have exactly one surface and ArrayMesh counts are CPU-side, so
## neither needs the RS round-trip. (The headless dummy-renderer
## 'Parameter "m" is null' mesh_get_surface_count spam seen in sim
## logs does NOT come from these calls — count unchanged with this
## guard; 55 lines occur during map build, 1 per character spawn,
## source still unidentified, headless-only.)
static func _surface_count(mesh: Mesh) -> int:
    if mesh == null:
        return 0
    if mesh is PrimitiveMesh:
        return 1
    return mesh.get_surface_count()

static func _surface_arrays(mesh: Mesh, surf: int) -> Array:
    if mesh is PrimitiveMesh:
        return (mesh as PrimitiveMesh).get_mesh_arrays()
    if mesh is ArrayMesh:
        return (mesh as ArrayMesh).surface_get_arrays(surf)
    return []

## Merge [[MeshInstance3D, Transform3D-relative], ...] into one
## MeshInstance3D with one surface per material bucket. Skin bone/weight
## arrays pass through when present (body merge). Returns null if
## nothing mergeable. Bucket materials appended to `applied` when given
## (hit-flash emission list for the body).
static func _merge_parts(parts: Array, applied: Array = [], snap := 0.15,
        drop_bones := {}) -> MeshInstance3D:
    var buckets := {}
    var order: Array = []
    for part in parts:
        var mi: MeshInstance3D = part[0]
        var xf: Transform3D = part[1]
        if mi.mesh == null:
            continue
        for surf in range(_surface_count(mi.mesh)):
            var mat := mi.get_surface_override_material(surf)
            if mat == null:
                mat = mi.mesh.surface_get_material(surf)
            if not (mat is StandardMaterial3D):
                continue
            var sm := mat as StandardMaterial3D
            var arrays := _surface_arrays(mi.mesh, surf)
            if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
                continue
            var key := _bucket_key(sm, snap)
            if not buckets.has(key):
                var bm := sm.duplicate() as StandardMaterial3D
                bm.albedo_color = Color.WHITE  # tint -> vertex colours
                bm.uv1_scale = Vector3.ONE     # scale -> baked UVs
                bm.uv1_offset = Vector3.ZERO
                bm.vertex_color_use_as_albedo = true
                buckets[key] = {"mat": bm, "verts": [], "normals": [],
                    "tangents": [], "uvs": [], "colors": [], "indices": [],
                    "bones": [], "weights": [], "rough_sum": 0.0,
                    "metal_sum": 0.0, "mat_count": 0}
                order.append(key)
                if not applied.is_empty():
                    applied.append(bm)
            var b: Dictionary = buckets[key]
            b["rough_sum"] = float(b["rough_sum"]) + sm.roughness
            b["metal_sum"] = float(b["metal_sum"]) + sm.metallic
            b["mat_count"] = int(b["mat_count"]) + 1
            var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
            var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] \
                if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
            var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT] \
                if arrays[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
            var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] \
                if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
            var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR] \
                if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
            var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES] \
                if arrays[Mesh.ARRAY_BONES] != null else PackedInt32Array()
            var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS] \
                if arrays[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
            var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] \
                if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
            var base: int = (b["verts"] as Array).size()
            var nmat := xf.basis.inverse().transposed()
            var uv_scale := Vector2(sm.uv1_scale.x, sm.uv1_scale.y)
            var uv_off := Vector2(sm.uv1_offset.x, sm.uv1_offset.y)
            var identity := xf == Transform3D.IDENTITY
            for i in range(verts.size()):
                (b["verts"] as Array).append(verts[i] if identity else xf * verts[i])
                (b["normals"] as Array).append(
                    normals[i] if i < normals.size() and identity else
                    ((nmat * normals[i]).normalized() if i < normals.size() else Vector3.UP))
                if tangents.size() >= (i + 1) * 4:
                    var t := Vector3(tangents[i * 4], tangents[i * 4 + 1], tangents[i * 4 + 2])
                    if not identity:
                        t = (xf.basis * t).normalized()
                    (b["tangents"] as Array).append_array(
                        [t.x, t.y, t.z, tangents[i * 4 + 3]])
                else:
                    (b["tangents"] as Array).append_array([1, 0, 0, 1])
                (b["uvs"] as Array).append(
                    uvs[i] * uv_scale + uv_off if i < uvs.size() else Vector2.ZERO)
                (b["colors"] as Array).append(
                    colors[i] * sm.albedo_color if i < colors.size() else sm.albedo_color)
            if bones.size() == verts.size() * 4:
                (b["bones"] as Array).append_array(bones)
                (b["weights"] as Array).append_array(weights)
            # v4.0 forearm shard fix: chars 1-4 forearm shell in the GLB
            # is a partial sector shell (angle histogram concentrated on
            # one side; streamers in every pose incl. rest, measured
            # 2026-12-11). Drop triangles fully dominant to the dropped
            # bones; _add_forearm_tubes covers the gap with a real tube.
            var drop_tri := func(i0: int, i1: int, i2: int) -> bool:
                if drop_bones.is_empty() or bones.size() != verts.size() * 4:
                    return false
                for vi in [i0, i1, i2]:
                    var dom := -1
                    var domw := -1.0
                    for k in range(4):
                        if weights[vi * 4 + k] > domw:
                            domw = weights[vi * 4 + k]
                            dom = bones[vi * 4 + k]
                    if not drop_bones.has(dom):
                        return false
                return true
            if indices.is_empty():
                for i in range(0, verts.size() - 2, 3):
                    if drop_tri.call(i, i + 1, i + 2):
                        continue
                    for j in range(3):
                        (b["indices"] as Array).append(base + i + j)
            else:
                for e in range(0, indices.size() - 2, 3):
                    if drop_tri.call(indices[e], indices[e + 1],
                            indices[e + 2]):
                        continue
                    for j in range(3):
                        (b["indices"] as Array).append(base + indices[e + j])
    if order.is_empty():
        return null
    var mesh := ArrayMesh.new()
    for key in order:
        var b: Dictionary = buckets[key]
        if (b["indices"] as Array).is_empty():
            continue  # v4.0: bucket fully dropped (forearm/hand shell)
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(b["verts"])
        arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(b["normals"])
        arrays[Mesh.ARRAY_TANGENT] = PackedFloat32Array(b["tangents"])
        arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(b["uvs"])
        arrays[Mesh.ARRAY_COLOR] = PackedColorArray(b["colors"])
        arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(b["indices"])
        if (b["bones"] as Array).size() == (b["verts"] as Array).size() * 4 \
                and not (b["bones"] as Array).is_empty():
            arrays[Mesh.ARRAY_BONES] = PackedInt32Array(b["bones"])
            arrays[Mesh.ARRAY_WEIGHTS] = PackedFloat32Array(b["weights"])
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
        var bm2 := b["mat"] as StandardMaterial3D
        if int(b["mat_count"]) > 0:
            bm2.roughness = float(b["rough_sum"]) / float(b["mat_count"])
            bm2.metallic = float(b["metal_sum"]) / float(b["mat_count"])
        mesh.surface_set_material(_surface_count(mesh) - 1, bm2)
    var out := MeshInstance3D.new()
    out.mesh = mesh
    return out

## Public seam for player.gd: merge held-gun parts into material
## buckets (same machinery as body/gear). parts = [[mi, xf], ...].
static func merge_parts(parts: Array, snap := 0.35) -> MeshInstance3D:
    var out := _merge_parts(parts, [], snap)
    # v1.5 gun-metal sheen: GLB gun mats arrive near-matte black and read
    # as silhouette vs PUBG's oiled-metal highlight. Lift metallic and
    # cap roughness on the merged gun only (body merge untouched);
    # polymer/wood buckets (already rough, non-metal) keep their read
    # via the metallic floor staying below full metal.
    if out and out.mesh:
        for s in range(_surface_count(out.mesh)):
            var m := out.mesh.surface_get_material(s) as StandardMaterial3D
            if m:
                m.metallic = clampf(m.metallic + 0.45, 0.35, 0.85)
                m.roughness = clampf(m.roughness * 0.62, 0.28, 0.58)
                m.metallic_specular = 0.65
    return out

## LOD switch distances (m, camera to player origin). LOD0 < 7,
## LOD1 7-16, LOD2 > 16: at 16 m a soldier is ~70 px tall at 720p,
## so the 25% body / flat-tint surfaces are not readable as a downgrade.
const LOD1_BEGIN := 7.0
const LOD2_BEGIN := 16.0
# v1.1.0 pop mitigation (player.gd drives body+gun LODs manually):
# switch up/down thresholds sit LOD_HYSTERESIS either side of the
# centres above, per-player jitter +-0.8 m spreads squad switches,
# and the switch crossfades over LOD_FADE_TIME seconds.
const LOD_HYSTERESIS := 0.7
const LOD_FADE_TIME := 0.22
static var _lod_mesh_cache := {}
# v1.2.0: LOD0 body + per-holder gear merged meshes per look sig.
static var _body_mesh_cache := {}
static var _gear_mesh_cache := {}

static func _cache_put(cache: Dictionary, key: String,
        mesh: ArrayMesh, cap := 32) -> void:
    while cache.size() >= cap:
        cache.erase(cache.keys()[0])
    cache[key] = mesh

## v4.0 forearm tubes (chars 1-4): the GLB forearm shell is a partial
## sector shell (streamers in rest/idle/ready/lobby; IK + grip curl were
## measured innocent -- raw GLB at rest already strands). The merge drops
## ForeArm-dominant triangles; this skinned tube (elbow->wrist, weights
## Arm/ForeArm/Hand blended) replaces the forearm so preview hand-plant
## IK and match fore-grip IK bend a solid limb. Material follows the
## sheet + rewearable shirt slot (hoodie/quilt recolours ride mats).
static func _add_forearm_tubes(merged: MeshInstance3D, character: int,
        mats: Dictionary, applied: Array) -> void:
    var skel := merged.get_parent() as Skeleton3D
    if skel == null or merged.skin == null:
        return
    # [material key, base radius m] per character sheet
    # DV char1 forearm board patla/gol (0.036 -> 0.0305)
    var spec: Array = {1: ["Char1Skin", 0.0305], 2: ["Char_Hoodie", 0.054],
        3: ["Char_Quilt", 0.052], 4: ["Char4Skin", 0.041]}.get(
        character, ["Char1Skin", 0.043])
    var bind_of := {}
    for bi in range(merged.skin.get_bind_count()):
        bind_of[merged.skin.get_bind_name(bi)] = bi
    for side in ["Left", "Right"]:
        var names := ["mixamorig_" + side + "Arm",
            "mixamorig_" + side + "ForeArm",
            "mixamorig_" + side + "Hand"]
        if not (bind_of.has(names[0]) and bind_of.has(names[1])
                and bind_of.has(names[2])):
            continue
        var elbow: Vector3 = merged.skin.get_bind_pose(
            int(bind_of[names[1]])).affine_inverse().origin
        var wrist: Vector3 = merged.skin.get_bind_pose(
            int(bind_of[names[2]])).affine_inverse().origin
        var axis := wrist - elbow
        var length := axis.length()
        if length < 0.05:
            continue
        axis /= length
        var u := axis.cross(Vector3.FORWARD)
        if u.length() < 0.05:
            u = axis.cross(Vector3.UP)
        u = u.normalized()
        var v := axis.cross(u).normalized()
        # rings: [t elbow->wrist, radius factor, w_arm, w_fore, w_hand]
        var rings := [[-0.30, 1.22, 0.55, 0.45, 0.0],
            [-0.14, 1.12, 0.30, 0.70, 0.0], [0.0, 1.06, 0.0, 1.0, 0.0],
            [0.18, 1.0, 0.0, 1.0, 0.0], [0.40, 0.94, 0.0, 1.0, 0.0],
            [0.62, 0.86, 0.0, 1.0, 0.0], [0.82, 0.78, 0.0, 0.85, 0.15],
            [0.97, 0.72, 0.0, 0.45, 0.55], [1.10, 0.66, 0.0, 0.15, 0.85],
            [1.24, 0.58, 0.0, 0.0, 1.0]]
        var segs := 14
        var verts := PackedVector3Array()
        var normals := PackedVector3Array()
        var uvs := PackedVector2Array()
        var bones := PackedInt32Array()
        var weights := PackedFloat32Array()
        var indices := PackedInt32Array()
        var base_r := float(spec[1])
        for ri in range(rings.size()):
            var ring: Array = rings[ri]
            var centre := elbow + axis * (float(ring[0]) * length)
            var r := base_r * float(ring[1])
            for si in range(segs + 1):
                var ang := TAU * float(si) / float(segs)
                var dir := u * (cos(ang) * (1.02 if character == 1 else 1.12)) + v * (sin(ang) * (0.98 if character == 1 else 0.88))  # DV char1 gol section
                verts.append(centre + dir * r)
                normals.append(dir.normalized())
                uvs.append(Vector2(float(si) / float(segs),
                    float(ring[0]) * 1.4))
                bones.append_array([int(bind_of[names[0]]),
                    int(bind_of[names[1]]), int(bind_of[names[2]]),
                    int(bind_of[names[1]])])
                weights.append_array([float(ring[2]), float(ring[3]),
                    float(ring[4]), 0.0])
        for ri in range(rings.size() - 1):
            for si in range(segs):
                var a0: int = ri * (segs + 1) + si
                var b0: int = a0 + segs + 1
                indices.append_array([a0, a0 + 1, b0, a0 + 1, b0 + 1, b0])
        # end caps (centre fans, hidden inside upper arm / palm)
        for end in [0, rings.size() - 1]:
            var ring2: Array = rings[end]
            var centre2 := elbow + axis * (float(ring2[0]) * length)
            var ci: int = verts.size()
            verts.append(centre2)
            normals.append(-axis if end == 0 else axis)
            uvs.append(Vector2(0.5, float(ring2[0]) * 1.4))
            bones.append_array([int(bind_of[names[0]]),
                int(bind_of[names[1]]), int(bind_of[names[2]]),
                int(bind_of[names[1]])])
            weights.append_array([float(ring2[2]), float(ring2[3]),
                float(ring2[4]), 0.0])
            for si in range(segs):
                var a1: int = int(end) * (segs + 1) + si
                if end == 0:
                    indices.append_array([ci, a1 + 1, a1])
                else:
                    indices.append_array([ci, a1, a1 + 1])
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = verts
        arrays[Mesh.ARRAY_NORMAL] = normals
        arrays[Mesh.ARRAY_TEX_UV] = uvs
        arrays[Mesh.ARRAY_BONES] = bones
        arrays[Mesh.ARRAY_WEIGHTS] = weights
        arrays[Mesh.ARRAY_INDEX] = indices
        var mesh := ArrayMesh.new()
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
        var src_mat: StandardMaterial3D = mats.get(String(spec[0]), null)
        if src_mat:
            var dup := src_mat.duplicate() as StandardMaterial3D
            dup.resource_name = String(spec[0])
            dup.emission_enabled = true
            dup.emission = Color(1.0, 0.25, 0.15)
            dup.emission_energy_multiplier = 0.0
            mesh.surface_set_material(0, dup)
            applied.append(dup)
        var mi := MeshInstance3D.new()
        mi.name = "ForearmTube" + ("L" if side == "Left" else "R")
        mi.mesh = mesh
        mi.transform = merged.transform
        mi.skin = merged.skin
        mi.skeleton = merged.skeleton
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
        mi.custom_aabb = merged.custom_aabb
        skel.add_child(mi)
        _add_hand_mesh(merged, character, mats, applied, side, bind_of)


## Child CA (BV P3) asal hand mesh (chars 1-4): purani tube ungliyan +
## flat palm sheet khatam. Shaped palm solid (thenar/hypothenar, palmar
## hollow, dorsal flatten), ungliyan knuckle bulge + joint crease pinch
## + palmar pad + tapered fingertip ke saath, webbing, nakhun patches
## (doosri surface, CharNail). Sab real finger bones par skinned, taake
## LifeRig grip curl wrap kare. UV: u section ke gird (dorsal 0.25,
## palm 0.75), v lambai — vit_hand_ca texture isi par paint hai.
static func _hand_acc() -> Dictionary:
    return {"verts": PackedVector3Array(), "normals": PackedVector3Array(),
        "uvs": PackedVector2Array(), "bones": PackedInt32Array(),
        "weights": PackedFloat32Array(), "indices": PackedInt32Array()}

static func _hand_push(acc: Dictionary, p: Vector3, n: Vector3,
        uv: Vector2, bw: Array) -> int:
    var verts: PackedVector3Array = acc["verts"]
    var idx := verts.size()
    verts.append(p)
    acc["verts"] = verts
    var normals: PackedVector3Array = acc["normals"]
    normals.append(n.normalized())
    acc["normals"] = normals
    var uvs: PackedVector2Array = acc["uvs"]
    uvs.append(uv)
    acc["uvs"] = uvs
    var bones: PackedInt32Array = acc["bones"]
    var weights: PackedFloat32Array = acc["weights"]
    for k in range(4):
        var pair: Array = bw[k] if k < bw.size() else bw[0]
        bones.append(int(pair[0]))
        weights.append(float(pair[1]) if k < bw.size() else 0.0)
    acc["bones"] = bones
    acc["weights"] = weights
    return idx

## Aik loft: rings = [{c, s (spread axis), p (palm axis), hw, ht, bw,
## v, thenar (0..1), thumb_sign, dorsal (knuckle bump 0..1)}].
## Cross-section superellipse: sides bhari, dorsal flat, palmar pad.
static func _hand_loft(acc: Dictionary, rings: Array) -> void:
    var segs := 16
    var ring_start: Array = []
    for ring in rings:
        var c: Vector3 = ring["c"]
        var s_ax: Vector3 = ring["s"]
        var p_ax: Vector3 = ring["p"]
        var hw := float(ring["hw"])
        var ht := float(ring["ht"])
        var thenar := float(ring.get("thenar", 0.0))
        var tsign := float(ring.get("thumb_sign", 1.0))
        var dorsal := float(ring.get("dorsal", 0.0))
        ring_start.append((acc["verts"] as PackedVector3Array).size())
        for si in range(segs + 1):
            var a := TAU * float(si) / float(segs)
            var ca := cos(a)  # spread
            var sa := sin(a)  # + palm, - dorsal
            var ex := signf(ca) * pow(absf(ca), 0.72)
            var ez := signf(sa) * pow(absf(sa), 0.85)
            var thick := ht * (0.76 + 0.24 * maxf(sa, 0.0)) \
                * (1.0 + dorsal * maxf(-sa, 0.0))
            var p := c + s_ax * (ex * hw) + p_ax * (ez * thick)
            if thenar > 0.0 and sa > 0.0:
                var g := exp(-pow((ca - tsign * 0.55) / 0.48, 2.0))
                p += p_ax * (thenar * 0.009 * g * sa)
                p += s_ax * (tsign * thenar * 0.003 * g)
            var n := (s_ax * ca + p_ax * sa).normalized()
            _hand_push(acc, p, n,
                Vector2((a + PI) / TAU, float(ring["v"])), ring["bw"])
    var indices: PackedInt32Array = acc["indices"]
    for ri in range(rings.size() - 1):
        for si in range(segs):
            var a0: int = int(ring_start[ri]) + si
            var b0: int = int(ring_start[ri + 1]) + si
            indices.append_array([a0, a0 + 1, b0, a0 + 1, b0 + 1, b0])
    acc["indices"] = indices

static func _hand_cap(acc: Dictionary, ring: Dictionary,
        dir: Vector3, dist: float) -> void:
    # fan cap from a ring already lofted as last/first ring: caller
    # passes the ring dict + its start index via ring["start"]
    var segs := 16
    var start := int(ring["start"])
    var ci := _hand_push(acc, (ring["c"] as Vector3) + dir * dist, dir,
        Vector2(0.5, float(ring["v"])), ring["bw"])
    var indices: PackedInt32Array = acc["indices"]
    for si in range(segs):
        if dist >= 0.0:
            indices.append_array([ci, start + si, start + si + 1])
        else:
            indices.append_array([ci, start + si + 1, start + si])
    acc["indices"] = indices

static func _nail_patch(acc: Dictionary, p3: Vector3, tip: Vector3,
        dir: Vector3, s_ax: Vector3, p_ax: Vector3, hw: float,
        ht: float, bw: Array, flip := false) -> void:
    if flip:
        p_ax = -p_ax  # CA vitruvian bind basis z dorsal simt hai
    # curved nakhun dorsal distal par: 4 lambai x 3 chaudai grid,
    # kinare neechay ghumay, nok halki aagay
    var rows := 4
    var cols := 3
    var start := (acc["verts"] as PackedVector3Array).size()
    var a0 := p3 + dir * 0.003
    var a1 := p3 + (tip - p3) * 0.50
    for r in range(rows):
        var t := float(r) / float(rows - 1)
        var centre := a0.lerp(a1, t)
        var w := hw * (0.84 - 0.34 * t)
        for cix in range(cols):
            var u := float(cix) / float(cols - 1) * 2.0 - 1.0
            var lift := ht * (1.02 - 0.38 * u * u) * (1.0 - 0.25 * t)
            var p := centre + s_ax * (u * w) - p_ax * lift
            _hand_push(acc, p, -p_ax + s_ax * u * 0.4,
                Vector2(0.5 + u * 0.2, t), bw)
    var indices: PackedInt32Array = acc["indices"]
    for r in range(rows - 1):
        for cix in range(cols - 1):
            var q := start + r * cols + cix
            indices.append_array([q, q + cols, q + 1,
                q + 1, q + cols, q + cols + 1])
    acc["indices"] = indices

static func _hand_finish(merged: MeshInstance3D, acc: Dictionary,
        nail_acc: Dictionary, mat: StandardMaterial3D,
        nail_mat: StandardMaterial3D, applied: Array,
        node_name: String) -> void:
    var skel := merged.get_parent() as Skeleton3D
    if skel == null:
        return
    var mesh := ArrayMesh.new()
    for pair in [[acc, mat], [nail_acc, nail_mat]]:
        var a: Dictionary = pair[0]
        if (a["verts"] as PackedVector3Array).is_empty():
            continue
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = a["verts"]
        arrays[Mesh.ARRAY_NORMAL] = a["normals"]
        arrays[Mesh.ARRAY_TEX_UV] = a["uvs"]
        arrays[Mesh.ARRAY_BONES] = a["bones"]
        arrays[Mesh.ARRAY_WEIGHTS] = a["weights"]
        arrays[Mesh.ARRAY_INDEX] = a["indices"]
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
        var src: StandardMaterial3D = pair[1]
        if src:
            var dup := src.duplicate() as StandardMaterial3D
            dup.resource_name = src.resource_name
            dup.emission_enabled = true
            dup.emission = Color(1.0, 0.25, 0.15)
            dup.emission_energy_multiplier = 0.0
            dup.cull_mode = BaseMaterial3D.CULL_DISABLED
            mesh.surface_set_material(mesh.get_surface_count() - 1, dup)
            applied.append(dup)
    var mi := MeshInstance3D.new()
    mi.name = node_name
    mi.mesh = mesh
    mi.transform = merged.transform
    mi.skin = merged.skin
    mi.skeleton = merged.skeleton
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    mi.custom_aabb = merged.custom_aabb
    skel.add_child(mi)

static func _add_hand_mesh(merged: MeshInstance3D, character: int,
        mats: Dictionary, applied: Array, side: String,
        bind_of: Dictionary) -> void:
    var skel := merged.get_parent() as Skeleton3D
    if skel == null or merged.skin == null:
        return
    var joint := func(bone_name: String) -> Vector3:
        return merged.skin.get_bind_pose(
            int(bind_of[bone_name])).affine_inverse().origin
    var hand_name: String = "mixamorig_" + side + "Hand"
    if not bind_of.has(hand_name):
        return
    var hand_bi := int(bind_of[hand_name])
    var fore_bi := int(bind_of.get("mixamorig_" + side + "ForeArm", hand_bi))
    var wrist: Vector3 = joint.call(hand_name)
    # Mixamo hand basis: Y ungli simt, Z palm facing, X spread
    var basis := merged.skin.get_bind_pose(hand_bi).affine_inverse() \
        .basis.orthonormalized()
    var f_ax := basis.y.normalized()
    var p_ax := basis.z.normalized()
    var mid_name: String = hand_name + "Middle1"
    if not bind_of.has(mid_name):
        return
    var mid1: Vector3 = joint.call(mid_name)
    if f_ax.dot(mid1 - wrist) < 0.0:
        f_ax = -f_ax
        p_ax = -p_ax
    var s_ax := f_ax.cross(p_ax).normalized()
    p_ax = s_ax.cross(f_ax).normalized()
    var palm_len := wrist.distance_to(mid1)
    var idx1: Vector3 = joint.call(hand_name + "Index1")
    var pky1: Vector3 = joint.call(hand_name + "Pinky1")
    var thb1: Vector3 = joint.call(hand_name + "Thumb1")
    var thumb_sign := signf((thb1 - wrist).dot(s_ax))
    if thumb_sign == 0.0:
        thumb_sign = 1.0
    var half_w := clampf(idx1.distance_to(pky1) * 0.5 + 0.010, 0.030, 0.040)
    var acc := _hand_acc()
    var nail_acc := _hand_acc()
    # ---- palm solid: wrist (forearm ke andar) -> knuckle arc
    var palm_prof := [
        [-0.34, 0.72, 0.0170, 0.15], [-0.10, 0.80, 0.0160, 0.45],
        [0.16, 0.90, 0.0155, 0.85], [0.42, 0.99, 0.0150, 1.0],
        [0.68, 1.02, 0.0140, 0.75], [0.88, 1.00, 0.0128, 0.40],
        [1.00, 0.94, 0.0115, 0.15], [1.07, 0.84, 0.0095, 0.0]]
    var palm_rings: Array = []
    for i in range(palm_prof.size()):
        var pr: Array = palm_prof[i]
        var t := float(pr[0])
        var bw: Array = [[hand_bi, 1.0]]
        if i == 0:
            bw = [[fore_bi, 0.45], [hand_bi, 0.55]]
        elif i == 1:
            bw = [[fore_bi, 0.18], [hand_bi, 0.82]]
        palm_rings.append({"c": wrist + f_ax * (t * palm_len)
            + s_ax * (thumb_sign * 0.002 * float(pr[3])),
            "s": s_ax, "p": p_ax, "hw": half_w * float(pr[1]),
            "ht": float(pr[2]), "bw": bw,
            "v": clampf(t, 0.0, 1.0), "thenar": float(pr[3]),
            "thumb_sign": thumb_sign, "dorsal": 0.06})
    _hand_loft(acc, palm_rings)
    # ---- thenar mound: thumb base ki golai palm se juri hui
    var th_dir := (thb1 - wrist).normalized()
    var th_s := th_dir.cross(p_ax).normalized()
    var th_p := th_s.cross(th_dir).normalized()
    _hand_loft(acc, [
        {"c": wrist + f_ax * 0.012 + s_ax * (thumb_sign * half_w * 0.42)
            + p_ax * 0.004, "s": th_s, "p": th_p, "hw": 0.0155,
            "ht": 0.0115, "bw": [[hand_bi, 0.8],
            [int(bind_of[hand_name + "Thumb1"]), 0.2]], "v": 0.25,
            "thenar": 0.6, "thumb_sign": thumb_sign},
        {"c": wrist.lerp(thb1, 0.55) + p_ax * 0.003, "s": th_s,
            "p": th_p, "hw": 0.0140, "ht": 0.0105,
            "bw": [[hand_bi, 0.45],
            [int(bind_of[hand_name + "Thumb1"]), 0.55]], "v": 0.45,
            "thenar": 0.4, "thumb_sign": thumb_sign},
        {"c": thb1, "s": th_s, "p": th_p, "hw": 0.0115, "ht": 0.0095,
            "bw": [[int(bind_of[hand_name + "Thumb1"]), 1.0]], "v": 0.6}])
    # ---- ungliyan + angutha
    var base_pts := {}
    for finger in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
        var pts: Array = []
        var bis: Array = []
        for j in range(1, 4):
            var fn: String = hand_name + str(finger) + str(j)
            if not bind_of.has(fn):
                pts.clear()
                break
            pts.append(joint.call(fn))
            bis.append(int(bind_of[fn]))
        if pts.size() < 3:
            continue
        base_pts[finger] = pts[0]
        var hw0: float = {"Thumb": 0.0102, "Index": 0.0084,
            "Middle": 0.0089, "Ring": 0.0084, "Pinky": 0.0068}[finger]
        var dir2: Vector3 = (pts[2] - pts[1]).normalized()
        var tip: Vector3 = pts[2] + (pts[2] - pts[1]) * 0.85
        # rings: [centre, hw factor, dorsal bump, bw, v]
        var specs: Array = []
        var d01: Vector3 = (pts[1] - pts[0]).normalized()
        specs.append([pts[0] - d01 * 0.016, 1.22, 0.10,
            [[hand_bi, 0.55], [bis[0], 0.45]], 0.78])
        specs.append([pts[0], 1.14, 0.30, [[bis[0], 1.0]], 0.86])
        specs.append([pts[0].lerp(pts[1], 0.45), 0.94, 0.05,
            [[bis[0], 0.62], [bis[1], 0.38]], 0.30])
        specs.append([pts[1], 0.90, 0.22,
            [[bis[0], 0.25], [bis[1], 0.75]], 0.42])
        specs.append([pts[1].lerp(pts[2], 0.48), 0.86, 0.04,
            [[bis[1], 0.60], [bis[2], 0.40]], 0.58])
        specs.append([pts[2], 0.82, 0.16,
            [[bis[1], 0.22], [bis[2], 0.78]], 0.68])
        specs.append([pts[2].lerp(tip, 0.45), 0.76, 0.02,
            [[bis[2], 1.0]], 0.82])
        specs.append([pts[2].lerp(tip, 0.78), 0.62, 0.0,
            [[bis[2], 1.0]], 0.93])
        specs.append([tip, 0.40, 0.0, [[bis[2], 1.0]], 1.0])
        var rings: Array = []
        for i in range(specs.size()):
            var sp: Array = specs[i]
            var c: Vector3 = sp[0]
            var c_prev: Vector3 = specs[maxi(i - 1, 0)][0]
            var c_next: Vector3 = specs[mini(i + 1, specs.size() - 1)][0]
            var d := (c_next - c_prev).normalized()
            var fs := d.cross(p_ax)
            if fs.length() < 0.05:
                fs = s_ax
            fs = fs.normalized()
            var fp := fs.cross(d).normalized()
            rings.append({"c": c, "s": fs, "p": fp,
                "hw": hw0 * float(sp[1]), "ht": hw0 * 0.84 * float(sp[1]),
                "bw": sp[3], "v": float(sp[4]),
                "dorsal": float(sp[2])})
        var start0 := (acc["verts"] as PackedVector3Array).size()
        _hand_loft(acc, rings)
        var last_ring: Dictionary = rings[rings.size() - 1].duplicate()
        last_ring["start"] = start0 + (rings.size() - 1) * 17
        _hand_cap(acc, last_ring, dir2, 0.005)
        var ns := dir2.cross(p_ax)
        if ns.length() < 0.05:
            ns = s_ax
        ns = ns.normalized()
        var np := ns.cross(dir2).normalized()
        _nail_patch(nail_acc, pts[2], tip, dir2, ns, np, hw0 * 0.82,
            hw0 * 0.84, [[bis[2], 1.0]])
    # ---- webbing finger bases ke darmiyan
    var order := ["Index", "Middle", "Ring", "Pinky"]
    for i in range(order.size() - 1):
        if not (base_pts.has(order[i]) and base_pts.has(order[i + 1])):
            continue
        var a: Vector3 = base_pts[order[i]]
        var b: Vector3 = base_pts[order[i + 1]]
        var quad := [a - f_ax * 0.020 - p_ax * 0.003,
            b - f_ax * 0.020 - p_ax * 0.003,
            b + f_ax * 0.010 - p_ax * 0.001,
            a + f_ax * 0.010 - p_ax * 0.001]
        var start := (acc["verts"] as PackedVector3Array).size()
        for q in quad:
            _hand_push(acc, q, -p_ax, Vector2(0.25, 0.9), [[hand_bi, 1.0]])
        var indices: PackedInt32Array = acc["indices"]
        indices.append_array([start, start + 1, start + 2,
            start, start + 2, start + 3])
        acc["indices"] = indices
    var mat_key: String = "Char%dHand" % character
    _hand_finish(merged, acc, nail_acc, mats.get(mat_key, null),
        mats.get("CharNail", null), applied,
        "HandMesh" + ("L" if side == "Left" else "R"))

## Child CA nakhun chars 5-9 (GLB haath par nakhun nahi thay):
## distal joint par curved patch, sirf LOD0 doori par.
static func _add_nail_meshes(merged: MeshInstance3D,
        mats: Dictionary, applied: Array) -> void:
    var skel := merged.get_parent() as Skeleton3D
    if skel == null or merged.skin == null:
        return
    var bind_of := {}
    for bi in range(merged.skin.get_bind_count()):
        bind_of[merged.skin.get_bind_name(bi)] = bi
    for side in ["Left", "Right"]:
        var hand_name: String = "mixamorig_" + side + "Hand"
        if not bind_of.has(hand_name):
            continue
        var hand_bi := int(bind_of[hand_name])
        var basis := merged.skin.get_bind_pose(hand_bi).affine_inverse() \
            .basis.orthonormalized()
        var f_ax := basis.y.normalized()
        var p_ax := basis.z.normalized()
        var wrist: Vector3 = merged.skin.get_bind_pose(hand_bi) \
            .affine_inverse().origin
        var mid_name: String = hand_name + "Middle1"
        if bind_of.has(mid_name):
            var mid1: Vector3 = merged.skin.get_bind_pose(
                int(bind_of[mid_name])).affine_inverse().origin
            if f_ax.dot(mid1 - wrist) < 0.0:
                f_ax = -f_ax
                p_ax = -p_ax
        var nail_acc := _hand_acc()
        for finger in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
            var pts: Array = []
            var bis: Array = []
            for j in range(1, 4):
                var fn: String = hand_name + str(finger) + str(j)
                if not bind_of.has(fn):
                    pts.clear()
                    break
                pts.append(merged.skin.get_bind_pose(int(bind_of[fn]))
                    .affine_inverse().origin)
                bis.append(int(bind_of[fn]))
            if pts.size() < 3:
                continue
            var dir2: Vector3 = (pts[2] - pts[1]).normalized()
            var tip: Vector3 = pts[2] + (pts[2] - pts[1]) * 0.85
            var ns := dir2.cross(p_ax)
            if ns.length() < 0.05:
                continue
            ns = ns.normalized()
            var np := ns.cross(dir2).normalized()
            var hw0: float = 0.0072 if finger == "Thumb" else 0.0058
            _nail_patch(nail_acc, pts[2], tip, dir2, ns, np, hw0,
                0.0062, [[bis[2], 1.0]], true)
        var before := skel.get_child_count()
        _hand_finish(merged, _hand_acc(), nail_acc, null,
            mats.get("CharNail", null), applied,
            "NailMesh" + ("L" if side == "Left" else "R"))
        if skel.get_child_count() > before:
            var mi := skel.get_child(skel.get_child_count() - 1) \
                as MeshInstance3D
            if mi:
                mi.visibility_range_end = LOD1_BEGIN


## Collapse every visible skinned mesh (main body + equip variants:
## helmet/beard/hair/pads/...) into ONE skinned MeshInstance3D.
## Originals stay in the tree hidden so a re-apply (outfit change)
## can rebuild for the new look.
static func _merge_body(inst: Node, applied: Array,
        merged_name := "PerfMergedBody", strip_textures := false,
        cache_key := "", drop_forearm := false) -> MeshInstance3D:
    var skel: Skeleton3D = null
    var stack: Array = [inst]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is Skeleton3D:
            skel = n
            break
        for c in n.get_children():
            stack.append(c)
    if skel == null:
        return null
    for old_name in ["PerfMergedBody", "PerfMergedBodyLOD1",
            "PerfMergedBodyLOD2", "ForearmTubeL", "ForearmTubeR",
            "HandTubeL", "HandTubeR", "HandMeshL", "HandMeshR",
            "NailMeshL", "NailMeshR"]:
        var old := skel.get_node_or_null(old_name)
        if old:
            skel.remove_child(old)
            old.free()
    var sources: Array = []
    var main: MeshInstance3D = null
    for c in skel.get_children():
        if c is MeshInstance3D:
            var mi := c as MeshInstance3D
            if mi.skin != null and mi.visible and mi.mesh != null:
                sources.append(mi)
                if main == null or _surface_count(mi.mesh) > _surface_count(main.mesh):
                    main = mi
    if main == null or sources.size() < 2:
        return null
    var parts: Array = []
    var aabb := AABB()
    var first := true
    for mi in sources:
        # only same-skin, same-transform meshes can share skinning
        if mi.skin != main.skin or not mi.transform.is_equal_approx(main.transform):
            continue
        parts.append([mi, Transform3D.IDENTITY])
        var a: AABB = mi.get_aabb()
        aabb = a if first else aabb.merge(a)
        first = false
    if parts.size() < 2:
        return null
    var merged: MeshInstance3D = null
    if cache_key != "" and _body_mesh_cache.has(cache_key):
        merged = MeshInstance3D.new()
        merged.mesh = _body_mesh_cache[cache_key]
    else:
        if strip_textures:
            _strip_part_textures(parts)
        # snap 0.45 + aligned material params (see mats table): camo /
        # skin-paint / hair / plain (+ forearm skin when rolled) = 4-5
        # surfaces, down from 7-9. LOD2 stripped = 1 flat-tint surface.
        # Cached path passes no `applied`: bucket mats stay pristine in
        # the cache and each player gets duplicates below (hit-flash).
        var drop_bones := {}
        if drop_forearm and main.skin:
            for bi in range(main.skin.get_bind_count()):
                if "ForeArm" in main.skin.get_bind_name(bi) \
                        or "Hand" in main.skin.get_bind_name(bi):
                    drop_bones[bi] = true
        merged = _merge_parts(parts,
            [] if cache_key != "" else applied, 0.45, drop_bones)
        if merged != null and cache_key != "":
            _cache_put(_body_mesh_cache, cache_key,
                merged.mesh as ArrayMesh)
    if merged == null:
        return null
    if cache_key != "":
        for surf in range(_surface_count(merged.mesh)):
            var bm := merged.mesh.surface_get_material(surf)
            if bm is StandardMaterial3D:
                var dup := (bm as StandardMaterial3D).duplicate() \
                    as StandardMaterial3D
                merged.set_surface_override_material(surf, dup)
                applied.append(dup)
    for part in parts:
        (part[0] as MeshInstance3D).visible = false
    merged.name = merged_name
    merged.transform = main.transform
    merged.skin = main.skin
    merged.skeleton = main.skeleton
    merged.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    # content-v1 fix: parts' AABBs are in metres but the rig node is
    # cm-scale (0.01), so a metre custom_aabb shrank to ~2 cm at the
    # origin and the whole body culled whenever the feet left frame
    # (Q lobby/stand shots: cap+backpack+gun only). Express the AABB
    # in merged-local space by undoing the parent-chain transform.
    # BL fix: scale alone was not enough -- the rig basis also
    # rotates (local Y -> world Z, local Z -> world -Y), so the
    # scaled metre AABB put the height along world Z and capped
    # world Y at ~0.6 m; a close front camera aimed at the head
    # then culled the whole body (BJ helmet closeup: floating
    # helmet, no head). Map all 8 corners through the inverse
    # chain basis instead.
    var chain_basis := Basis.IDENTITY
    var anc: Node = skel
    while anc != null and anc != inst:
        if anc is Node3D:
            chain_basis = (anc as Node3D).transform.basis * chain_basis
        anc = anc.get_parent()
    var grown := aabb.grow(aabb.size.length() * 0.15)
    var inv_basis := chain_basis.inverse()
    var local_aabb := AABB()
    var first_corner := true
    for ci in range(8):
        var corner := grown.position + Vector3(
            grown.size.x if ci & 1 else 0.0,
            grown.size.y if ci & 2 else 0.0,
            grown.size.z if ci & 4 else 0.0)
        var local_corner := inv_basis * corner
        if first_corner:
            local_aabb = AABB(local_corner, Vector3.ZERO)
            first_corner = false
        else:
            local_aabb = local_aabb.expand(local_corner)
    merged.custom_aabb = local_aabb
    if merged_name == "PerfMergedBody":
        merged.visibility_range_end = LOD1_BEGIN
    skel.add_child(merged)
    return merged

## LOD2 (>16 m): drop textures, bake an average-colour tint per
## material into the vertex colours via albedo_color, so the whole
## body merges to ONE surface. Factors approximate each texture's
## average (camo olive, skin paint, hair strands).
static func _strip_part_textures(parts: Array) -> void:
    for part in parts:
        var mi: MeshInstance3D = part[0]
        for surf in range(_surface_count(mi.mesh)):
            var mat := mi.get_surface_override_material(surf)
            if mat == null:
                mat = mi.mesh.surface_get_material(surf)
            if not (mat is StandardMaterial3D):
                continue
            var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
            var avg := Color.WHITE
            if sm.albedo_texture:
                var tp := sm.albedo_texture.resource_path
                if "camo" in tp:
                    avg = Color(0.42, 0.46, 0.36)
                elif "mh_eye" in tp:
                    avg = Color(0.40, 0.30, 0.22)
                elif "mh_skin" in tp:
                    avg = Color(0.80, 0.63, 0.51)
                elif "char_face" in tp:
                    avg = Color(0.82, 0.66, 0.54)
                elif "skin_paint" in tp:
                    avg = Color(0.78, 0.62, 0.50)
                elif "hair" in tp:
                    avg = Color(0.30, 0.24, 0.19)
                elif "skin" in tp:
                    avg = Color(0.80, 0.64, 0.52)
                elif "char_denim" in tp:
                    avg = Color(0.22, 0.36, 0.58)
                elif "char_check" in tp:
                    avg = Color(0.52, 0.52, 0.52)
                elif "char_quilt" in tp or "char_cargo" in tp:
                    avg = Color(0.36, 0.40, 0.25)
                elif "char_navy" in tp:
                    avg = Color(0.14, 0.19, 0.33)
                elif "char_khaki" in tp:
                    avg = Color(0.64, 0.57, 0.41)
                elif "char_hoodie" in tp or "char_tee_black" in tp:
                    avg = Color(0.09, 0.09, 0.10)
                elif "char_tee_white" in tp or "char_sneaker_white" in tp:
                    avg = Color(0.93, 0.93, 0.91)
                elif "char_leather" in tp:
                    avg = Color(0.40, 0.26, 0.16)
                elif "char_sneaker_dark" in tp:
                    avg = Color(0.16, 0.16, 0.18)
            sm.albedo_color = sm.albedo_color * avg
            sm.albedo_texture = null
            sm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED  # v2.9 hair cards: no alpha tex at LOD2
            sm.normal_enabled = false
            sm.normal_texture = null
            sm.roughness = 0.9
            sm.metallic = 0.0
            sm.emission_enabled = true  # hit-flash still applies
            sm.emission = Color(1.0, 0.25, 0.15)
            sm.emission_energy_multiplier = 0.0
            mi.set_surface_override_material(surf, sm)

## v1.0.0 body LODs: Blender-decimated soldier copies
## (assets/models_v10/soldier_realistic_lod1/2.glb, ~54%/~29% tris,
## same node names/skin). Each is variant-toggled + material-overridden
## exactly like LOD0, merged, then re-parented onto the live skeleton
## (same bone names/binds) with visibility ranges. Merged meshes are
## cached per look signature; bucket materials are duplicated per
## player so hit-flash emission stays per-player.
static func _add_body_lods(inst: Node, lk: Dictionary, mats: Dictionary,
        applied: Array, variant: String, accent: Color) -> void:
    var skel: Skeleton3D = null
    var stack: Array = [inst]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is Skeleton3D:
            skel = n
            break
        for c in n.get_children():
            stack.append(c)
    if skel == null:
        return
    var lod0 := skel.get_node_or_null("PerfMergedBody") as MeshInstance3D
    if lod0 == null:
        return
    var sig := look_signature(variant, accent, lk, Color(0, 0, 0, 0)) \
        if int(lk.get("character", 1)) >= 1 \
        and int(lk.get("character", 1)) <= 9 else \
        "c%d|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s" % [
        int(lk.get("character", 1)), variant,
        accent.to_html(), String(lk.get("helmet_style", "")),
        (lk.get("helmet_color", Color(0, 0, 0, 0)) as Color).to_html(),
        String(lk.get("beard_style", "")), String(lk.get("jacket", "")),
        String(lk.get("sleeves", "")), str(bool(lk.get("pads", false))),
        str(bool(lk.get("gloves", false))), str(bool(lk.get("boots", false)))]
    for level in [1, 2]:
        var key := sig + "|lod" + str(level)
        var mesh: ArrayMesh = _lod_mesh_cache.get(key, null)
        if mesh == null:
            var ch_id := int(lk.get("character", 1))
            var lod_path := ("res://assets/models_v10/vitruvian_char%d_lod%d.glb"
                % [ch_id, level]) if ch_id >= 5 and ch_id <= 9 else \
                "res://assets/models_v10/soldier_realistic_lod%d.glb" % level
            var packed = load(lod_path)
            if packed == null:
                continue
            var lod_inst: Node3D = packed.instantiate()
            var lstack: Array = [lod_inst]
            while not lstack.is_empty():
                var ln: Node = lstack.pop_back()
                if ln is MeshInstance3D:
                    var lmi := ln as MeshInstance3D
                    lmi.visible = _variant_visible(String(lmi.name), lk)
                    _gate_deform(lmi, int(lk.get("character", 1)))
                    if lmi.mesh:
                        for s in range(_surface_count(lmi.mesh)):
                            var src := lmi.mesh.surface_get_material(s)
                            if src is StandardMaterial3D and mats.has(src.resource_name):
                                var dup: StandardMaterial3D = mats[src.resource_name].duplicate()
                                dup.resource_name = src.resource_name
                                dup.emission_enabled = true
                                dup.emission = Color(1.0, 0.25, 0.15)
                                dup.emission_energy_multiplier = 0.0
                                lmi.set_surface_override_material(s, dup)
                for c in ln.get_children():
                    lstack.append(c)
            var merged := _merge_body(lod_inst, [],
                "PerfMergedBodyLOD" + str(level), level == 2, "",
                int(lk.get("character", 1)) >= 1
                and int(lk.get("character", 1)) <= 4)
            if merged != null:
                mesh = merged.mesh as ArrayMesh
                while _lod_mesh_cache.size() >= 32:
                    _lod_mesh_cache.erase(_lod_mesh_cache.keys()[0])
                _lod_mesh_cache[key] = mesh
            lod_inst.free()
            if mesh == null:
                continue
        var mi := MeshInstance3D.new()
        mi.name = "PerfMergedBodyLOD" + str(level)
        mi.mesh = mesh
        mi.transform = lod0.transform
        mi.skin = lod0.skin
        mi.skeleton = lod0.skeleton
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
        mi.custom_aabb = lod0.custom_aabb
        mi.visibility_range_begin = LOD1_BEGIN if level == 1 else LOD2_BEGIN
        if level == 1:
            mi.visibility_range_end = LOD2_BEGIN
        for s in range(_surface_count(mesh)):
            var bm := mesh.surface_get_material(s)
            if bm is StandardMaterial3D:
                var dup := (bm as StandardMaterial3D).duplicate() as StandardMaterial3D
                mi.set_surface_override_material(s, dup)
                applied.append(dup)
        skel.add_child(mi)

## Merge gear holders into one MeshInstance3D per holder. Sway
## becomes one rigid sway per holder (eyelids + antenna keep their
## own meshes via perf_keep). Head gear is culled past 14 m and out
## of the shadow pass - the merged body+helmet carry the shadow.
## v2.1.0: vest + backpack share the Spine2 bone, so they merge into
## ONE mesh (shared camo/cloth buckets collapse: ~7 surfaces -> ~4,
## one rigid cloth sway for the whole torso kit). Culled past 25 m
## (pack silhouette + vest detail sub-pixel; LOD2 torso carries the
## read) and player.gd drops it from the shadow pass at body LOD2.
static func _merge_gear(gear: Dictionary, cache_key := "") -> void:
    if not gear.has("holders"):
        return
    var holders: Dictionary = gear["holders"]
    var sway_specs := {"vestpack": [0.7, 80.0, 0.35],
        "belt": [0.9, 75.0, 0.5]}
    # [merge_name, [holder names...]] - vest+pack first (same bone)
    var jobs: Array = [["vestpack", ["vest", "pack"]],
        ["belt", ["belt"]], ["head", ["head"]]]
    for job in jobs:
        var hname: String = job[0]
        var parts: Array = []
        var anchor: Node3D = null
        for src_name in job[1]:
            if not holders.has(src_name):
                continue
            var holder: Node3D = holders[src_name]
            if anchor == null:
                anchor = holder
            # part transforms re-based into the anchor holder's space
            var rebase: Transform3D = anchor.transform.affine_inverse() \
                * holder.transform
            var stack: Array = [[holder, rebase]]
            while not stack.is_empty():
                var item = stack.pop_back()
                var n: Node = item[0]
                var xf: Transform3D = item[1]
                if n != holder and n is Node3D:
                    xf = xf * (n as Node3D).transform
                if n is MeshInstance3D and n != holder \
                        and not n.has_meta("perf_keep"):
                    parts.append([n, xf])
                    continue
                for c in n.get_children():
                    stack.append([c, xf])
        if anchor == null or parts.size() < 2:
            continue
        var gkey: String = cache_key + "|" + hname if cache_key != "" else ""
        var merged: MeshInstance3D = null
        if gkey != "" and _gear_mesh_cache.has(gkey):
            # merge skipped; parts below are still built by
            # _attach_gear and freed here (primitive construction is
            # the remaining per-spawn gear cost, see v1.2.0 report)
            merged = MeshInstance3D.new()
            merged.mesh = _gear_mesh_cache[gkey]
        else:
            merged = _merge_parts(parts, [], 0.35)
            if merged != null and gkey != "":
                _cache_put(_gear_mesh_cache, gkey,
                    merged.mesh as ArrayMesh, 128)
        if merged == null:
            continue
        for part in parts:
            var mi: MeshInstance3D = part[0]
            mi.get_parent().remove_child(mi)
            mi.free()
        merged.name = "PerfMergedGear"
        merged.set_meta("gear_kind", hname)
        if hname == "belt":
            # inside the body shadow silhouette already; pouches/hem
            # are sub-pixel past LOD2 range
            merged.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            merged.visibility_range_end = LOD2_BEGIN
        if hname == "head":
            merged.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            merged.visibility_range_end = 30.0  # v2.5 helmet/cap silhouette
        if hname == "vestpack":
            merged.visibility_range_end = 25.0
        anchor.add_child(merged)
        if sway_specs.has(hname):
            var sp: Array = sway_specs[hname]
            gear["sway"].append([merged, sp[0], sp[1], sp[2]])
    # drop sway specs whose part was merged away
    var kept: Array = []
    for spec in gear.get("sway", []):
        if is_instance_valid(spec[0]):  # merged-away parts were freed
            kept.append(spec)
    gear["sway"] = kept

# ---------------- idle life + cloth secondary motion ----------------
class LifeRig:
    extends Node3D
    # Fed by player.gd / character_preview.gd; defaults auto-derive from
    # world motion so lobby + bots + remote puppets all feel alive.
    var lobby := false
    var character := 1  # v3.3 per-sheet idle stance
    var alive := true
    var aiming := false
    var stance := "stand"
    var state_speed := -1.0  # <0 = measure from world movement
    var move_local := Vector2.ZERO  # v3.1 body-space vel (x strafe, y back)
    var sprinting := false
    var debug_look := Vector2(999, 999)  # QA override (yaw, pitch)
    var debug_blink := false  # QA: hold eyes closed
    var grip_left := 1.0   # v3.6 per-hand curl factor (preview relaxed)
    var grip_right := 1.0
    var grip_index_right := 1.0  # child AQ: melee index wraps too
    var debug_inspect := false

    var _skel: Skeleton3D
    var _parts: Array = []  # [node, amp, stiffness, phase, base_pos, base_rot, offset, vel]
    var _eyelids: Array = []
    var _bone_head := -1
    var _bone_neck := -1
    var _bone_spine2 := -1
    var _bone_hips := -1
    var _bone_lfore := -1
    var _bone_rfore := -1
    var _bone_rarm := -1
    var _bone_larm := -1
    var _shift := 0.0  # v1.7 lobby weight-shift state (-1..1)
    var _stance_extra := Vector3.ZERO  # v3.3 [hip_shift, head_tilt, head_pitch]
    var _shift_target := 0.0
    var _shift_timer := 3.0
    var _bone_rhand := -1
    var _bone_lhand := -1
    var _bone_spine := -1
    var _bone_lupleg := -1
    var _bone_rupleg := -1
    var _bone_lshoulder := -1
    var _bone_rshoulder := -1
    var _bone_ltoe := -1
    var _bone_rtoe := -1
    var _plant_lift := 0.0  # child P foot-plant hips lift (m)
    var _fingers: Array = []  # [bone, grip_curl_rad, axis] v1.3 grip pose
    var _grip_f := 0.8  # smoothed grip tightness 0..1
    var _applied := {}  # bone -> [base_quat, applied_quat]
    var _applied_pos := {}
    var _applied_scale := {}
    var _prev_pos := Vector3.ZERO
    var _prev_vel := Vector3.ZERO
    var _prev_yaw := 0.0
    var _yaw_rate := 0.0
    var _has_prev := false
    var _t := 0.0
    var _breath := 0.0
    var _step := 0.0
    var _look := Vector2.ZERO
    var _look_target := Vector2.ZERO
    var _look_timer := 1.2
    var _blink_timer := 2.0
    var _blink_phase := -1.0
    var _lid_close := 0.0
    var _inspect_timer := 5.0
    var _shadow_sweep_t := 0.0
    var _inspect_phase := -1.0
    var _rng := RandomNumberGenerator.new()

    func setup(skel: Skeleton3D, gear: Dictionary, p_lobby: bool) -> void:
        _skel = skel
        lobby = p_lobby
        process_priority = 100  # after AnimationPlayer (0), before preview gun (110)
        _rng.randomize()
        _t = _rng.randf() * 20.0
        _blink_timer = _rng.randf_range(0.8, 3.2)
        _look_timer = _rng.randf_range(0.6, 2.4)
        _inspect_timer = _rng.randf_range(3.5, 7.0)
        for spec in gear.get("sway", []):
            var node: Node3D = spec[0]
            _parts.append([node, float(spec[1]), float(spec[2]), float(spec[3]),
                node.position, node.rotation, Vector3.ZERO, Vector3.ZERO])
        _eyelids = gear.get("eyelids", [])
        _bone_head = skel.find_bone("mixamorig_Head")
        _bone_neck = skel.find_bone("mixamorig_Neck")
        _bone_spine2 = skel.find_bone("mixamorig_Spine2")
        _bone_hips = skel.find_bone("mixamorig_Hips")
        _bone_lfore = skel.find_bone("mixamorig_LeftForeArm")
        _bone_rfore = skel.find_bone("mixamorig_RightForeArm")
        _bone_rarm = skel.find_bone("mixamorig_RightArm")
        _bone_larm = skel.find_bone("mixamorig_LeftArm")
        _bone_rhand = skel.find_bone("mixamorig_RightHand")
        _bone_lhand = skel.find_bone("mixamorig_LeftHand")
        _bone_spine = skel.find_bone("mixamorig_Spine")
        _bone_lupleg = skel.find_bone("mixamorig_LeftUpLeg")
        _bone_rupleg = skel.find_bone("mixamorig_RightUpLeg")
        _bone_lshoulder = skel.find_bone("mixamorig_LeftShoulder")
        _bone_rshoulder = skel.find_bone("mixamorig_RightShoulder")
        _bone_ltoe = skel.find_bone("mixamorig_LeftToeBase")
        _bone_rtoe = skel.find_bone("mixamorig_RightToeBase")
        # v1.3 grip pose: every finger joint gets a base curl so the hands
        # visibly wrap the pistol grip / fore-grip in close-up (mocap clips
        # leave fingers near-straight). Right index stays loose on the
        # trigger; thumbs wrap the far side on a different axis.
        for side_name in ["Left", "Right"]:
            for finger in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
                for joint in range(1, 4):
                    var b := skel.find_bone("mixamorig_" + side_name
                        + "Hand" + finger + str(joint))
                    if b < 0:
                        continue
                    # v3.6 natural curl: proximal-led, distal loose,
                    # pinky wraps more, index less (was uniform claw)
                    # child AI tube-finger wrap: old sum 1.20 rad
                    # x grip 0.8 x factor 1.4 = ~82deg total, so
                    # tube fingers splayed beside the handle
                    # instead of wrapping it (AF honest gap).
                    # Sum now 1.95 rad -> ~130deg on a grip,
                    # ~89deg ready, ~27deg hanging (factor 0.3).
                    var curl: float = [0.85, 0.85, 0.45][joint - 1]
                    if side_name == "Right":
                        # child AQ: 1.22 was compensating for the
                        # wrong curl sign (below); with the sign
                        # fixed it would claw through the handle
                        curl *= 0.98
                    curl *= {"Index": 0.86, "Middle": 1.0, "Ring": 1.06,
                        "Pinky": 1.16}.get(finger, 1.0)
                    if side_name == "Right" and finger == "Index":
                        curl = [0.48, 0.55, 0.32][joint - 1]  # trigger finger, still wraps a melee handle (AI)
                    elif finger == "Thumb":
                        curl = [0.42, 0.36, 0.18][joint - 1]  # child AI thumb closes over fingers
                        if side_name == "Right":
                            # child AU thumb wrap (sweep-measured,
                            # logs/au-hands-sweep2.log): AQ curl x1.35
                            # on a pure BACK axis left the tip 43-55mm
                            # off the grip axis, bend ~40deg -- flexion
                            # alone never opposes the thumb across the
                            # grip. Axis tilt (below) + curl x1.92 puts
                            # the tip 22-30mm from the axis on viper/
                            # machete/pan/pistol, bend 56-63deg.
                            curl *= 1.92
                        else:
                            # child BE tradeoff: BA uniform x1.45 gave
                            # stand 44mm / lobby 41mm. Proximal less,
                            # distal more opposition -- tip wraps the
                            # fore-grip without over-curling the base.
                            curl *= [1.28, 1.52, 1.78][joint - 1]  # BE final; BQ redistribution [1.18,1.50,1.95] stand 41mm magar lobby 44mm (BM 42) -- lobby regress, revert
                    elif side_name == "Left":
                        # CA finger wrap sweep (v71ca): 0.90 par tips
                        # axis se Ind53/Mid27/Rin27mm (oopar rakhi
                        # ungliyan); 1.00 par Ind~35/Mid~11/Rin~14
                        # -- handguard lapet-ti hain, claw nahi.
                        curl *= 1.00
                    # child AQ melee-wrap root cause: one curl
                    # axis for both hands. Mixamo finger bones are
                    # mirrored, so RIGHT on the right hand hyperextended
                    # the fingers straight (AQ harness bend 1-23deg,
                    # tips 85-122mm off the handle axis) while the
                    # left wrapped (bend 65-89deg). Mirror the axis.
                    var axis := Vector3.RIGHT
                    if finger == "Thumb":
                        # child AU opposition tilt: thumb flexes in a
                        # plane angled 23deg toward the fingers, not
                        # straight back; mirrored with the axis below
                        # so both thumbs oppose across their grip.
                        # child BA: left thumb opposition tilt
                        # stronger (handguard fatter, tip sat
                        # 40/54mm off axis); right AU tilt kept
                        var tilt := 0.62 if side_name == "Left" else 0.42  # BE; BI 0.58 + BM 0.66 reverted
                        if side_name == "Left":
                            # CA opposition sweep (v71ca, 48 combos
                            # measured): sirf RIGHT tilt se thumb tip
                            # axis se 42mm hawa mein tha. Axis mein
                            # UP ka negative hissa thumb ko palm ke
                            # paar oppose karta hai (asal opposition
                            # roll): tilt 1.15 / up -0.12 tip ko
                            # ~20mm par lata hai (handguard radius),
                            # bend ~53deg barqarar. 9-13mm walay
                            # combos tip ko guard ke andar ghusa
                            # detay thay, is liye nahi liye.
                            axis = (Vector3.FORWARD
                                + Vector3.RIGHT * 1.15
                                - Vector3.UP * 0.12).normalized()
                        else:
                            axis = (Vector3.FORWARD
                                + Vector3.RIGHT * tilt).normalized()
                    if side_name == "Right":
                        axis = -axis
                    _fingers.append([b, curl, axis, side_name, finger])

    func set_state(speed: float, p_stance: String, p_alive: bool, p_aiming: bool) -> void:
        state_speed = speed
        stance = p_stance
        alive = p_alive
        aiming = p_aiming

    func set_move_state(p_move_local: Vector2, p_sprinting: bool) -> void:
        move_local = p_move_local
        sprinting = p_sprinting

    # Bone-pose offset that never accumulates: if the animation rewrote the
    # pose since last frame it becomes the new base; if the pose is exactly
    # what we applied (clip finished/paused), the stored base is reused.
    func _offset_bone(bone: int, offset: Quaternion) -> void:
        if bone < 0:
            return
        var cur := _skel.get_bone_pose_rotation(bone)
        var base := cur
        if _applied.has(bone):
            var rec: Array = _applied[bone]
            if absf(cur.dot(rec[1])) > 0.99999:
                base = rec[0]
        var applied := base * offset
        _skel.set_bone_pose_rotation(bone, applied)
        _applied[bone] = [base, applied]

    func _offset_bone_pos(bone: int, offset: Vector3) -> void:
        if bone < 0:
            return
        var cur := _skel.get_bone_pose_position(bone)
        var base := cur
        if _applied_pos.has(bone):
            var rec: Array = _applied_pos[bone]
            if cur.distance_to(rec[1]) < 0.0001:
                base = rec[0]
        var applied := base + offset
        _skel.set_bone_pose_position(bone, applied)
        _applied_pos[bone] = [base, applied]

    func _offset_bone_scale(bone: int, mult: Vector3) -> void:
        if bone < 0:
            return
        var cur := _skel.get_bone_pose_scale(bone)
        var base := cur
        if _applied_scale.has(bone):
            var rec: Array = _applied_scale[bone]
            if cur.distance_to(rec[1]) < 0.0001:
                base = rec[0]
        var applied := Vector3(base.x * mult.x, base.y * mult.y, base.z * mult.z)
        _skel.set_bone_pose_scale(bone, applied)
        _applied_scale[bone] = [base, applied]

    func _process(delta: float) -> void:
        if _skel == null or not is_instance_valid(_skel):
            return
        # v0.9.0 shadow audit: the held gun (~13 surfaces) and nameplate
        # are siblings of the model, rebuilt on weapon switch by
        # player.gd - keep them out of the shadow pass (body + backpack
        # carry the readable shadow; gun shadow is sub-pixel at
        # Balanced shadow resolution). Sweep is cheap and infrequent.
        _shadow_sweep_t -= delta
        if _shadow_sweep_t <= 0.0 and not lobby:
            _shadow_sweep_t = 0.75
            var owner_node := get_parent()
            if owner_node and owner_node.get_parent():
                var root_node := owner_node.get_parent()
                var stack: Array = [root_node]
                while not stack.is_empty():
                    var n: Node = stack.pop_back()
                    if n == owner_node:
                        continue
                    if n is GeometryInstance3D:
                        (n as GeometryInstance3D).cast_shadow = \
                            GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                        if String(n.name).begins_with("attach_"):
                            (n as GeometryInstance3D).visibility_range_end = 25.0
                        elif n is Label3D:
                            (n as GeometryInstance3D).visibility_range_end = 40.0
                    for c in n.get_children():
                        stack.append(c)
        delta = clampf(delta, 0.0, 0.05)
        if delta <= 0.0:
            return
        _t += delta
        # ---- measure world motion (speed / acceleration / turning)
        var pos := global_position
        var fwd := global_transform.basis.z
        fwd.y = 0.0
        fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
        var right := Vector3(-fwd.z, 0, fwd.x)
        var yaw_now := atan2(fwd.x, fwd.z)
        var vel := Vector3.ZERO
        var accel := Vector3.ZERO
        if _has_prev:
            vel = (pos - _prev_pos) / delta
            vel.y = 0.0
            if vel.length() > 12.0:
                vel = Vector3.ZERO  # teleport / respawn: no cloth explosion
            accel = (vel - _prev_vel) / delta
            if accel.length() > 26.0:
                accel = accel.normalized() * 26.0
            _yaw_rate = lerpf(_yaw_rate, wrapf(yaw_now - _prev_yaw, -PI, PI) / delta, delta * 8.0)
        _prev_pos = pos
        _prev_vel = vel
        _prev_yaw = yaw_now
        _has_prev = true
        var speed := state_speed if state_speed >= 0.0 else vel.length()
        var move_f := clampf(speed / 4.5, 0.0, 1.3)
        var idle_f := clampf(1.0 - speed / 0.55, 0.0, 1.0) if alive else 0.0
        if stance == "prone":
            idle_f *= 0.45
        # ---- breathing (chest swell; faster/deeper running, shallow aiming)
        var breath_rate := 0.22 + move_f * 0.30
        var breath_amp := 1.0
        if aiming:
            breath_rate = 0.15
            breath_amp = 0.45
        if not alive:
            breath_amp = 0.0
        _breath += delta * TAU * breath_rate
        var b := sin(_breath) * breath_amp
        _offset_bone_scale(_bone_spine2,
            Vector3(1.0 + 0.016 * b, 1.0 + 0.005 * b, 1.0 + 0.026 * b))
        # ---- weight shift while standing idle (hips sway, cm units)
        # v1.7: plus an occasional deliberate shift onto one leg in the
        # lobby (target flips every few seconds, hips ease across)
        if lobby and alive:
            _shift_timer -= delta
            if _shift_timer <= 0.0:
                _shift_timer = _rng.randf_range(3.5, 7.0)
                _shift_target = _rng.randf_range(-1.0, 1.0)
            _shift = lerpf(_shift, _shift_target, 1.0 - exp(-delta * 1.4))
        # child P foot-plant: vitruvian clips sink the toe bone to
        # -0.108 (run) / -0.177 (crouch) in model space (measured);
        # player.gd ground lift covers idle/walk only. Raise the
        # hips just enough to plant the lower toe, capped so the
        # crouch silhouette stays low; fast attack, slow release.
        var plant_want := 0.0
        if character >= 5 and alive and stance != "prone" \
                and _bone_ltoe >= 0 and _bone_rtoe >= 0:
            var toe_rel := minf(
                (_skel.global_transform
                    * _skel.get_bone_global_pose(_bone_ltoe)).origin.y,
                (_skel.global_transform
                    * _skel.get_bone_global_pose(_bone_rtoe)).origin.y) \
                - global_position.y + _plant_lift
            var cap := 0.115 if stance == "crouch" else 0.078
            plant_want = clampf(-0.020 - toe_rel, 0.0, cap)
        if plant_want > _plant_lift:
            _plant_lift = lerpf(_plant_lift, plant_want,
                1.0 - exp(-delta * 18.0))
        else:
            _plant_lift = lerpf(_plant_lift, plant_want,
                1.0 - exp(-delta * 5.0))
        if stance == "stand":
            var shift := sin(_t * 0.42) * 1.35 * idle_f \
                + _shift * 2.1 * idle_f * (1.0 if lobby else 0.0)
            _offset_bone_pos(_bone_hips,
                Vector3(shift + _stance_extra.x, -absf(cos(_t * 0.42)) * 0.55 * idle_f
                    - absf(_stance_extra.x) * 0.35 * idle_f
                    - absf(_shift) * 0.7 * idle_f
                    + _plant_lift * 100.0, 0))
        elif _plant_lift > 0.0005:
            _offset_bone_pos(_bone_hips,
                Vector3(0, _plant_lift * 100.0, 0))
        # ---- v3.3 sheet stance/body language (idle stand only):
        # 1 squared athletic, 2 heavy relaxed rounded, 3 hip-cocked
        # weight on one leg chin up, 4 youthful slight slouch + head tilt.
        # [hip_roll, hip_shift, spine_lean, spine_roll, shoulder_drop,
        #  shoulder_roll_fwd, leg_spread, head_tilt, head_pitch]
        if stance == "stand" and alive and idle_f > 0.01:
            var st: Array = {
                1: [0.010, 0.4, -0.020, 0.0, 0.010, -0.020, 0.020, 0.0, -0.010],
                2: [0.020, 0.6, 0.055, 0.010, 0.045, 0.075, 0.045, 0.015, 0.045],
                3: [0.075, 1.9, -0.030, -0.045, 0.030, -0.010, 0.010, -0.030, -0.045],
                4: [0.035, 0.9, 0.045, 0.025, 0.055, 0.045, 0.005, 0.055, 0.020],
                5: [0.015, 0.5, -0.010, 0.0, 0.020, -0.010, 0.025, 0.0, -0.005],
            }.get(character, [0, 0, 0, 0, 0, 0, 0, 0, 0])
            var w := idle_f * (1.0 if lobby else 0.55)
            _offset_bone(_bone_hips, Quaternion(Vector3.FORWARD, float(st[0]) * w))
            _stance_extra = Vector3(float(st[1]) * w, float(st[7]) * w,
                float(st[8]) * w)
            _offset_bone(_bone_spine, Quaternion(Vector3.RIGHT, float(st[2]) * w)
                * Quaternion(Vector3.FORWARD, float(st[3]) * w))
            _offset_bone(_bone_lshoulder, Quaternion(Vector3.FORWARD, float(st[4]) * w)
                * Quaternion(Vector3.UP, float(st[5]) * w))
            _offset_bone(_bone_rshoulder, Quaternion(Vector3.FORWARD, -float(st[4]) * w)
                * Quaternion(Vector3.UP, -float(st[5]) * w))
            _offset_bone(_bone_lupleg, Quaternion(Vector3.FORWARD, float(st[6]) * w))
            _offset_bone(_bone_rupleg, Quaternion(Vector3.FORWARD, -float(st[6]) * w))
        else:
            _stance_extra = Vector3.ZERO
        # ---- head look-around: neck + head share yaw/pitch (up & down)
        _look_timer -= delta
        if _look_timer <= 0.0:
            _look_timer = _rng.randf_range(2.2, 5.0)
            var yaw_amp := 0.55 if lobby else 0.34
            var pitch_amp := 0.30 if lobby else 0.20
            if stance == "crouch":
                yaw_amp *= 0.75
            if _rng.randf() < 0.30:
                _look_target = Vector2.ZERO  # back to centre / at the gun line
            else:
                _look_target = Vector2(
                    _rng.randf_range(-yaw_amp, yaw_amp),
                    _rng.randf_range(-pitch_amp * 0.75, pitch_amp))
        var look_want := _look_target * idle_f
        if aiming or stance == "prone" or not alive:
            look_want = Vector2.ZERO
        # lobby gun-inspect: periodic glance down at the weapon
        var inspect_env := 0.0
        if lobby and alive:
            if debug_inspect:
                inspect_env = 1.0
            else:
                _inspect_timer -= delta
                if _inspect_timer <= 0.0 and _inspect_phase < 0.0:
                    _inspect_phase = 0.0
                if _inspect_phase >= 0.0:
                    _inspect_phase += delta / 2.4
                    inspect_env = sin(clampf(_inspect_phase, 0.0, 1.0) * PI)
                    if _inspect_phase >= 1.0:
                        _inspect_phase = -1.0
                        _inspect_timer = _rng.randf_range(12.0, 18.0)
            look_want = look_want.lerp(Vector2(-0.18, 0.40), inspect_env)
        if debug_look.x < 900.0:
            look_want = debug_look
        _look = _look.lerp(look_want, 1.0 - exp(-delta * 3.2))
        var head_pitch := _look.y + _stance_extra.z / 0.58
        var head_roll := sin(_t * 0.55) * 0.018 * idle_f + _stance_extra.y
        if speed > 0.4 and alive:  # head stabilisation bob while moving
            head_pitch += sin(_step * 2.0) * 0.009 * move_f  # v1.3 subtle
        _offset_bone(_bone_neck, Quaternion(Vector3.UP, _look.x * 0.42)
            * Quaternion(Vector3.RIGHT, head_pitch * 0.42))
        _offset_bone(_bone_head, Quaternion(Vector3.UP, _look.x * 0.58)
            * Quaternion(Vector3.RIGHT, head_pitch * 0.58)
            * Quaternion(Vector3.FORWARD, head_roll))
        # ---- hand / finger micro-movement (grip fidget, inspect roll)
        var fidget := (0.35 + 0.65 * idle_f) if alive else 0.0
        if aiming:
            fidget *= 0.35
        _offset_bone(_bone_rhand, Quaternion(Vector3.RIGHT, sin(_t * 1.15) * 0.022 * fidget)
            * Quaternion(Vector3.FORWARD, cos(_t * 0.9) * 0.018 * fidget))
        _offset_bone(_bone_lhand, Quaternion(Vector3.RIGHT, cos(_t * 1.3 + 1.0) * 0.026 * fidget)
            * Quaternion(Vector3.UP, inspect_env * 0.22))
        if inspect_env > 0.01:
            # v1.7 gun inspection: both forearms lift/roll the weapon
            # up toward the chest and the spine turns it side-on, so
            # the gesture reads at lobby distance (was head-glance only)
            _offset_bone(_bone_lfore, Quaternion(Vector3.RIGHT, inspect_env * 0.42)
                * Quaternion(Vector3.UP, inspect_env * 0.18))
            _offset_bone(_bone_rfore, Quaternion(Vector3.RIGHT, inspect_env * 0.30))
            _offset_bone(_bone_rarm, Quaternion(Vector3.FORWARD, inspect_env * 0.14))
            _offset_bone(_bone_larm, Quaternion(Vector3.FORWARD, -inspect_env * 0.10))
            _offset_bone(_bone_spine2, Quaternion(Vector3.UP, -inspect_env * 0.16)
                * Quaternion(Vector3.RIGHT, inspect_env * 0.10))
        # grip tightens in ADS/fire, relaxes a touch at ready idle, opens
        # on death; micro-fidget rides on top of the base curl
        var grip_want := 0.80
        if aiming:
            grip_want = 0.98
        elif lobby:
            grip_want = 0.86
        if not alive:
            grip_want = 0.25
        _grip_f = lerpf(_grip_f, grip_want, delta * 6.0)
        for i in range(_fingers.size()):
            var spec: Array = _fingers[i]
            var side_f := grip_left if String(spec[3]) == "Left" else grip_right
            if String(spec[3]) == "Right" and String(spec[4]) == "Index":
                side_f *= grip_index_right  # child AQ melee index
            # fidget phase per finger (not per joint — joint ripple = claw)
            var phase := float(["Index", "Middle", "Ring", "Pinky",
                "Thumb"].find(String(spec[4]))) * 0.9
            var curl: float = float(spec[1]) * _grip_f * side_f \
                + sin(_t * 1.6 + phase) * 0.012 * fidget
            _offset_bone(int(spec[0]), Quaternion(spec[2], curl))
        # ---- v3.1 movement life: arm pump + torso/hip counter-rotation.
        # Mocap owns the legs; this layers the PUBG upper-body read on
        # top: sprint = big alternating pump (gun hand carries the gun
        # with it, support hand stays IK-planted on the fore-grip),
        # run = smaller pump, strafe = torso twists toward travel with
        # hips countering, backpedal = guard up. Aiming damps it right
        # down (gun stays on the aim line). One _offset_bone call per
        # bone here; lobby inspect (speed 0) never reaches this block.
        if alive and not lobby and speed > 0.8 and stance != "prone":
            var pump_amp := 0.0
            if sprinting:
                pump_amp = 0.21
            elif speed > 3.2:
                pump_amp = 0.11
            elif speed > 1.6:
                pump_amp = 0.06
            if aiming:
                pump_amp *= 0.25
            if stance == "crouch":
                pump_amp *= 0.55
            var swing := sin(_step) * pump_amp
            if pump_amp > 0.003:
                _offset_bone(_bone_rarm, Quaternion(Vector3.RIGHT, swing)
                    * Quaternion(Vector3.FORWARD, -swing * 0.35))
                _offset_bone(_bone_larm, Quaternion(Vector3.RIGHT, -swing)
                    * Quaternion(Vector3.FORWARD, swing * 0.35))
                _offset_bone(_bone_rfore,
                    Quaternion(Vector3.RIGHT, -absf(swing) * 0.55))
                _offset_bone(_bone_lfore,
                    Quaternion(Vector3.RIGHT, -absf(swing) * 0.55))
            var twist := clampf(move_local.x * 0.055, -0.26, 0.26)
            if aiming:
                twist *= 0.4
            var counter := sin(_step) * (0.075 if sprinting else 0.045) \
                * clampf(speed / 4.5, 0.0, 1.0)
            if aiming:
                counter *= 0.35
            _offset_bone(_bone_spine2, Quaternion(Vector3.UP, twist + counter)
                * Quaternion(Vector3.RIGHT,
                    (0.06 if sprinting else 0.0) - absf(sin(_step)) * 0.018 * move_f))
            _offset_bone(_bone_hips, Quaternion(Vector3.UP, -counter * 0.8)
                * Quaternion(Vector3.FORWARD,
                    cos(_step) * 0.035 * move_f))
        # ---- blinking (eyelid meshes); eyes close on death
        if alive:
            _blink_timer -= delta
            if _blink_timer <= 0.0 and _blink_phase < 0.0:
                _blink_phase = 0.0
                _blink_timer = _rng.randf_range(2.1, 5.2)
            if _blink_phase >= 0.0:
                _blink_phase += delta / 0.21
                _lid_close = sin(clampf(_blink_phase, 0.0, 1.0) * PI)
                if _blink_phase >= 1.0:
                    _blink_phase = -1.0
                    _lid_close = 0.0
        else:
            _lid_close = lerpf(_lid_close, 1.0, delta * 2.5)
        if debug_blink:
            _lid_close = 1.0
        for spec in _eyelids:
            var lid: Node3D = spec[0]
            if is_instance_valid(lid):
                lid.scale = Vector3(spec[2].x, lerpf(spec[2].y, float(spec[3]), _lid_close), spec[2].z)
                lid.position = Vector3(spec[1].x, lerpf(spec[1].y, spec[1].y - float(spec[4]), _lid_close), spec[1].z)
        # ---- cloth / gear secondary motion (spring lag)
        if speed > 0.35 and alive:
            _step += delta * (3.1 + speed * 1.30)
        var fwd_acc := accel.dot(fwd)
        var side_acc := accel.dot(right)
        var bounce := absf(sin(_step)) * move_f if alive else 0.0
        for spec in _parts:
            var node: Node3D = spec[0]
            if not is_instance_valid(node):
                continue
            var amp: float = spec[1]
            var stiff: float = spec[2]
            var phase: float = spec[3]
            var target := Vector3(
                clampf(-fwd_acc * 0.014, -0.17, 0.17) * amp
                    + sin(_step + phase) * 0.070 * move_f * amp  # v2.1 sprint cloth read
                    + sin(_t * 1.7 + phase) * 0.006 * idle_f * amp,
                clampf(_yaw_rate * 0.030, -0.12, 0.12) * amp,
                clampf(side_acc * 0.014 + _yaw_rate * 0.055, -0.19, 0.19) * amp
                    + cos(_step + phase) * 0.052 * move_f * amp)
            if stance == "prone":
                target *= 0.45
            var offset: Vector3 = spec[6]
            var svel: Vector3 = spec[7]
            svel += ((target - offset) * stiff
                - svel * 2.0 * sqrt(stiff) * 0.52) * delta
            offset += svel * delta
            spec[6] = offset
            spec[7] = svel
            node.rotation = spec[5] + offset
            node.position = spec[4] + Vector3(0, bounce * 0.012 * amp, 0)

# ---------------- upper-body animation layer (v0.7.0) ----------------
class UpperBodyLayer:
    extends Node3D
    # Bone-mask overlay: reload/throw clips drive ONLY the upper body
    # (spine chain, neck/head, shoulders, arms, hands, fingers) while the
    # base AnimationPlayer clip keeps owning hips/legs — so a crouch,
    # prone or moving reload/throw no longer pops the whole body into
    # the standing clip. Standing-still reload/throw still use the full
    # clip (player.gd decides). Weight fades in/out (no pop at either
    # end) and the clip is time-scaled to the gameplay duration.
    # Runs after AnimationPlayer, before LifeRig (priority 100), so
    # breathing/head-life offsets compose on top of the layered pose.
    var _skel: Skeleton3D
    var _anim: AnimationPlayer
    var _tracks := {}  # clip name -> [{bone, rot_track, pos_track}]
    var _clip := ""
    var _duration := 0.0
    var _elapsed := 0.0
    var _offset := 0.0  # seconds into the clip already played (mid-action join)
    var _spine_weight := 1.0  # prone dampens spine/head (chest stays planted)
    var _loop := false  # v3.1: looping ready-pose over directional legs
    var _applied := {}  # bone -> [base_quat, applied_quat]
    var _applied_pos := {}
    const UPPER_BONES := ["mixamorig_Spine", "mixamorig_Spine1",
        "mixamorig_Spine2", "mixamorig_Neck", "mixamorig_Head",
        "mixamorig_LeftShoulder", "mixamorig_RightShoulder",
        "mixamorig_LeftArm", "mixamorig_RightArm",
        "mixamorig_LeftForeArm", "mixamorig_RightForeArm",
        "mixamorig_LeftHand", "mixamorig_RightHand"]
    const POS_BONES := ["mixamorig_Spine", "mixamorig_Spine1",
        "mixamorig_Spine2", "mixamorig_Neck"]

    func setup(skel: Skeleton3D, anim: AnimationPlayer) -> void:
        _skel = skel
        _anim = anim
        process_priority = 95

    func is_active() -> bool:
        return _clip != "" and _elapsed < _duration

    func active_clip() -> String:
        return _clip if is_active() else ""

    ## Start overlaying `clip` (real AnimationPlayer clip name) stretched
    ## over `duration` seconds; `join_frac` joins mid-clip (stance/speed
    ## changed during a full-body reload) without restarting the action.
    func play(clip: String, duration: float, join_frac := 0.0,
            spine_weight := 1.0, loop := false) -> void:
        if _skel == null or _anim == null or not _anim.has_animation(clip):
            return
        if not _tracks.has(clip):
            _tracks[clip] = _build_tracks(_anim.get_animation(clip))
        if (_tracks[clip] as Array).is_empty():
            return
        _clip = clip
        _duration = maxf(0.15, duration)
        _offset = clampf(join_frac, 0.0, 0.95) * _duration
        _elapsed = _offset
        _spine_weight = clampf(spine_weight, 0.0, 1.0)
        _loop = loop

    func stop() -> void:
        _clip = ""
        _elapsed = 0.0
        _duration = 0.0
        _loop = false

    func is_looping() -> bool:
        return _loop and _clip != ""

    func _build_tracks(anim_res: Animation) -> Array:
        var out: Array = []
        var by_bone := {}
        for t in range(anim_res.get_track_count()):
            var path := anim_res.track_get_path(t)
            if path.get_subname_count() == 0:
                continue
            var bone_name := String(path.get_subname(path.get_subname_count() - 1))
            var is_upper := bone_name in UPPER_BONES \
                or "HandIndex" in bone_name or "HandMiddle" in bone_name \
                or "HandRing" in bone_name or "HandPinky" in bone_name \
                or "HandThumb" in bone_name
            if not is_upper:
                continue
            var bone := _skel.find_bone(bone_name)
            if bone < 0:
                continue
            if not by_bone.has(bone):
                by_bone[bone] = {"bone": bone, "rot": -1, "pos": -1,
                    "pos_ok": bone_name in POS_BONES,
                    "spine": bone_name in POS_BONES
                        or bone_name == "mixamorig_Head"}
            if anim_res.track_get_type(t) == Animation.TYPE_ROTATION_3D:
                by_bone[bone]["rot"] = t
            elif anim_res.track_get_type(t) == Animation.TYPE_POSITION_3D:
                by_bone[bone]["pos"] = t
        for bone in by_bone:
            out.append(by_bone[bone])
        return out

    func _weight() -> float:
        # fade in 0.14 s, out over the last 0.18 s (smoothstep both ends)
        var fade_in := clampf((_elapsed - _offset) / 0.14, 0.0, 1.0)
        if _offset > 0.01:
            fade_in = clampf((_elapsed - _offset) / 0.10 + 0.35, 0.0, 1.0)
        var fade_out := 1.0 if _loop else clampf((_duration - _elapsed) / 0.18, 0.0, 1.0)
        var w := minf(fade_in, fade_out)
        return w * w * (3.0 - 2.0 * w)

    func _process(delta: float) -> void:
        if _clip == "" or _skel == null or not is_instance_valid(_skel):
            return
        _elapsed += delta
        if _elapsed >= _duration:
            if _loop:
                _elapsed = fmod(_elapsed, _duration)
            else:
                stop()
                return
        var w := _weight()
        if w <= 0.001:
            return
        var anim_res := _anim.get_animation(_clip)
        var clip_t := clampf(_elapsed / _duration, 0.0, 1.0) * anim_res.length
        for spec in _tracks[_clip]:
            var bone: int = spec["bone"]
            var w_bone := w * (_spine_weight if bool(spec["spine"]) else 1.0)
            if int(spec["rot"]) >= 0:
                var target: Quaternion = anim_res.rotation_track_interpolate(
                    int(spec["rot"]), clip_t)
                var cur := _skel.get_bone_pose_rotation(bone)
                var base := cur
                if _applied.has(bone):
                    var rec: Array = _applied[bone]
                    if absf(cur.dot(rec[1])) > 0.99999:
                        base = rec[0]  # base clip did not rewrite: no creep
                var applied := base.slerp(target, w_bone)
                _skel.set_bone_pose_rotation(bone, applied)
                _applied[bone] = [base, applied]
            if int(spec["pos"]) >= 0 and bool(spec["pos_ok"]):
                var target_p: Vector3 = anim_res.position_track_interpolate(
                    int(spec["pos"]), clip_t)
                var cur_p := _skel.get_bone_pose_position(bone)
                var base_p := cur_p
                if _applied_pos.has(bone):
                    var rec_p: Array = _applied_pos[bone]
                    if cur_p.distance_to(rec_p[1]) < 0.0001:
                        base_p = rec_p[0]
                var applied_p := base_p.lerp(target_p, w_bone)
                _skel.set_bone_pose_position(bone, applied_p)
                _applied_pos[bone] = [base_p, applied_p]
