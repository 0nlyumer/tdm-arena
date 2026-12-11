extends Node
## v4.2 trim regression probe: char6-9 shared clips, texture/audio load.
func _ready() -> void:
	var fails := 0
	for ch in [5, 6, 7, 8, 9]:
		var inst: Node = load(CharacterLook.model_path(ch)).instantiate()
		add_child(inst)
		var ap := _find(inst)
		var before: int = ap.get_animation_list().size()
		CharacterLook.ensure_shared_anims(inst)
		var after: int = ap.get_animation_list().size()
		var skel := inst.get_node_or_null("VitruvianRig/Skeleton3D") as Skeleton3D
		print("char", ch, " clips ", before, "->", after,
			" bones=", skel.get_bone_count() if skel else -1)
		if after != 50 or not ap.has_animation("reload") \
				or not ap.has_animation("idle"):
			fails += 1
		ap.play("reload")
		ap.advance(0.1)
		inst.queue_free()
	var s: Node = load(CharacterLook.model_path(1)).instantiate()
	add_child(s)
	print("soldier clips=", _find(s).get_animation_list().size())
	if _find(s).get_animation_list().size() != 50:
		fails += 1
	s.queue_free()
	for p in ["res://assets/textures/mh_skin1.jpg",
			"res://assets/textures/skins/skin_crimson.jpg",
			"res://assets/textures/skins/skin_crimson_normal.png",
			"res://assets/textures/hair_cards1.png",
			"res://assets/models_v03/gun_m4a1_world_tex_poly.png"]:
		var t: Texture2D = load(p)
		print(p.get_file(), " ", t.get_size(), " mips=",
			t.get_image().has_mipmaps() if t.get_image() else "?")
		if t == null:
			fails += 1
	var a: AudioStreamWAV = load("res://assets/audio/ads_in.wav")
	print("audio ads_in len_s=", a.get_length(), " rate=", a.mix_rate)
	if a == null or a.get_length() <= 0.0:
		fails += 1
	print("TRIM-PROBE ", "PASS" if fails == 0 else "FAIL %d" % fails)
	get_tree().quit(1 if fails else 0)

func _find(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find(c)
		if r:
			return r
	return null
