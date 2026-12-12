extends Node
# Dev harness (child R): lobby backdrop screenshot only.
# Run: xvfb-run -a tools/godot --path project --resolution 1600x900 \
#   res://scenes/dev_v58r_lobby.tscn -- --prefix=v58r-after
const LobbyScript := preload("res://scripts/lobby.gd")
var _prefix := "v58r"

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--prefix="):
			_prefix = a.trim_prefix("--prefix=")
	var lobby := CanvasLayer.new()
	lobby.set_script(LobbyScript)
	add_child(lobby)
	lobby.build(self)
	await get_tree().create_timer(2.5).timeout
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://../screenshots/%s-lobby.png" % _prefix)
	print("[V58R] lobby shot done draws=",
		RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_tree().quit()
