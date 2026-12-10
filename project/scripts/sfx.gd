class_name Sfx
extends Node
# Central sound bank. All clips are original procedural synthesis
# (tools_src/gen_sounds.py -> assets/audio/*.wav, see CREDITS.md).
#
# Usage from anywhere:
#   Sfx.play("hitmarker")                 # 2D, SFX bus
#   Sfx.play("ui_click", -4.0, 1.0, "UI")
#   Sfx.play_at("shot_ak", pos)           # positional, distance-attenuated
#   Sfx.start_ambient() / Sfx.stop_ambient()
# Volumes ride the GS buses (Master/SFX/Music/UI), so settings sliders apply.

const DIR := "res://assets/audio/"
const NAMES := [
    "shot_ar", "shot_ak", "shot_smg", "shot_sniper", "shot_shotgun", "shot_lmg",
    "reload", "dry_fire", "weapon_switch", "ads_in", "grenade_throw", "explosion",
    "pickup", "footstep_concrete1", "footstep_concrete2",
    "footstep_dirt1", "footstep_dirt2", "land", "jump",
    "hitmarker", "headshot", "kill_confirm", "hurt", "ui_click",
    "match_start", "match_end_win", "match_end_lose", "ambient_wind",
]

static var _inst: Sfx = null
var _streams := {}
var _pool_2d: Array[AudioStreamPlayer] = []
var _pool_3d: Array[AudioStreamPlayer3D] = []
var _ambient: AudioStreamPlayer
var _headless := false

static func _ensure() -> Sfx:
    if _inst and is_instance_valid(_inst):
        return _inst
    var tree := Engine.get_main_loop() as SceneTree
    if tree == null or tree.root == null:
        return null
    _inst = Sfx.new()
    _inst.name = "Sfx"
    tree.root.add_child.call_deferred(_inst)
    return _inst

func _ready() -> void:
    _headless = DisplayServer.get_name() == "headless"
    for n in NAMES:
        var path: String = DIR + n + ".wav"
        if ResourceLoader.exists(path):
            var s := load(path) as AudioStreamWAV
            if s and n == "ambient_wind":
                s.loop_mode = AudioStreamWAV.LOOP_FORWARD
                s.loop_begin = 0
                s.loop_end = int(s.get_length() * s.mix_rate)
            _streams[n] = s
    for i in range(16):
        var p := AudioStreamPlayer.new()
        p.bus = "SFX"
        add_child(p)
        _pool_2d.append(p)
    for i in range(24):
        var p := AudioStreamPlayer3D.new()
        p.bus = "SFX"
        p.unit_size = 6.0
        p.max_distance = 90.0
        p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
        add_child(p)
        _pool_3d.append(p)
    _ambient = AudioStreamPlayer.new()
    _ambient.bus = "Music"
    _ambient.volume_db = -26.0
    add_child(_ambient)
    print("[SFX] loaded ", _streams.size(), "/", NAMES.size(), " clips")

static func play(sound: String, volume_db := 0.0, pitch := 1.0, bus := "SFX") -> void:
    var s := _ensure()
    if s == null or s._headless or not s.is_inside_tree():
        return
    var stream: AudioStream = s._streams.get(sound)
    if stream == null:
        return
    for p in s._pool_2d:
        if not p.playing:
            p.stream = stream
            p.volume_db = volume_db
            p.pitch_scale = pitch
            p.bus = bus if AudioServer.get_bus_index(bus) >= 0 else "Master"
            p.play()
            return

static func play_at(sound: String, pos: Vector3, volume_db := 0.0, pitch := 1.0) -> void:
    var s := _ensure()
    if s == null or s._headless or not s.is_inside_tree():
        return
    var stream: AudioStream = s._streams.get(sound)
    if stream == null:
        return
    var oldest: AudioStreamPlayer3D = s._pool_3d[0]
    for p in s._pool_3d:
        if not p.playing:
            oldest = p
            break
    oldest.stream = stream
    oldest.global_position = pos
    oldest.volume_db = volume_db
    oldest.pitch_scale = pitch
    oldest.play()

static func start_ambient() -> void:
    var s := _ensure()
    if s == null or s._headless or not s.is_inside_tree() or s._ambient == null:
        return
    if s._ambient.playing:
        return
    s._ambient.stream = s._streams.get("ambient_wind")
    if s._ambient.stream:
        s._ambient.play()

static func stop_ambient() -> void:
    if _inst and is_instance_valid(_inst) and _inst._ambient:
        _inst._ambient.stop()
