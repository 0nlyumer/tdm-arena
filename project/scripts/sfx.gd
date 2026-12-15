class_name Sfx
extends Node
# Central sound bank. All clips are original procedural synthesis
# (tools_src/gen_sounds.py -> assets/audio/*.wav, see CREDITS.md).
# No samples, no downloads, no third-party sounds.
#
# Usage from anywhere:
#   Sfx.play("hitmarker")                 # 2D, SFX bus
#   Sfx.play("ui_click", -4.0, 1.0, "UI")
#   Sfx.play_ui("ui_equip")               # 2D, UI bus, lobby volume
#   Sfx.play_at("shot_ak", pos)           # positional, distance-attenuated
#   Sfx.start_ambient() / Sfx.stop_ambient()        # match wind loop
#   Sfx.start_lobby_music() / Sfx.stop_lobby_music() # lobby music loop
# Volumes ride the GS buses (Master/SFX/Music/UI), so settings sliders apply.
#
# v0.5.0 sound pass (73 clips):
# - Distant-fire swap: play_at() of a shot_* clip farther than ~34 m from
#   the camera automatically uses the muffled shot_distant_* variant with
#   a wider unit_size, so enemy fire reads near/far + direction (3D pan).
# - State watcher (_process poll, no match/player/hud edits needed):
#   low-health heartbeat, respawn, heal, scope in/out, stance rustle,
#   sprint breath, enemy death fall, bullet whiz past the local player,
#   grenade ground bounce, reload stage clicks (mag out/in/chamber timed
#   to each gun's real reload duration), score milestones + match point,
#   LMG pickup cocking layer.
# - Grenade wall bounce: match.gd currently plays footstep_metal1 at
#   exactly -14 dB / pitch 0.80-0.95 for bounces; play_at() recognises
#   that signature and swaps in grenade_bounce. (Cleaner: match.gd calls
#   Sfx.play_at("grenade_bounce", ...) directly next round.)
# v1.2.0 sound pass:
# - Ambience layers over the wind bed: distant-battle loop (muffled far
#   bursts/thumps) whose level rides recent gunfire intensity, plus a
#   quiet industrial-yard loop (hum/hiss/clanks). Both duck indoors.
# - Indoor zone (warehouse footprint): SFX reroutes to an "Indoor" bus
#   (reverb + lowpass EQ) with the wet/cutoff crossfaded by zone mix,
#   so shots/footsteps bloom inside and dry out at the doors. UI/Music
#   buses are never rerouted.
# - Balance: legacy quiet clips re-normalised to a common peak ceiling in
#   the generator; a master-bus limiter guards against stacked-gunfire
#   clipping; identical clips are gated to one voice per 25 ms.
# v1.9.0 audio depth (audit of all 80 pre-existing clips):
# - Every clip was triggered except shot_sniper (no weapon referenced
#   it). It is now the MID-distance marksman/longshot crack (34-55 m),
#   handing over to shot_distant_heavy beyond 55 m: near -> crack+echo
#   -> muffled, instead of one hard swap.
# - Distance curve is now explicit (distance_db) instead of Godot's
#   inverse-distance unit_size, whose 6->15 jump at the distant swap
#   made far fire suddenly LOUDER. Curve is continuous/monotonic and
#   unit-testable (tests/v19_test.gd prints dB at 10/30/60 m).
# - Watcher gains: vault/climb grunt, landing depth by fall speed
#   (soft step-down thud + land_hard layer over the fixed "land"),
#   kill-streak announcements (2/3/4+ in a 4 s chain), first blood,
#   quiet scope breath while scoped. Empty-click (dry_fire), ADS and
#   scope in/out already existed in player.gd/watcher.
# - Lobby music loop verified seamless (16.000 s, zero seam jump, no
#   silence gap); level raised -17 -> -14 dB (was ~16 dB under UI).

const DIR := "res://assets/audio/"
const NAMES := [
    "shot_ar", "shot_ak", "shot_smg", "shot_sniper", "shot_shotgun", "shot_lmg",
    "shot_falcon", "shot_marksman", "shot_longshot", "shot_pistol",
    "shot_dmr", "shot_ridge", "shot_crossbow", "melee_swing", "pan_hit",
    "grenade_smoke", "grenade_stun", "grenade_molotov",
    "melee_hit", "crowbar_hit", "sickle_hit", "impact_metal",
    "impact_wood", "impact_concrete", "impact_dirt", "impact_glass",
    "stun_ring", "molotov_crackle",
    "shot_distant_ar", "shot_distant_heavy", "shot_distant_smg",
    "reload", "reload_smg", "reload_heavy", "reload_bolt",
    "reload_mag_out", "reload_mag_in", "reload_chamber",
    "dry_fire", "weapon_switch", "ads_in", "ads_out", "scope_in", "scope_out",
    "grenade_pin", "grenade_throw", "grenade_bounce", "explosion",
    "pickup", "pickup_lmg", "footstep_concrete1", "footstep_concrete2",
    "footstep_dirt1", "footstep_dirt2", "footstep_metal1", "footstep_metal2",
    "footstep_wood1", "footstep_wood2", "footstep_grass1", "footstep_grass2",
    "prone_crawl", "land", "jump", "stance_rustle", "sprint_breath",
    "hitmarker", "headshot", "kill_confirm", "elimination", "eliminated",
    "hurt", "heartbeat", "heal", "respawn", "death_fall", "bullet_whiz",
    "ui_click", "ui_back", "ui_confirm", "ui_tab", "ui_error",
    "ui_equip", "ui_buy",
    "countdown_tick", "countdown_go", "score_milestone", "match_point",
    "match_start", "match_end_win", "match_end_lose",
    "ambient_wind", "lobby_music",
    "bark_contact", "bark_push", "bark_frag", "bark_down", "bark_reload",
    "amb_battle_far", "amb_industrial",
    "vault_grunt", "land_hard", "scope_breath", "first_blood",
    "streak_double", "streak_triple", "streak_rampage",
]
const DISTANT_SWAP_M := 34.0
const DISTANT_MAP := {
    "shot_ar": "shot_distant_ar", "shot_falcon": "shot_distant_ar",
    "shot_smg": "shot_distant_smg",
    "shot_ak": "shot_distant_heavy", "shot_shotgun": "shot_distant_heavy",
    "shot_sniper": "shot_distant_heavy", "shot_longshot": "shot_distant_heavy",
    "shot_marksman": "shot_distant_heavy", "shot_lmg": "shot_distant_heavy",
    "shot_pistol": "shot_distant_smg", "shot_dmr": "shot_distant_heavy",
    "shot_ridge": "shot_distant_heavy",
}

static var _inst: Sfx = null
static var _want_music := false  # start requested before node entered tree
static var _want_ambient := false
var _streams := {}
var _pool_2d: Array[AudioStreamPlayer] = []
var _pool_3d: Array[AudioStreamPlayer3D] = []
var _ambient: AudioStreamPlayer
var _music: AudioStreamPlayer
var _amb_battle: AudioStreamPlayer   # v1.2 distant-battle layer
var _amb_industrial: AudioStreamPlayer
var indoor_mix := 0.0                # 0 outdoor .. 1 warehouse (debug/QA)
var indoor_zone := ""                # current zone name (debug/QA)
# v1.3.0 indoor zones: [name, centre, half-extents, roof_y, strength].
# Warehouse is the full bloom; wooden spawn huts are smaller/drier;
# flank sheds are open-fronted so only a partial wash. Footprints
# match map_builder.gd (warehouse 16x14, huts x=+-31 9x13; v2.5 sheds
# moved to the hexagon widest points (+-6.5, +-19.5), 7x5 rotated
# -28 deg, optional 6th element = footprint rotation in radians).
# Mix falls off over ZONE_FALLOFF_M outside the walls so doorways
# crossfade instead of switching.
const ZONE_FALLOFF_M := 1.4
const INDOOR_ZONES := [
    ["warehouse", Vector3(0, 0, 0), Vector2(12.06, 10.73), 10.54, 1.0],
    ["spawn_west", Vector3(-44.38, 0, -4.89), Vector2(5.74, 14.24), 6.29, 0.7],
    ["spawn_east", Vector3(48.37, 0, 1.74), Vector2(5.74, 14.24), 6.29, 0.7],
    ["pergola_se", Vector3(11.57, 0, 29.31), Vector2(4.17, 3.27), 5.66, 0.45, 0.946],
    ["pergola_nw", Vector3(-9.30, 0, -30.24), Vector2(4.17, 3.27), 5.66, 0.45, 1.065],
]
var amb_battle_db := -60.0           # current battle-layer level (debug/QA)
var _indoor_target := 0.0
var _reverb: AudioEffectReverb
var _indoor_lp: AudioEffectLowPassFilter
var _shot_heat := 0.0                # recent-gunfire intensity 0..1
var _headless := false
var _pool_2d_age: Array[float] = []
var _pool_3d_age: Array[float] = []
var _last_voice_at := {}  # sound -> msec, anti-stack gate
# --- watcher state ---
var _match_ref: Node = null
var _match_search_t := 0.0
var _poll_t := 0.0
var _prev := {}           # local-player previous state
var _prev_players := {}   # instance id -> {alive, shot_at, reload_started, weapon}
var _prev_score := [-1, -1]
var _prev_grenades := {}  # instance id -> {vy, at}
var _pending: Array = []  # {at, sound, pos (Vector3 or null), vol, pitch}
var _heartbeat_t := 0.0
var _breath_t := 0.0
var _scope_breath_t := 1.4
var _streak := 0
var _streak_last_kill_at := -99.0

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
    _ensure_buses()
    for n in NAMES:
        # v2.0.0: the four long loops ship as OGG Vorbis (3.54 MB WAV ->
        # 0.40 MB, durations sample-exact so loops stay seamless);
        # short one-shots stay WAV (zero decode latency). WAV sources
        # kept in repo, excluded from export (export_presets.cfg).
        var ogg_path: String = DIR + n + ".ogg"
        var path: String = ogg_path if ResourceLoader.exists(ogg_path) \
            else DIR + n + ".wav"
        if ResourceLoader.exists(path):
            var s := load(path) as AudioStream
            if s and n in ["ambient_wind", "lobby_music",
                    "amb_battle_far", "amb_industrial"]:
                if s is AudioStreamOggVorbis:
                    (s as AudioStreamOggVorbis).loop = true
                elif s is AudioStreamWAV:
                    var w := s as AudioStreamWAV
                    w.loop_mode = AudioStreamWAV.LOOP_FORWARD
                    w.loop_begin = 0
                    w.loop_end = int(w.get_length() * w.mix_rate)
            _streams[n] = s
    for i in range(16):
        var p := AudioStreamPlayer.new()
        p.bus = "SFX"
        add_child(p)
        _pool_2d.append(p)
        _pool_2d_age.append(0.0)
    for i in range(24):
        var p := AudioStreamPlayer3D.new()
        p.bus = "SFX"
        p.unit_size = 6.0
        p.max_distance = 90.0
        # v1.9.0: volume comes from distance_db() below (continuous,
        # no swap jump); engine attenuation off, 3D panning stays.
        p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
        add_child(p)
        _pool_3d.append(p)
        _pool_3d_age.append(0.0)
    _ambient = AudioStreamPlayer.new()
    _ambient.bus = "Music"
    _ambient.volume_db = -24.0
    add_child(_ambient)
    _music = AudioStreamPlayer.new()
    _music.bus = "Music"
    _music.volume_db = -14.0  # v1.9.0 balance vs UI/SFX defaults
    add_child(_music)
    _amb_battle = AudioStreamPlayer.new()
    _amb_battle.bus = "SFX"
    _amb_battle.volume_db = -60.0
    add_child(_amb_battle)
    _amb_industrial = AudioStreamPlayer.new()
    _amb_industrial.bus = "SFX"
    _amb_industrial.volume_db = -60.0
    add_child(_amb_industrial)
    print("[SFX] loaded ", _streams.size(), "/", NAMES.size(), " clips")
    if _want_music:
        start_lobby_music()
    if _want_ambient:
        start_ambient()

# Buses are owned by GS.apply_audio(); create them here too so the bank
# works (and sliders apply) even if a sound fires before GS is ready.
# A gentle master limiter keeps stacked automatic fire from clipping.
func _ensure_buses() -> void:
    for bus_name in ["Music", "SFX", "UI", "Indoor"]:
        if AudioServer.get_bus_index(bus_name) == -1:
            AudioServer.add_bus()
            AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
    var indoor := AudioServer.get_bus_index("Indoor")
    AudioServer.set_bus_send(indoor, "SFX")
    if AudioServer.get_bus_effect_count(indoor) == 0:
        # warehouse bloom: short hard-surface reverb + top-end rolloff
        # (the EQ half); wet/cutoff are crossfaded by zone in _process
        _indoor_lp = AudioEffectLowPassFilter.new()
        _indoor_lp.cutoff_hz = 16000.0
        AudioServer.add_bus_effect(indoor, _indoor_lp)
        _reverb = AudioEffectReverb.new()
        _reverb.room_size = 0.72
        _reverb.damping = 0.45
        _reverb.spread = 0.85
        _reverb.dry = 0.88
        _reverb.wet = 0.0
        AudioServer.add_bus_effect(indoor, _reverb)
    if AudioServer.get_bus_effect_count(0) == 0:
        var lim := AudioEffectLimiter.new()
        lim.threshold_db = -4.0
        lim.ceiling_db = -1.0
        AudioServer.add_bus_effect(0, lim)

func _gate(sound: String) -> bool:
    # one voice per clip per 25 ms: identical stacked clips clip + phase
    var now := Time.get_ticks_msec()
    if now - int(_last_voice_at.get(sound, -1000)) < 25:
        return false
    _last_voice_at[sound] = now
    return true

static func play(sound: String, volume_db := 0.0, pitch := 1.0, bus := "SFX") -> void:
    var s := _ensure()
    if s == null or s._headless or not s.is_inside_tree():
        return
    s._play_2d(sound, volume_db, pitch, bus)

func _play_2d(sound: String, volume_db: float, pitch: float, bus: String) -> void:
    var stream: AudioStream = _streams.get(sound)
    if stream == null or not _gate(sound):
        return
    var idx := -1
    for i in range(_pool_2d.size()):
        if not _pool_2d[i].playing:
            idx = i
            break
        if idx < 0 or _pool_2d_age[i] < _pool_2d_age[idx]:
            idx = i  # steal the longest-playing voice when the pool is full
    var p := _pool_2d[idx]
    _pool_2d_age[idx] = Time.get_ticks_msec() / 1000.0
    p.stream = stream
    p.volume_db = volume_db
    p.pitch_scale = pitch
    if bus == "SFX" and indoor_mix > 0.25:
        bus = "Indoor"  # v1.2 warehouse zone
    p.bus = bus if AudioServer.get_bus_index(bus) >= 0 else "Master"
    p.play()

static func play_ui(sound: String, volume_db := -10.0, pitch := 1.0) -> void:
    play(sound, volume_db, pitch, "UI")

static func play_at(sound: String, pos: Vector3, volume_db := 0.0, pitch := 1.0) -> void:
    var s := _ensure()
    if s == null or s._headless or not s.is_inside_tree():
        return
    s._play_3d(sound, pos, volume_db, pitch)

## v1.9.0 explicit distance curve (dB added to the call-site volume).
## Reference distances keep close sounds at call-site level; slopes are
## gentler than physical inverse-square for gunfire/explosions (they
## must read across the 72 m arena) and steeper for footsteps (PUBG
## footstep intel is a ~20 m sense). Continuous at the 34 m distant
## swap: near shot = -13.3 dB there, distant variant starts -16.3
## (extra -3 muffle step, never a jump up).
static func distance_db(sound: String, dist: float) -> float:
    if sound.begins_with("shot_distant") or sound == "shot_sniper":
        return -16.3 - 12.0 * log(maxf(dist, DISTANT_SWAP_M)
            / DISTANT_SWAP_M) / log(10.0)
    if sound.begins_with("shot_"):
        return 0.0 if dist <= 5.0 else -16.0 * log(dist / 5.0) / log(10.0)
    if sound == "explosion":
        return 0.0 if dist <= 8.0 else -13.0 * log(dist / 8.0) / log(10.0)
    if sound.begins_with("footstep_"):
        return 0.0 if dist <= 3.0 else -17.0 * log(dist / 3.0) / log(10.0)
    if sound == "prone_crawl":
        return 0.0 if dist <= 2.5 else -19.0 * log(dist / 2.5) / log(10.0)
    return 0.0 if dist <= 5.0 else -16.0 * log(dist / 5.0) / log(10.0)

static func max_audible_m(sound: String) -> float:
    if sound.begins_with("shot_distant") or sound == "shot_sniper":
        return 160.0
    if sound == "explosion":
        return 170.0
    if sound.begins_with("footstep_"):
        return 34.0
    if sound == "prone_crawl":
        return 26.0
    if sound.begins_with("bark_"):
        return 70.0
    return 90.0

func _play_3d(sound: String, pos: Vector3, volume_db: float, pitch: float) -> void:
    # grenade wall-bounce signature from match.gd (see header)
    if sound == "footstep_metal1" and volume_db == -14.0 and pitch <= 0.95:
        sound = "grenade_bounce"
        volume_db = -11.0
    var cam := get_viewport().get_camera_3d()
    var dist := pos.distance_to(cam.global_position) if cam else 0.0
    if DISTANT_MAP.has(sound) and dist > DISTANT_SWAP_M:
        # v1.9.0 two-stage for bolt guns: shot_sniper crack+echo at
        # 34-55 m, fully muffled distant_heavy beyond.
        if sound in ["shot_marksman", "shot_longshot"] and dist <= 55.0:
            sound = "shot_sniper"
        else:
            sound = DISTANT_MAP[sound]
        pitch *= 0.96
    var stream: AudioStream = _streams.get(sound)
    if stream == null or not _gate(sound):
        return
    var idx := -1
    for i in range(_pool_3d.size()):
        if not _pool_3d[i].playing:
            idx = i
            break
        if idx < 0 or _pool_3d_age[i] < _pool_3d_age[idx]:
            idx = i
    var p := _pool_3d[idx]
    _pool_3d_age[idx] = Time.get_ticks_msec() / 1000.0
    p.stream = stream
    p.global_position = pos
    p.volume_db = volume_db + distance_db(sound, dist)
    p.pitch_scale = pitch
    p.max_distance = max_audible_m(sound)
    p.bus = "Indoor" if indoor_mix > 0.25 else "SFX"
    p.play()

static func start_ambient() -> void:
    _want_ambient = true
    _want_music = false
    var s := _ensure()
    if s == null or s._headless or not s.is_inside_tree() or s._ambient == null:
        return
    stop_lobby_music()
    if s._ambient.playing and s._amb_battle and s._amb_battle.playing:
        return
    s._ambient.stream = s._streams.get("ambient_wind")
    if s._ambient.stream:
        s._ambient.play()
    for layer in [[s._amb_battle, "amb_battle_far"],
            [s._amb_industrial, "amb_industrial"]]:
        var lp: AudioStreamPlayer = layer[0]
        if lp and not lp.playing:
            lp.stream = s._streams.get(layer[1])
            if lp.stream:
                lp.play()

static func stop_ambient() -> void:
    _want_ambient = false
    if _inst and is_instance_valid(_inst):
        if _inst._ambient:
            _inst._ambient.stop()
        if _inst._amb_battle:
            _inst._amb_battle.stop()
        if _inst._amb_industrial:
            _inst._amb_industrial.stop()
        _inst._indoor_target = 0.0
        _inst.indoor_zone = ""

static func start_lobby_music() -> void:
    _want_music = true
    var s := _ensure()
    if s == null or s._headless or not s.is_inside_tree() or s._music == null:
        return
    if s._music.playing:
        return
    s._music.stream = s._streams.get("lobby_music")
    if s._music.stream == null:
        return
    s._music.volume_db = -30.0
    s._music.play()
    var tw := s.create_tween()
    tw.tween_property(s._music, "volume_db", -14.0, 1.6)

static func stop_lobby_music() -> void:
    _want_music = false
    if _inst == null or not is_instance_valid(_inst) or _inst._music == null:
        return
    if not _inst._music.playing:
        return
    var m := _inst._music
    var tw := _inst.create_tween()
    tw.tween_property(m, "volume_db", -34.0, 0.7)
    tw.tween_callback(m.stop)

static func lobby_music_playing() -> bool:
    return _inst != null and is_instance_valid(_inst) \
        and _inst._music != null and _inst._music.playing

# ------------------------------------------------------------ watcher ----
# Polls match/player state so sounds exist for actions whose call sites
# live in files owned by other passes. Read-only: never writes game state.
func _process(delta: float) -> void:
    if _headless:
        return
    _update_zone_audio(delta)
    var now := Time.get_ticks_msec() / 1000.0
    # Child AW: khali queue par bhi har frame duplicate() banta tha
    for ev in (_pending.duplicate() if not _pending.is_empty() else []):
        if now >= float(ev["at"]):
            _pending.erase(ev)
            if ev["pos"] == null:
                _play_2d(ev["sound"], ev["vol"], ev["pitch"], "SFX")
            elif ev["pos"] is Node3D:
                if is_instance_valid(ev["pos"]):
                    _play_3d(ev["sound"],
                        (ev["pos"] as Node3D).global_position + Vector3(0, 1.1, 0),
                        ev["vol"], ev["pitch"])
            else:
                _play_3d(ev["sound"], ev["pos"], ev["vol"], ev["pitch"])
    _poll_t -= delta
    if _poll_t > 0.0:
        return
    _poll_t = 0.08
    if _match_ref == null or not is_instance_valid(_match_ref) \
            or _match_ref.get("players") == null:
        _match_search_t -= 0.08
        if _match_search_t > 0.0:
            return
        _match_search_t = 1.0
        _match_ref = _find_match(get_tree().root)
        _prev.clear()
        _prev_players.clear()
        _prev_grenades.clear()  # v4.5: instance ids otherwise pile up forever
        _prev_score = [-1, -1]
        if _match_ref == null:
            return
    _watch(now, delta)

## v1.3.0 zone lookup: strongest indoor zone at a position, with a
## smooth falloff outside the footprint (doorway crossfade) and a
## hard cut above the roof (standing on a hut roof is outdoors).
## Returns [mix 0..1, zone_name].
static func zone_at(pos: Vector3) -> Array:
    var best := 0.0
    var best_name := ""
    for z in INDOOR_ZONES:
        if pos.y > float(z[3]) + 0.4:
            continue
        var c: Vector3 = z[1]
        var half: Vector2 = z[2]
        var rel := Vector2(pos.x - c.x, pos.z - c.z)
        if z.size() > 5:  # rotated footprint (lumber sheds)
            rel = rel.rotated(-float(z[5]))
        var dx := maxf(absf(rel.x) - half.x, 0.0)
        var dz := maxf(absf(rel.y) - half.y, 0.0)
        var outside := sqrt(dx * dx + dz * dz)
        var f := clampf(1.0 - outside / ZONE_FALLOFF_M, 0.0, 1.0)
        f = f * f * (3.0 - 2.0 * f)  # smoothstep
        var mix := f * float(z[4])
        if mix > best:
            best = mix
            best_name = String(z[0])
    return [best, best_name if best > 0.02 else ""]

## v1.2 zone audio (v1.3.0: warehouse + huts + sheds): zone mix
## crossfades the Indoor bus; ambience layers ride gunfire heat and
## duck indoors. Runs per frame but only lerps numbers.
func _update_zone_audio(delta: float) -> void:
    indoor_mix = move_toward(indoor_mix, _indoor_target, delta * 1.6)
    if _reverb:
        _reverb.wet = 0.34 * indoor_mix
        _reverb.dry = lerpf(1.0, 0.86, indoor_mix)
    if _indoor_lp:
        _indoor_lp.cutoff_hz = lerpf(16000.0, 4600.0, indoor_mix)
    _shot_heat = maxf(0.0, _shot_heat - delta * 0.055)
    var duck := lerpf(0.0, -11.0, indoor_mix)
    if _amb_battle and _amb_battle.playing:
        amb_battle_db = lerpf(-37.0, -25.0, clampf(_shot_heat, 0.0, 1.0)) + duck
        _amb_battle.volume_db = move_toward(_amb_battle.volume_db,
            amb_battle_db, delta * 6.0)
    if _amb_industrial and _amb_industrial.playing:
        _amb_industrial.volume_db = move_toward(_amb_industrial.volume_db,
            -36.0 + duck * 0.7, delta * 6.0)
    if _ambient and _ambient.playing:
        _ambient.volume_db = move_toward(_ambient.volume_db,
            -24.0 + duck * 0.8, delta * 6.0)

func _find_match(node: Node) -> Node:
    if node.name == "Match" and node.get("players") != null \
            and node.get("local_player") != null:
        return node
    for c in node.get_children():
        var found := _find_match(c)
        if found:
            return found
    return null

func _schedule(delay: float, sound: String, pos, vol: float, pitch := 1.0) -> void:
    _pending.append({"at": Time.get_ticks_msec() / 1000.0 + delay,
        "sound": sound, "pos": pos, "vol": vol, "pitch": pitch})

func _watch(now: float, _delta: float) -> void:
    var players: Array = _match_ref.get("players")
    var local: Node = _match_ref.get("local_player")
    if local == null or not is_instance_valid(local):
        return
    # v1.3.0 indoor zones: warehouse/huts/sheds, alive or killcam
    var zone := zone_at(local.global_position)
    _indoor_target = float(zone[0])
    indoor_zone = String(zone[1])
    # ---- score milestones / match point ----
    var score: Array = _match_ref.get("score")
    var target := int(_match_ref.get("target_score"))
    var local_team := int(_match_ref.get("local_team"))
    if _prev_score[0] >= 0 and score.size() == 2:
        if _prev_score[0] + _prev_score[1] == 0 \
                and int(score[0]) + int(score[1]) == 1:
            var fb_team := 0 if int(score[0]) == 1 else 1
            _schedule(0.38, "first_blood", null,
                -10.0 if fb_team == local_team else -15.0,
                1.0 if fb_team == local_team else 0.9)
        for team in range(2):
            var v := int(score[team])
            if v > _prev_score[team] and v < target:
                if v == target - 1:
                    _play_2d("match_point", -8.0 if team == local_team else -13.0,
                        1.0 if team == local_team else 0.85, "SFX")
                elif v % 10 == 0:
                    _play_2d("score_milestone", -9.0 if team == local_team else -14.0,
                        1.0 if team == local_team else 0.85, "SFX")
    if score.size() == 2:
        _prev_score = [int(score[0]), int(score[1])]
    # ---- per-player: death fall, whiz, reload stages, LMG layer ----
    for p in players:
        if p == null or not is_instance_valid(p):
            continue
        var key: int = p.get_instance_id()
        var prev: Dictionary = _prev_players.get(key, {})
        var alive := bool(p.get("alive"))
        var air_vy := float(prev.get("air_vy", 0.0))
        if not prev.is_empty():
            if bool(prev["alive"]) and not alive and p != local:
                _play_3d("death_fall", p.global_position + Vector3(0, 0.4, 0),
                    -7.0, randf_range(0.94, 1.05))
            if String(prev["weapon"]) != "buzzsaw" \
                    and String(p.get("weapon_id")) == "buzzsaw" and alive:
                if p == local:
                    _schedule(0.12, "pickup_lmg", null, -9.0)
                else:
                    _schedule(0.12, "pickup_lmg", p.global_position, -7.0)
            var shot_at := float(p.get("_last_shot_at"))
            if shot_at > float(prev["shot_at"]):
                _shot_heat = minf(1.0, _shot_heat + 0.10)  # v1.2 battle layer
            if shot_at > float(prev["shot_at"]) and p != local and alive \
                    and int(p.get("team")) != local_team and bool(local.get("alive")):
                _maybe_whiz(p, local)
            # v1.9.0 vault/climb grunt (player.gd only plays "jump")
            var vaults := int(p.get("vault_count")) + int(p.get("climb_count"))
            if vaults > int(prev.get("vaults", vaults)) and alive:
                var climb := int(p.get("climb_count")) \
                    > int(prev.get("climbs", 0))
                if p == local:
                    _schedule(0.05, "vault_grunt", null, -17.0,
                        randf_range(0.92, 1.05) * (0.88 if climb else 1.0))
                else:
                    _schedule(0.05, "vault_grunt", p, -13.0,
                        randf_range(0.92, 1.05) * (0.88 if climb else 1.0))
            # v1.9.0 landing depth: player.gd plays one fixed "land"
            # for fall > 3 m/s. Add a quiet step-down thud below that
            # and a land_hard layer (scaled by fall speed) above 7.5.
            var on_floor: bool = p.is_on_floor() \
                if p.has_method("is_on_floor") else true
            var vy := float((p.get("velocity") as Vector3).y)
            if not on_floor:
                air_vy = minf(air_vy, vy)
            elif not bool(prev.get("on_floor", true)) and alive \
                    and not (p.has_method("is_vaulting")
                        and bool(p.call("is_vaulting"))):
                var fall := -air_vy
                if fall > 7.5:
                    var k := clampf((fall - 7.5) / 6.0, 0.0, 1.0)
                    if p == local:
                        _play_2d("land_hard", lerpf(-15.0, -7.0, k),
                            lerpf(0.95, 0.82, k), "SFX")
                    else:
                        _play_3d("land_hard",
                            p.global_position + Vector3(0, 0.3, 0),
                            lerpf(-13.0, -6.0, k), lerpf(0.95, 0.82, k))
                elif fall > 2.2 and fall <= 3.0:
                    if p == local:
                        _play_2d("land", -23.0, 1.12, "SFX")
                    else:
                        _play_3d("land", p.global_position, -21.0, 1.12)
                air_vy = 0.0
            else:
                air_vy = 0.0
            var started := float(p.get("_reload_started"))
            var until := float(p.get("_reload_until"))
            if started > float(prev["reload_started"]) and until > now + 0.4:
                _schedule_reload_stages(p, local, until - started)
        _prev_players[key] = {"alive": alive,
            "shot_at": float(p.get("_last_shot_at")),
            "reload_started": float(p.get("_reload_started")),
            "weapon": String(p.get("weapon_id")),
            "vaults": int(p.get("vault_count")) + int(p.get("climb_count")),
            "climbs": int(p.get("climb_count")),
            "on_floor": p.is_on_floor() if p.has_method("is_on_floor") else true,
            "air_vy": air_vy if not prev.is_empty() else 0.0}
    # ---- grenade ground bounce (wall bounce handled in _play_3d) ----
    var grenades = _match_ref.get("_grenades")
    if grenades is Array:
        for g in grenades:
            var node: Node3D = g.get("node")
            if node == null or not is_instance_valid(node):
                continue
            var gkey: int = node.get_instance_id()
            var vy := float((g["vel"] as Vector3).y)
            var gprev: Dictionary = _prev_grenades.get(gkey, {})
            if not gprev.is_empty() and float(gprev["vy"]) < -2.2 and vy > 0.0 \
                    and node.global_position.y <= 0.14 \
                    and now - float(gprev["at"]) > 0.3:
                _play_3d("grenade_bounce", node.global_position, -14.0,
                    randf_range(0.88, 1.0))
                gprev["at"] = now
            _prev_grenades[gkey] = {"vy": vy,
                "at": float(gprev.get("at", 0.0))}
    # ---- local player state sounds ----
    var alive := bool(local.get("alive"))
    var health := float(local.get("health"))
    var stance := String(local.get("stance"))
    var scoped := alive and bool(local.get("ads")) \
        and String(local.get("weapon_id")) in ["marksman", "longshot"]
    if not _prev.is_empty():
        if not bool(_prev["alive"]) and alive:
            _play_2d("respawn", -8.0, 1.0, "SFX")
        if alive and bool(_prev["alive"]) and health - float(_prev["health"]) > 8.0:
            _play_2d("heal", -11.0, 1.0, "SFX")
        if alive and stance != String(_prev["stance"]):
            var vol := -18.0 if stance == "crouch" else (-14.0 if stance == "prone" else -20.0)
            _play_2d("stance_rustle", vol, 0.92 if stance == "prone" else 1.05, "SFX")
        if scoped and not bool(_prev["scoped"]):
            _play_2d("scope_in", -12.0, 1.0, "SFX")
        elif not scoped and bool(_prev["scoped"]) and alive:
            _play_2d("scope_out", -14.0, 1.0, "SFX")
    # v1.9.0 kill-streak announcements: kills chained inside 4 s.
    # Delayed 0.38 s so elimination/kill_confirm land first.
    var kills := int(local.get("kills"))
    if not _prev.is_empty():
        if bool(_prev["alive"]) and not alive:
            _streak = 0
        var gained := kills - int(_prev.get("kills", kills))
        if gained > 0 and alive:
            _streak = _streak + gained if now - _streak_last_kill_at <= 4.0 \
                else gained
            _streak_last_kill_at = now
            if _streak == 2:
                _schedule(0.38, "streak_double", null, -9.0)
            elif _streak == 3:
                _schedule(0.38, "streak_triple", null, -8.0)
            elif _streak >= 4:
                _schedule(0.38, "streak_rampage", null, -7.0,
                    1.0 + 0.04 * minf(float(_streak - 4), 4.0))
    _prev = {"alive": alive, "health": health, "stance": stance,
        "scoped": scoped, "kills": kills}
    # heartbeat + sprint breath run on poll time (0.08 s steps)
    if alive and health > 0.0 and health < 35.0:
        _heartbeat_t -= 0.08
        if _heartbeat_t <= 0.0:
            var frac := health / 35.0
            _heartbeat_t = lerpf(0.55, 1.05, frac)
            _play_2d("heartbeat", lerpf(-6.0, -16.0, frac), lerpf(1.12, 0.95, frac), "SFX")
    else:
        _heartbeat_t = 0.0
    if alive and bool(local.get("sprinting")):
        _breath_t -= 0.08
        if _breath_t <= 0.0:
            _breath_t = 2.4
            _play_2d("sprint_breath", -21.0, randf_range(0.95, 1.05), "SFX")
    else:
        _breath_t = 0.6
    # v1.9.0 scope breath: quiet cycle while scoped (no hold-breath
    # input exists yet; hook would be player.gd exposing breath_hold)
    if scoped:
        _scope_breath_t -= 0.08
        if _scope_breath_t <= 0.0:
            _scope_breath_t = 3.4
            _play_2d("scope_breath", -27.0, randf_range(0.95, 1.05), "SFX")
    else:
        _scope_breath_t = 1.4

func _maybe_whiz(shooter: Node3D, local: Node3D) -> void:
    var from: Vector3 = shooter.global_position + Vector3(0, 1.35, 0)
    var to_local: Vector3 = local.global_position + Vector3(0, 1.3, 0) - from
    var dist := to_local.length()
    if dist < 6.0 or dist > 45.0:
        return
    var dir := -shooter.global_transform.basis.z
    if dir.dot(to_local.normalized()) < 0.90:
        return  # not aimed anywhere near the local player
    var closest := from + dir * clampf(to_local.dot(dir), 0.0, dist)
    if closest.distance_to(local.global_position + Vector3(0, 1.3, 0)) > 2.6:
        return  # passes too wide to hear a crack
    _schedule(clampf(dist / 340.0, 0.02, 0.13), "bullet_whiz", closest,
        lerpf(-9.0, -19.0, dist / 45.0), randf_range(0.95, 1.08))

func _schedule_reload_stages(p: Node3D, local: Node3D, duration: float) -> void:
    # base reload clip already plays at t=0 (player.gd); stages land at
    # mag-out / mag-in / chamber fractions of THIS gun's reload time, so
    # a 2.0 s SMG and the 5.0 s LMG both stay in sync with the animation.
    var pitch := 1.0
    match String(p.get("weapon_id")):
        "wasp": pitch = 1.15
        "buzzsaw": pitch = 0.72
        "marksman", "longshot": pitch = 0.85
        "twin": pitch = 0.9
    var stages := [[0.16, "reload_mag_out", -14.0],
        [0.55, "reload_mag_in", -11.0], [0.86, "reload_chamber", -10.0]]
    for st in stages:
        if p == local:
            _schedule(duration * float(st[0]), st[1], null, float(st[2]), pitch)
        else:
            _schedule(duration * float(st[0]), st[1], p,
                float(st[2]) + 3.0, pitch)
