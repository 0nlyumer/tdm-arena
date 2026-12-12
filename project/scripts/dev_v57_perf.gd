extends Node
# Dev harness (not part of the game): v5.7 child-B phone-tier perf audit.
# Run: xvfb-run -a tools/godot --path project \
#   res://scenes/dev_v57_perf.tscn --resolution 854x480 -- --tag=before
# 5 tiers x 4 views draws/prims/objects + VRAM info; Balanced+HD shots
# -> screenshots/v57-<tag>-<tier>-<view>.png ; node census once.

const MatchScript := preload("res://scripts/match.gd")

var _tag := "run"

const VIEWS := [
	["overview", Vector3(0, 34, 38), Vector3(0, 0, 0), 55.0],
	["lane", Vector3(-23.5, 2.1, 7.5), Vector3(-6, 1.7, -1), 58.0],
	["interior", Vector3(5.6, 2.8, 5.7), Vector3(-5.0, 0.9, -2.6), 58.0],
	["spawn", Vector3(-34.5, 2.0, 0), Vector3(0, 1.6, 0), 58.0],
]
const TIERS := ["Smooth", "Balanced", "HD", "HDR", "Ultra HD"]

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			_tag = a.trim_prefix("--tag=")
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _views()
	print("[V57] DONE tag=", _tag)
	get_tree().quit()

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _set_tier(tier: String) -> void:
	GS.settings["graphics_tier"] = tier
	GS.apply_graphics()
	EnvironmentSetup.apply_current(self)

func _census(m: Node) -> void:
	var counts := {}
	var surfaces := 0
	var shadow_casters := 0
	var stack: Array = [m]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		var cls := n.get_class()
		counts[cls] = int(counts.get(cls, 0)) + 1
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh:
				surfaces += mi.mesh.get_surface_count()
			if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
					and mi.visible:
				shadow_casters += 1
		for c in n.get_children():
			stack.append(c)
	var keys := counts.keys()
	keys.sort_custom(func(a, b): return counts[a] > counts[b])
	var parts: Array = []
	for k in keys.slice(0, 14):
		parts.append("%s=%d" % [k, counts[k]])
	print("[V57] census ", " ".join(parts),
		" mesh_surfaces=", surfaces, " shadow_casters=", shadow_casters)

func _views() -> void:
	_set_tier("Balanced")
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	var guard := 0
	while m.countdown_active and guard < 60:
		await _wait(0.5)
		guard += 1
	await _wait(0.5)
	m.set_process(false)
	m.set_physics_process(false)
	for p in m.players:
		p.set_process(false)
		p.set_physics_process(false)
	_census(m)
	var cam := Camera3D.new()
	cam.far = 600.0
	add_child(cam)
	cam.current = true
	for tier in TIERS:
		_set_tier(tier)
		for v in VIEWS:
			cam.current = true
			cam.fov = v[3]
			cam.position = v[1]
			cam.look_at(v[2], Vector3.UP)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var draws := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			var prims := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			var objs := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
			var tex_mb := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0
			var buf_mb := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0
			var vid_mb := RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0
			print("[V57] tier=", tier, " view=", v[0], " draws=", draws,
				" prims=", prims, " objects=", objs,
				" texMB=", snappedf(tex_mb, 0.1),
				" bufMB=", snappedf(buf_mb, 0.1),
				" vidMB=", snappedf(vid_mb, 0.1))
			if tier in ["Balanced", "HD"]:
				var img := get_viewport().get_texture().get_image()
				img.save_png("res://../screenshots/v57-%s-%s-%s.png" % [
					_tag, tier.to_lower(), v[0]])
