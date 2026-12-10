extends Node
# Dev harness: in-match HUD backpack/pause screenshots only.
const MatchScript := preload("res://scripts/match.gd")
var _outdir := ""
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--outdir="):
			_outdir = a.trim_prefix("--outdir=")
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	m.start("bots")
	await get_tree().create_timer(2.0).timeout
	m.hud._toggle_bag(true)
	await _shot("v02-ui-backpack.png")
	m.hud._toggle_bag(false)
	m.hud._toggle_pause(true)
	await _shot("v02-ui-pause.png")
	print("[SHOT] DONE")
	get_tree().quit()
func _shot(fname: String) -> void:
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("[SHOT] ", fname, " err=", img.save_png(_outdir.path_join(fname)))
