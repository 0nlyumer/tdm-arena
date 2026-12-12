extends Node
# Child AR: vest inventory item, attachment kind rules, held-gun LOD.
# Run: xvfb-run -a tools/Godot_v4.3-stable_linux.x86_64 --path project \
#   --resolution 1920x1080 res://scenes/dev_v63ar_guns.tscn -- --tag=before|after
const PreviewScript := preload("res://scripts/character_preview.gd")
const InventoryData := preload("res://scripts/inventory_data.gd")
var _tag := "after"
var _cam: Camera3D
var _stage: Node3D
var _fails := 0

func check(nm: String, ok: bool, detail := "") -> void:
    print("[AR] ", "PASS " if ok else "FAIL ", nm, " ", detail)
    if not ok:
        _fails += 1

func _wait(s: float) -> void:
    await get_tree().create_timer(s * 0.55).timeout
    for i in range(3):
        await get_tree().process_frame

func _shot(fname: String) -> void:
    _cam.current = true
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    print("[AR] shot ", fname, " ", img.get_size(), " err=",
        img.save_png("res://../screenshots".path_join(fname)))

func _clear() -> void:
    for c in _stage.get_children():
        _stage.remove_child(c)
        c.queue_free()
    await _wait(0.2)

func _equip(iid: String) -> bool:
    if not GS.inventory_owned().has(iid):
        GS.inventory_owned().append(iid)
    return GS.equip_item(iid)

func _ready() -> void:
    seed(63017)
    for a in OS.get_cmdline_user_args():
        if a.begins_with("--tag="):
            _tag = a.trim_prefix("--tag=")
    get_tree().create_timer(900.0).timeout.connect(func() -> void:
        print("[AR] WATCHDOG quit")
        get_tree().quit(9))
    var had_save := FileAccess.file_exists(GS.SAVE_PATH)
    var original := FileAccess.get_file_as_bytes(GS.SAVE_PATH) \
        if had_save else PackedByteArray()
    GS.settings["tutorial_seen"] = true
    GS.settings["show_lobby_helmet"] = true
    GS.settings["show_lobby_vest_bag"] = true
    GS.settings["hide_own_helmet"] = false
    GS.profile["character"] = 1
    GS.profile["coins"] = 99999
    GS.profile["loadout"] = {"primaries": ["viper"],
        "pistol": "pistol", "melee": "pan"}
    _build_stage()
    _rule_checks()
    await _vest_shots()
    await _lod_shots()
    await _held_shots()
    if had_save:
        var f := FileAccess.open(GS.SAVE_PATH, FileAccess.WRITE)
        f.store_buffer(original)
        f.close()
    elif FileAccess.file_exists(GS.SAVE_PATH):
        DirAccess.remove_absolute(
            ProjectSettings.globalize_path(GS.SAVE_PATH))
    print("[AR] DONE tag=", _tag, " fails=", _fails)
    get_tree().quit(_fails)

func _build_stage() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -32, 0)
    sun.light_energy = 1.05
    sun.shadow_enabled = true
    add_child(sun)
    var fill := DirectionalLight3D.new()
    fill.rotation_degrees = Vector3(-20, 140, 0)
    fill.light_energy = 0.35
    fill.light_color = Color(1.0, 0.85, 0.7)
    add_child(fill)
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.36, 0.40, 0.46)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.70, 0.74, 0.80)
    env.ambient_light_energy = 0.50
    env.tonemap_mode = Environment.TONE_MAPPER_ACES
    env.glow_enabled = true
    env.glow_intensity = 0.35
    env.glow_strength = 0.7
    we.environment = env
    add_child(we)
    var ground := MeshInstance3D.new()
    var gm := PlaneMesh.new()
    gm.size = Vector2(40, 40)
    var gmat := StandardMaterial3D.new()
    gmat.albedo_color = Color(0.55, 0.55, 0.53)
    gm.material = gmat
    ground.mesh = gm
    add_child(ground)
    _cam = Camera3D.new()
    _cam.fov = 34.0
    add_child(_cam)
    _cam.current = true
    _stage = Node3D.new()
    add_child(_stage)

func _has_static(script_path: String, method: String) -> bool:
    var scr: Script = load(script_path)
    for m in scr.get_script_method_list():
        if String(m.get("name", "")) == method:
            return true
    return false

func _rule_checks() -> void:
    # --- vest inventory item ---
    var cats: Array = []
    for c in InventoryData.CATEGORIES:
        cats.append(String(c["id"]))
    check("vest category tab", "vest" in cats, str(cats))
    var vests := InventoryData.items_in("vest")
    check("vest items >= 8", vests.size() >= 8, str(vests.size()))
    check("vest default equipped",
        InventoryData.default_equipped("vest") != "",
        InventoryData.default_equipped("vest"))
    var lk := CharacterLook.look_from_items(
        {"character": 1, "vest": "vest3_dragon", "backpack": "bag_none"})
    check("look vest_style from item",
        String(lk.get("vest_style", "")) == "vest3",
        str(lk.get("vest_style", "<missing>")))
    check("look vest_finish from item",
        String(lk.get("vest_finish", "")) == "dragon_flame",
        str(lk.get("vest_finish", "<missing>")))
    var clean := CharacterLook.sanitize_look_items(
        {"vest": "vest2_carbon", "backpack": "bag2_olive"})
    check("LAN sanitize keeps vest",
        String(clean.get("vest", "")) == "vest2_carbon", str(clean))
    var bot := CharacterLook.bot_look("Falcon")
    check("bot vest explicit",
        String(bot.get("vest_style", "")) in ["vest1", "vest2", "vest3"],
        str(bot.get("vest_style", "<missing>")))
    # --- attachment kind rules ---
    var has_opts := _has_static("res://scripts/weapons.gd",
        "attachment_options")
    check("Weapons.attachment_options exists", has_opts)
    var has_san := _has_static("res://scripts/weapons.gd",
        "sanitize_selection")
    check("Weapons.sanitize_selection exists", has_san)
    if has_opts:
        var cases := [
            ["crossbow", "muzzle", ["none"]],
            ["crossbow", "laser", ["none"]],
            ["crossbow", "grip", ["none"]],
            ["crossbow", "mag", ["standard"]],
            ["pistol", "grip", ["none"]],
            ["pistol", "stock", ["none"]],
            ["twin", "muzzle", ["none", "choke", "suppressor",
                "flash_hider"]],
            ["viper", "muzzle", ["none", "compensator", "muzzle_brake",
                "flash_hider", "suppressor"]],
            ["marksman", "laser", ["none"]],
            ["marksman", "stock", ["none", "cheek_pad", "bullet_loops",
                "tactical"]],
            ["buzzsaw", "mag", ["standard"]],
            ["wasp", "scope", ["iron", "red_dot", "holo"]],
            ["viper", "scope", ["iron", "red_dot", "holo", "scope2",
                "scope3", "scope4"]],
            ["pan", "scope", ["iron"]],
        ]
        for cs in cases:
            var got: Array = load("res://scripts/weapons.gd").call(
                "attachment_options", String(cs[0]), String(cs[1]))
            check("options %s/%s" % [cs[0], cs[1]],
                got == cs[2], str(got))
    if has_san:
        var dirty := {"scope": "scope8", "grip": "angled",
            "mag": "ext_quickdraw", "muzzle": "compensator",
            "stock": "tactical", "laser": "laser"}
        var clean_sel: Dictionary = load(
            "res://scripts/weapons.gd").call(
            "sanitize_selection", "crossbow", dirty)
        check("crossbow alien kit sanitized",
            String(clean_sel.get("muzzle", "")) == "none"
            and String(clean_sel.get("laser", "")) == "none"
            and String(clean_sel.get("grip", "")) == "none"
            and String(clean_sel.get("mag", "")) == "standard"
            and String(clean_sel.get("scope", "")) == "iron",
            str(clean_sel))
        var keep: Dictionary = load("res://scripts/weapons.gd").call(
            "sanitize_selection", "viper",
            {"scope": "holo", "grip": "angled", "mag": "ext_quickdraw",
            "muzzle": "compensator", "stock": "tactical",
            "laser": "laser"})
        check("viper legal kit kept",
            String(keep.get("scope", "")) == "holo"
            and String(keep.get("muzzle", "")) == "compensator",
            str(keep))
    # stored alien choice must not come back out of GS
    GS.set_attachment("crossbow", "muzzle", "compensator")
    GS.set_attachment("wasp", "scope", "scope8")
    check("GS crossbow muzzle sanitized",
        GS.get_attachment("crossbow", "muzzle") == "none",
        GS.get_attachment("crossbow", "muzzle"))
    check("GS wasp scope8 sanitized",
        GS.get_attachment("wasp", "scope") == "iron",
        GS.get_attachment("wasp", "scope"))

func _preview(rot_y: float) -> Node3D:
    var p := Node3D.new()
    p.set_script(PreviewScript)
    p.rotation.y = rot_y
    _stage.add_child(p)
    return p

func _vest_one(character: int, helm: String, bag: String, vest: String,
        label: String) -> void:
    GS.profile["character"] = character
    _equip(helm)
    _equip(bag)
    var ok := _equip(vest)
    print("[AR] VEST equip ", vest, " ok=", ok,
        " equipped=", GS.inventory_equipped("vest"))
    await _clear()
    var p := _preview(0.0)
    await _wait(0.8)
    p.apply_equipment()
    await _wait(0.5)
    _cam.position = Vector3(0.12, 1.38, 1.55)
    _cam.look_at(Vector3(0, 1.18, 0))
    await _shot("v63ar-%s-vest-%s-front.png" % [_tag, label])

func _vest_shots() -> void:
    # bag ke baghair vest (naya item) / bag ke saath vest none (purana
    # auto-vest band) / char7 pouches / Lv1 halki / default carbon
    await _vest_one(1, "helm2_olive", "bag_none", "vest3_dragon",
        "char1-nobag-vest3dragon")
    await _vest_one(1, "helm2_olive", "bag3_assault", "vest_none",
        "char1-bag-vestnone")
    await _vest_one(7, "helm2_olive", "bag3_assault", "vest2_carbon",
        "char7-bag-vest2")
    await _vest_one(5, "helm2_olive", "bag_none", "vest1_carbon",
        "char5-nobag-vest1")
    await _vest_one(1, "helm2_olive", "bag_none", "vest2_carbon",
        "char1-nobag-vest2")

func _lod_one(wid: String, sel: Dictionary, label: String) -> void:
    await _clear()
    var host := Node3D.new()
    _stage.add_child(host)
    var entry: Dictionary = Player._gun_cache_entry(host, wid, sel,
        "factory")
    var lods: Array = entry.get("lods", [])
    var tops: Array = []
    for level in range(lods.size()):
        var holder := Node3D.new()
        holder.position = Vector3((level - 1) * 1.25, 1.15, 0)
        _stage.add_child(holder)
        var ab := AABB()
        var first := true
        var tris := 0
        var groups: Array = []
        for g in lods[level]:
            var mi := MeshInstance3D.new()
            mi.name = String(g[0])
            mi.mesh = g[1]
            holder.add_child(mi)
            groups.append(String(g[0]))
            var gab: AABB = mi.get_aabb()
            ab = gab if first else ab.merge(gab)
            first = false
            for s in range(mi.mesh.get_surface_count()):
                var arrs := mi.mesh.surface_get_arrays(s)
                var idx: PackedInt32Array = arrs[Mesh.ARRAY_INDEX]
                var verts: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX]
                tris += (idx.size() if idx.size() > 0 else verts.size()) / 3
        tops.append(ab.position.y + ab.size.y)
        print("[AR] LOD ", wid, " ", label, " level=", level,
            " groups=", groups, " tris=", tris,
            " aabb_pos=", ab.position.snapped(Vector3.ONE * 0.001),
            " size=", ab.size.snapped(Vector3.ONE * 0.001))
        # gun local +x muzzle: centre each level on its own aabb
        holder.position.x -= ab.get_center().x
        holder.position.y -= ab.get_center().y
    check(wid + " " + label + " lod2 optic top kept",
        tops.size() == 3 and float(tops[2]) >= float(tops[0]) - 0.035,
        "tops=" + str(tops))
    _cam.position = Vector3(0, 1.15, 3.1)
    _cam.look_at(Vector3(0, 1.15, 0))
    await _wait(0.3)
    await _shot("v63ar-%s-lod-%s-%s.png" % [_tag, wid, label])

func _lod_shots() -> void:
    await _lod_one("viper", {"scope": "holo", "grip": "angled",
        "mag": "ext_quickdraw", "muzzle": "compensator",
        "stock": "tactical", "laser": "laser"}, "holo-kit")
    await _lod_one("viper", {"scope": "scope4", "grip": "vertical",
        "mag": "extended", "muzzle": "suppressor",
        "stock": "tactical", "laser": "none"}, "scope4-swap")
    await _lod_one("marksman", {"scope": "scope6", "grip": "thumb",
        "mag": "quickdraw", "muzzle": "muzzle_brake",
        "stock": "cheek_pad", "laser": "none"}, "scope6-kit")

func _held_shots() -> void:
    # held in hands: viper full kit, phir crossbow alien kit (GS mein
    # compensator/laser stored -- preview par saaf dikhna chahiye)
    GS.profile["character"] = 1
    _equip("helm2_olive")
    _equip("bag2_olive")
    _equip("vest2_carbon")
    GS.profile["loadout"] = {"primaries": ["viper"],
        "pistol": "pistol", "melee": "pan"}
    for slot_val in [["scope", "holo"], ["grip", "angled"],
            ["mag", "ext_quickdraw"], ["muzzle", "compensator"],
            ["stock", "tactical"], ["laser", "laser"]]:
        GS.set_attachment("viper", String(slot_val[0]),
            String(slot_val[1]))
    await _clear()
    var p := _preview(0.65)
    await _wait(0.8)
    p.apply_equipment()
    await _wait(0.5)
    _cam.position = Vector3(0.35, 1.42, 2.15)
    _cam.look_at(Vector3(0, 1.12, 0))
    await _shot("v63ar-%s-held-viper-kit.png" % _tag)
    GS.profile["loadout"] = {"primaries": ["crossbow"],
        "pistol": "pistol", "melee": "pan"}
    for slot_val in [["scope", "scope4"], ["grip", "angled"],
            ["mag", "ext_quickdraw"], ["muzzle", "compensator"],
            ["stock", "tactical"], ["laser", "laser"]]:
        GS.set_attachment("crossbow", String(slot_val[0]),
            String(slot_val[1]))
    await _clear()
    var p2 := _preview(0.65)
    await _wait(0.8)
    p2.apply_equipment()
    await _wait(0.5)
    _cam.position = Vector3(0.35, 1.42, 2.15)
    _cam.look_at(Vector3(0, 1.12, 0))
    await _shot("v63ar-%s-held-crossbow.png" % _tag)
