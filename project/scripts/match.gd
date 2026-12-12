extends Node3D
# Match manager: teams, bots, damage authority, respawn, score, LAN sync.

const PlayerScript := preload("res://scripts/player.gd")
const HudScript := preload("res://scripts/hud.gd")
const FeedbackScript := preload("res://scripts/feedback_overlay.gd")

var players: Array = []
var local_player: Player = null
var local_team := 0
var score := [0, 0]
var target_score := 40
var match_over := false
var mode := "bots"  # bots | sim | lan_host | lan_client
var map_info := {}
var hud: CanvasLayer
var _players_node: Node3D
var _lmg_node: Node3D
var _lmg_available := true
var _lmg_respawn_at := 0.0
var _pickups: Array = []  # {kind,pos,node,available,respawn_at,label}
var _profile_recorded := false  # profile accumulation happens once
var _pickup_req_at := 0.0  # LAN client pickup-request throttle
var _pickup_scan_t := 0.0  # Child AS: grant scan 20 Hz (bob per-frame)
var _team_list_t := 0.0
var _started_at := 0.0
var _grenades: Array = []  # {node, vel, fuse, thrower, gtype}
var _fire_zones: Array = []  # molotov {pos, until, thrower, tick}
var _smoke_clouds: Array = []  # smoke {node, until}
var _arc_dots: Array = []  # grenade throw arc preview (local human, hold G)
var feedback: CanvasLayer  # FeedbackOverlay: hitmarker/direction/vignette
var bot_difficulty := 1.0  # from GS.settings "bot_difficulty" (easy/normal/hard)
const DIFFICULTY_SCALE := {"easy": 0.55, "normal": 1.0, "hard": 1.45}
# v1.9 bot-AI calibration counters (sim/QA readout in main.gd; cheap,
# always on so a live match can be inspected the same way)
var bot_stats := {
    "lane_picks": [[0, 0, 0], [0, 0, 0]],  # per team [top, mid, bottom]
    "grenade_throws": 0, "grenade_dmg": 0.0, "grenade_kills": 0,
    "grenade_self_dmg": 0.0, "grenade_blocked": 0, "heals": 0,
    "reaction_samples": [],  # acquire -> first shot, seconds
    "ttk_samples": [],       # first damage of a life -> death, seconds
}
var _life_first_dmg := {}  # victim instance id -> time of first damage
var countdown_active := false
var _countdown_left := 0.0  # seconds until GO (3 -> 0)
var _countdown_step := -1    # last number announced (3/2/1/0=GO)
var _go_hide_at := 0.0
# v2.0 kill-streak / first-blood banner state. Mirrors sfx.gd's audio
# streak exactly (4 s chain window, reset on local death) so the HUD
# banner and the voice clip always agree.
var _streak_count := 0
var _streak_last_at := -99.0
var _first_blood_done := false
# v4.8: numeric respawn countdown (label used to sit static for 2.5 s)
var _respawn_deadline := 0.0
var _respawn_base := ""
const RESPAWN_TIME := 2.5  # 2.2 s body + 0.3 s (see _kill timers)
# v2.0 spawn camera sweep during the countdown (human local only)
var _intro_cam: Camera3D
var _intro_active := false
var _intro_t := 0.0
var _intro_dur := 3.0
var _intro_from := Vector3.ZERO
var _ping_t := 0.0           # LAN ping probe timer (WebSocket transport)
var _gyro_smooth := Vector3.ZERO
var _look_touch_id := -1  # aim finger (right half / classic right zone)
# v3.1 PUBG-halves (Omer point 8): LEFT half empty drag = camera
# free-look orbit, RIGHT half empty drag = aim (touch circle follows
# the finger, HUD draws both circles). Joystick/buttons still own
# their touches; fire stays button-only. Setting look_mode:
# "pubg_halves" (default) | "classic" (pre-v3.1 right-zone only).
var _cam_touch_id := -1
var _aim_origin := Vector2.ZERO
var _aim_pos := Vector2.ZERO
var _cam_origin := Vector2.ZERO
var _cam_pos := Vector2.ZERO
var _glint_t := 0.0  # scope-glint scan throttle (v0.7.0)
# LAN completeness (v0.9.0): host-owned med counts per guest token,
# departed-guest stats for reconnect restore, host-leave flow state.
var _med_state := {}      # token -> {bandages, medkits, last_heal}
var _departed := {}       # token -> {kills, deaths, ..., meds, at}
var _host_left := false
var _exiting := false
var _net_msg: CanvasLayer = null
var _net_weapon_sent := {}  # node name -> weapon last broadcast (host)
var _local_weapon_sent := ""
# v5.0 LAN stance sync: guest requests, host validates + broadcasts;
# host human + bots broadcast on change (poll in _sync_stance).
var _net_stance_sent := {}   # node name -> "stance|slide" last broadcast
var _local_stance_sent := ""  # guest: own sig last sent to host
var _local_stance_seq := 0    # guest: request sequence (stale-echo guard)
# Child BS: host 40 ms rate-drop par correction nahi bhejta tha aur
# guest sig sent mark kar chuka hota tha -- rapid toggle (prone->
# crouch <40 ms) host par hamesha ke liye purani stance par atka
# rehta tha. Guest ab unacked request 250 ms par dobara bhejta hai
# (max 4); host echo/correction/ack seq se ack hota hai. Correction-
# revert is liye nahi: stance toggle hai, revert user ka crouch
# kha jata. Retry guest-throttled hai, amplification nahi.
var _local_stance_acked_seq := 0  # guest: last seq host ne confirm kiya
var _local_stance_sent_at := 0    # guest: msec of last (re)send
var _local_stance_retries := 0    # guest: resends for current seq
var _net_stance_seq := {}     # host: node name -> last accepted guest seq
var _net_slide_since := {}   # node name -> msec host accepted the slide
var _net_slide_max_speed := {}  # node name -> fastest replicated speed
var _net_slide_cd_until := {}   # node name -> msec slide re-entry allowed
const NET_SLIDE_MAX_TIME := 1.25  # 0.85 slide + latency grace
const NET_SLIDE_SPEED_GRACE := 0.45  # s to prove real slide speed
const NET_SLIDE_MIN_SPEED := 2.0  # replicated m/s a real slide exceeds
# v5.1 LAN ADS/peek sync: same shape as stance. Guest requests, host
# validates (alive/stance/weapon/scope, rate limit) + broadcasts;
# host human + bots broadcast on change (poll in _sync_aim).
var _net_aim_sent := {}      # node name -> "ads|peek" last broadcast
var _net_aim_sent_at := {}   # node name -> msec of last broadcast
var _local_aim_sent := ""    # guest: own sig last sent to host
var _local_aim_seq := 0      # guest: request sequence (stale-echo guard)
var _local_aim_sent_at := 0  # guest: msec of last request (throttle)
var _net_aim_seq := {}       # host: node name -> last accepted guest seq
var _net_aim_req_at := {}    # host: peer id -> msec last processed request
var _net_aim_corr_at := {}   # host: peer id -> msec last correction sent
var _net_ads_fast_accum := {}  # node name -> s spent ADS-at-speed
var _aim_poll_last_ms := 0     # host _sync_aim poll timestamp
var _net_ads_cd_until := {}  # node name -> msec ADS re-entry allowed
var ads_speed_end_count := 0  # QA/debug: ADS-at-speed force-ends
const NET_AIM_GUEST_MS := 40   # guest send throttle (coalesced)
const NET_AIM_HOST_MS := 25    # host min interval between requests/peer
const NET_AIM_BCAST_MS := 33   # host min interval between broadcasts/player
const NET_ADS_MAX_SPEED := 3.4  # ADS move cap is 2.35 (scoped 1.6)
const NET_ADS_SPEED_GRACE := 0.60  # s over cap before force-end
# v5.2 LAN reload sync: same shape as stance/aim. Guest requests
# start/end, host validates (alive/weapon/ammo/slide, rate limit),
# derives the duration itself from weapon+attachments+ammo_left
# (guest never claims its own reload length) and broadcasts; host
# human + bots broadcast on change (poll in _sync_reload). Weapon
# switch during reload is legal and cancels it (local rule, mag
# NOT refilled); ADS while reloading is rejected host-side.
var _net_reload_sent := {}   # node name -> reload sig last broadcast
var _net_reload_weapon := {} # node name -> gun of last broadcast
var _local_reload_sent := "" # guest: own sig last sent to host
var _local_reload_seq := 0   # guest: request sequence (stale guard)
var _net_reload_seq := {}    # host: node name -> last accepted seq
var _net_reload_req_at := {} # host: peer id -> msec last request
var _net_reload_corr_at := {} # host: peer id -> msec last correction
const NET_RELOAD_HOST_MS := 25  # host min interval between requests
# v5.3 LAN ammo validation: the host puppet's ammo dict IS the ledger.
# It is seeded full at spawn, refilled by host _respawn/rematch, the
# ammo/LMG/enemy-weapon pickups and reload completion (player physics
# refill to mag+chamber), preserved per weapon across switches, and
# now decremented per accepted guest shot in net_shoot. A reload
# start must claim exactly the counted rounds or it is rejected with
# an ammo correction (net_ammo_sync) -- claiming extra rounds can no
# longer shorten an empty/shotgun reload, and shots while reloading
# or on an empty counted mag are rejected host-side. The grace below
# covers the guest finishing its reload one network hop before the
# host puppet timer expires: a completion end / first shot inside it
# finalizes the refill instead of reading as a cheat.
const NET_RELOAD_GRACE := 0.35  # s early-completion tolerance
var _net_ammo_corr_at := {} # host: peer id -> msec last ammo correction
var _net_shot_reject_at := {} # host: peer id -> msec last reject print
var net_shots_counted := 0  # QA/debug: accepted guest shots
var net_shot_rejects := 0   # QA/debug: rejected guest shots
var _net_buzz_held := {}    # node name -> LMG granted this life (empty belt still switchable to reload)
# v5.4 LAN fire-rate token bucket: per guest puppet, per weapon.
# Refill is exactly the weapon RPM (1/interval tokens/s, the same
# interval the guest cooldown enforces; attachments never change
# it). Capacity is 1 + floor(0.25 s / interval): a legit trigger
# held through a ~250 ms network stall delivers its shots bunched
# on arrival, and the burst allowance absorbs that bunch instead
# of eating legit rounds, while slow guns (interval > 0.25 s:
# shotgun/DMR/pump/bolt/crossbow/melee) stay capacity 1 so no
# instant double-tap exists where one shot is the whole threat.
# Viper/Bear/Falcon 3, Wasp/Hornet 6, Buzzsaw 4, pistol 2.
# Buckets are keyed by node+weapon and never reset by switch,
# reload, death or respawn (refill by elapsed time covers all of
# them: respawn 2.5 s > every interval), so cycling weapons or
# dying cannot mint a fresh burst; erased only when the puppet
# node is freed (peer left / replaced), so a reused node name
# starts clean. Only otherwise-accepted shots consume a token:
# frozen/bad-dir/reloading/empty/raise/origin rejects are checked
# first and leave the bucket untouched.
const NET_FIRE_BURST_WINDOW := 0.25  # s of jitter bunch absorbed
var _net_fire_buckets := {}  # node name -> weapon -> {tokens, at_ms}
var net_rate_rejects := 0  # QA/debug: fire-rate rejected guest shots
# v5.5 LAN weapon-raise gate + shot-origin validation. The v5.4
# bucket bounds each gun's RPM, but alternating two guns let each
# fire at its own RPM with no raise between them (the local
# _switch_until lock was never policed host-side). Now an accepted
# guest switch that actually changes the held weapon arms a host
# deadline: no shot from that puppet until switch_time*0.8 (the
# same 80% raise unlock the guest enforces locally) minus a
# latency grace, counted from when the host receives the switch
# request. A legit first shot (held/buffered trigger fires at the
# guest's raise end) reaches the host at raise-end plus one hop,
# while the request reached it one hop after the switch, so the
# hop cancels and the grace only has to absorb the guest's
# switch-poll delay (one _process frame) plus hop jitter between
# the two packets. 0.15 s covers both with margin and still
# leaves a real gate on every class: SMG/pistol/melee 0.21 s,
# AR 0.29 s, DMR/shotgun 0.33 s, crossbow 0.41 s, sniper 0.45 s,
# LMG 0.57 s. Every switch re-arms, so alternating cannot beat
# the raise; a same-weapon request arms nothing (no change, and
# host-granted equips -- enemy-weapon drop, respawn/rematch
# viper -- already hold the weapon when the guest's poll asks,
# matching their instant local equip with no raise). Erased when
# the puppet node is freed, like the fire buckets.
const NET_RAISE_GRACE := 0.15  # s of poll/hop jitter absorbed
var _net_raise_until_ms := {}  # node name -> msec first shot allowed
var net_raise_rejects := 0  # QA/debug: raise-gate rejected shots
# Shot origin: the guest claims its camera position, which in TPP
# legitimately sits metres from the eye, so the bound is derived
# from the camera rig, not guessed: spring arm 2.85 m hip +
# shoulder/peek x offset up to 1.17 m puts the lens <=3.09 m from
# the rig; the rig sits <=~0.95 m from eye_pos() (peek x 0.38,
# camera_height setting up to +0.5 m the host never sees, stance
# eye-glide lag between guest camera and host virtual eye); the
# puppet position itself lags the shot by the 50 ms SyncPos
# interval plus hop jitter (~0.75 m at slide speed). Sum ~4.8 m,
# bound 5.0 m. That still kills the real cheat (origin teleported
# across the map / behind the victim), and resolve_shot already
# resets an origin with no LOS from the eye back to the eye, so
# an in-bound origin cannot shoot through a wall the eye cannot
# see past. ADS/FPP origins are far inside the bound.
const NET_ORIGIN_MAX_DIST := 5.0  # m from puppet eye_pos()
var net_origin_rejects := 0  # QA/debug: origin rejected shots
var _next_drop_id := 1  # v4.2 enemy-weapon drop stable id (LAN sync)
# v3.2 med-stock decision (researched, DAMAGE-MATH.md v3.1 note closed):
# PUBG TDM (Mobile Warehouse 4v4-to-40 and PC Arcade 8v8) issues NO
# manual meds -- loadout = weapons/attachments/Lv2 armour, and healing
# is out-of-combat regen only (Mobile guides: hide and HP recovers;
# PC official rules: boost gauge 50% spawn, +50 kill/+20 assist, regen
# 10 HP/s after 5 s -- already implemented in Weapons.regen_step).
# Classic BR meds (bandage +10 cap 75 cast 4 s, first aid to 75 cast
# 6 s, med kit to 100 cast 8 s) belong to the loot economy; an 8 s
# cast exceeds our 2.5 s respawn, and the old instant +25 x3 + full
# medkit stacked a second heal system on top of regen. So starting
# stock is 0/0 for humans and bots alike (regen/boost is the heal).
# The host-validated heal machinery stays for LAN compatibility
# (reconnect restore / older peers) with classic effect numbers if
# stock is ever granted: bandage +10 capped at 75, medkit to 100.
# First aid has no slot (TDM issues none; HUD bag has two med rows).
const MED_BANDAGE_HEAL := 10.0
const MED_BANDAGE_CAP := 75.0
const MED_START_BANDAGES := 0
const MED_START_MEDKITS := 0
const HEAL_COOLDOWN := 0.9  # machinery guard only; no stock in TDM
const DEPARTED_TTL := 600.0  # reconnect K/D restore window (seconds)
const ATTACH_SLOTS := ["scope", "grip", "mag", "muzzle", "stock", "laser"]
const ATTACH_OPTIONS := {
    "scope": ["none", "iron", "red_dot", "holo", "scope2", "scope3", "scope4", "scope8"],
    "grip": ["none", "vertical", "angled", "foregrip"],
    "mag": ["standard", "extended", "quickdraw", "ext_mag"],
    "muzzle": ["none", "compensator", "suppressor"],
    "stock": ["none", "tactical"],
    "laser": ["none", "laser"],
}
var _glint_cd := {}  # enemy instance id -> next glint time
var glint_count := 0  # QA/debug: glints fired this match
# v1.2 killcam: after local death, camera cuts to the killer with a
# pulsing highlight ring/beam + name banner until respawn.
var _killcam_cam: Camera3D
var _killcam_killer: Player = null
var _killcam_until := 0.0
var _killcam_started_at := 0.0
var _killcam_from := Vector3.ZERO  # victim death position (look target)
var _killcam_ring: MeshInstance3D
var _killcam_beam: MeshInstance3D
var _killcam_label: Label3D
var killcam_count := 0  # QA/debug
# v1.2 bot radio barks: per-bot + global cooldowns, transition polling
var _bark_cd := {}        # instance id -> next bark time
var _bark_global_cd := 0.0
var _bark_prev := {}      # instance id -> {target, grenades, reloading}
var _bark_poll_t := 0.0
var bark_count := 0       # QA/debug

# Roster single-sourced in CharacterLook (bot looks are deterministic
# per name; loading prewarm builds exactly these looks).
const BOT_NAMES := CharacterLook.BOT_NAMES

func is_authority() -> bool:
    return not Net.is_online or Net.is_host

## PUBG TDM match-start countdown: 3-2-1-GO, everyone frozen at spawn
## (look around only), tick/go sounds, spawn protection starts at GO.
## LAN host runs it; a client joining mid-countdown gets the remaining
## time in the roster and freezes locally for the same duration.
func _begin_countdown(seconds: float) -> void:
    countdown_active = true
    _countdown_left = seconds
    _countdown_step = -1
    for p in players:
        p.frozen = true
        p.velocity = Vector3.ZERO
    _begin_intro_sweep(seconds)
    FxEffects.prewarm(self)  # v2.3 hang fix: compile FX shaders under countdown
    print("[MATCH] countdown ", seconds, "s, players frozen")

## v2.0 spawn sweep: during the countdown the camera glides from a
## high wide shot behind/above spawn down to the player's shoulder,
## then hands back to the player camera at GO. Human local only
## (sim keeps its overview cam); a mid-countdown LAN join sweeps
## proportionally less. Player yaw is read live for the end pose, so
## looking around during the countdown still lands correctly.
func _begin_intro_sweep(seconds: float) -> void:
    _intro_active = false
    if mode == "sim" or local_player == null \
            or local_player.mode != "human":
        return
    if _intro_cam == null:
        _intro_cam = Camera3D.new()
        _intro_cam.name = "IntroCam"
        _intro_cam.near = 0.1
        _intro_cam.far = 300.0
        add_child(_intro_cam)
    var fwd := Basis(Vector3.UP, local_player.yaw) * Vector3(0, 0, -1)
    var side := Vector3(-fwd.z, 0, fwd.x)
    var k := clampf(seconds / 3.0, 0.35, 1.0)
    _intro_from = local_player.global_position - fwd * (17.0 * k) \
        + side * (7.5 * k) + Vector3(0, 11.0 * k + 1.5, 0)
    _intro_t = 0.0
    _intro_dur = maxf(0.4, seconds)
    _intro_active = true
    _update_intro_sweep(0.0)

func _update_intro_sweep(delta: float) -> void:
    if not _intro_active or local_player == null:
        return
    _intro_t += delta
    var f := clampf(_intro_t / _intro_dur, 0.0, 1.0)
    var e := f * f * (3.0 - 2.0 * f)  # smoothstep
    var fwd := Basis(Vector3.UP, local_player.yaw) * Vector3(0, 0, -1)
    var side := Vector3(-fwd.z, 0, fwd.x)
    var end_pos := local_player.global_position - fwd * 3.4 \
        + side * 0.55 + Vector3(0, 2.05, 0)
    _intro_cam.global_position = _intro_from.lerp(end_pos, e)
    var look_wide := local_player.global_position + fwd * 30.0 \
        + Vector3(0, 1.2, 0)
    var look_end := local_player.global_position + fwd * 12.0 \
        + Vector3(0, 1.55, 0)
    _intro_cam.look_at(look_wide.lerp(look_end, e), Vector3.UP)
    _intro_cam.fov = lerpf(58.0, 72.0, e)
    _intro_cam.current = true

func _end_intro_sweep() -> void:
    if not _intro_active:
        return
    _intro_active = false
    if local_player and local_player.get_camera():
        local_player.get_camera().current = true

func _update_countdown(delta: float) -> void:
    if _go_hide_at > 0.0 and Time.get_ticks_msec() / 1000.0 >= _go_hide_at:
        _go_hide_at = 0.0
        if hud and hud.has_method("show_countdown"):
            hud.show_countdown("", "")
    if not countdown_active:
        return
    _countdown_left -= delta
    _update_intro_sweep(delta)
    if hud and hud.has_method("set_countdown_frac"):
        hud.set_countdown_frac(_countdown_left / 3.0)
    var step := int(ceil(_countdown_left))
    if _countdown_left > 0.0 and step != _countdown_step and step >= 1:
        _countdown_step = step
        Sfx.play("countdown_tick", -7.0)
        if hud and hud.has_method("show_countdown"):
            hud.show_countdown(str(step), "First to " + str(target_score) + " — taiyaar ho jao!")
    if _countdown_left <= 0.0:
        countdown_active = false
        _end_intro_sweep()
        for p in players:
            p.frozen = false
            p.invincible_until = Time.get_ticks_msec() / 1000.0 + 5.0
        Sfx.play("countdown_go", -5.0)
        Sfx.play("match_start", -6.0, 1.0, "Music")
        if hud and hud.has_method("show_countdown"):
            hud.show_countdown("GO!", "")
        _go_hide_at = Time.get_ticks_msec() / 1000.0 + 0.8
        _announce("Match started — first to " + str(target_score))
        print("[MATCH] GO")

## Live difficulty change from the pause/settings UI.
func set_bot_difficulty(name: String) -> void:
    GS.settings["bot_difficulty"] = name
    GS.save()
    bot_difficulty = float(DIFFICULTY_SCALE.get(name, 1.0))
    for p in players:
        if p.mode == "bot":
            p.bot_difficulty = bot_difficulty
    print("[MATCH] bot difficulty ", name, " x", bot_difficulty)

func start(p_mode: String, prebuilt_map: Node3D = null,
        prebuilt_info: Dictionary = {}) -> void:
    var start_t0 := Time.get_ticks_usec()
    mode = p_mode
    target_score = GS.match_target_score
    bot_difficulty = float(DIFFICULTY_SCALE.get(
        String(GS.settings.get("bot_difficulty", "normal")), 1.0))
    _started_at = Time.get_ticks_msec() / 1000.0
    var map_t0 := Time.get_ticks_usec()
    if prebuilt_map != null and not prebuilt_info.is_empty():
        # v1.3.0: adopt the loading-screen map subtree (already built
        # + shader-warmed); no map build in the match-start frame.
        if prebuilt_map.get_parent():
            prebuilt_map.get_parent().remove_child(prebuilt_map)
        add_child(prebuilt_map)
        map_info = prebuilt_info
    else:
        map_info = MapBuilder.build(self)
    var map_ms := (Time.get_ticks_usec() - map_t0) / 1000.0
    _players_node = Node3D.new()
    _players_node.name = "Players"
    add_child(_players_node)
    _build_pickups()
    Sfx.start_ambient()
    feedback = CanvasLayer.new()
    feedback.set_script(FeedbackScript)
    add_child(feedback)
    hud = CanvasLayer.new()
    hud.set_script(HudScript)
    add_child(hud)
    if mode == "bots" or mode == "lan_host":
        local_team = 0
        local_player = _spawn_player(0, String(GS.profile["name"]), "human", multiplayer.get_unique_id(), "P_" + str(multiplayer.get_unique_id()))
        _fill_bots()
        hud.build(self)
        # v3.2: HUD bag defaults (3/1) must not outlive TDM stock 0/0
        if hud.has_method("set_meds"):
            hud.set_meds(MED_START_BANDAGES, MED_START_MEDKITS)
        _begin_countdown(3.0)
        if mode == "lan_host":
            Net.peer_left.connect(_on_peer_left)
            Net.client_match_ready.connect(_on_peer_joined)
            # v4.2 lobby se aaye dost pehle se connected hain; jo ready
            # hain unhe foran adopt karo, baaki ready signal par aayenge
            for peer_id in Net.ready_peers():
                _on_peer_joined(int(peer_id))
            print("[NETTEST] HOST_READY room=", Net.room_name, " ips=", Net.get_local_ips())
    elif mode == "sim":
        local_team = 0
        _fill_bots(true)
        local_player = players[0]
        hud.build(self)
        if hud.has_method("set_meds"):
            hud.set_meds(MED_START_BANDAGES, MED_START_MEDKITS)
        _begin_countdown(3.0)
        var cam := Camera3D.new()
        cam.position = Vector3(0, 34, 38)
        add_child(cam)  # QA v0.8: look_at before add_child errored, cam unrotated
        cam.look_at(Vector3.ZERO)
        cam.current = true
        print("[SIM] bots match started, target=", target_score)
    elif mode == "lan_client":
        local_team = 1
        Net.set_match_ready()  # host ab roster bhej sakta hai
        # HUD built when roster arrives (needs local_player)
        Net.host_lost.connect(_on_host_lost)
        Net.reconnecting.connect(_on_reconnecting)
        Net.reconnected.connect(_on_reconnected)
        Net.reconnect_failed.connect(_on_reconnect_failed)
        print("[NETTEST] CLIENT_WAITING_ROSTER")
    print("[MATCH] start_ms=", snappedf((Time.get_ticks_usec() - start_t0) / 1000.0, 0.1),
        " map_ms=", snappedf(map_ms, 0.1),
        " prebuilt=", prebuilt_map != null)
    if mode != "sim" and not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _fill_bots(all_bots := false) -> void:
    var weapons_cycle := ["viper", "bear", "falcon", "marksman", "wasp", "viper", "bear", "twin"]
    # team coordination: lanes are dealt round-robin (shuffled per team)
    # so a whole team never rushes one lane; roles spread the push out
    var roles := ["rusher", "support", "anchor", "sniper"]
    for team in [0, 1]:
        var count := 4
        if not all_bots and team == 0:
            count = 3  # human + 3 bots
        var lanes := [0, 1, 2, 1]
        lanes.shuffle()
        for i in range(count):
            var idx := i if all_bots or team == 1 else i + 1
            var bname: String = BOT_NAMES[team][idx % 4]
            var bot := _spawn_player(team, bname, "bot", 1, "B_" + str(team) + "_" + str(idx))
            bot.switch_weapon(weapons_cycle[(idx + team * 3) % weapons_cycle.size()])
            bot.bot_difficulty = bot_difficulty
            var role: String = "sniper" if bot.weapon_id in ["marksman", "longshot"] \
                else roles[idx % roles.size()]
            bot.bot_init_route(_make_route(team, lanes[i], role),
                randf_range(0.85, 1.15), lanes[i], role)
            bot_stats["lane_picks"][team][lanes[i]] += 1

func _spawn_player(team: int, pname: String, pmode: String, peer: int,
        node_name: String, look_items := {}, attach := {},
        token := "") -> Player:
    var p := CharacterBody3D.new()
    p.set_script(PlayerScript)
    p.name = node_name
    # LAN identity before setup/_ready: look resolves correctly on first
    # build and ext-mag ammo sizes use the guest's own attachments.
    p.net_look_items = CharacterLook.sanitize_look_items(look_items)
    p.net_attach = sanitize_attachments(attach)
    p.net_token = token
    if pmode == "human" and peer == multiplayer.get_unique_id():
        if p.net_look_items.is_empty():
            p.net_look_items = CharacterLook.equipped_items()
        if p.net_token == "":
            p.net_token = _local_token()
    var spawn_t0 := Time.get_ticks_usec()
    p.setup(team, pname, pmode, peer, self)
    _players_node.add_child(p)  # _ready builds the model (look apply)
    print("[MATCH] spawn ", pname, " ms=",
        snappedf((Time.get_ticks_usec() - spawn_t0) / 1000.0, 0.1))
    p.global_position = _pick_spawn(team)
    p.yaw = -PI / 2.0 if team == 0 else PI / 2.0  # face centre
    p.rotation.y = p.yaw
    p.invincible_until = Time.get_ticks_msec() / 1000.0 + 5.0
    players.append(p)
    if Net.is_online:
        # position authority = owning peer (guest remote on the host
        # included; bots/host are peer 1). Passing 1 for remotes made
        # the host fight the guest's own movement replication.
        _add_synchronizer(p, peer)
    return p

## Two synchronizers (v0.9.0): position/rotation belong to the owning
## peer (guest movement), health belongs to the HOST alone — damage,
## regen and med heals are host-written, so no guest-side health write
## can fight/overwrite the host copy (the old single owner-authority
## synchronizer let the 0.5 s host state RPC clobber guest med heals).
func _add_synchronizer(p: Player, authority: int) -> void:
    var pos_sync := MultiplayerSynchronizer.new()
    pos_sync.name = "SyncPos"
    var pos_cfg := SceneReplicationConfig.new()
    for prop in ["position", "rotation"]:
        var path := NodePath(".:" + prop)
        pos_cfg.add_property(path)
        pos_cfg.property_set_replication_mode(path, SceneReplicationConfig.REPLICATION_MODE_ALWAYS)
        pos_cfg.property_set_spawn(path, true)
    pos_sync.replication_config = pos_cfg
    pos_sync.replication_interval = 0.05
    p.add_child(pos_sync)
    pos_sync.set_multiplayer_authority(authority)
    var hp_sync := MultiplayerSynchronizer.new()
    hp_sync.name = "SyncHealth"
    var hp_cfg := SceneReplicationConfig.new()
    var hp_path := NodePath(".:health")
    hp_cfg.add_property(hp_path)
    # Child AC: health was ALWAYS (unreliable, 20 Hz x 8 players even
    # at full HP / dead). ON_CHANGE sends reliably only when the value
    # actually changes; delta_interval keeps the old 20 Hz cadence
    # while regen/damage is moving it. The 0.5 s net_player_state RPC
    # remains as the belt-and-braces correction either way.
    hp_cfg.property_set_replication_mode(hp_path, SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
    hp_cfg.property_set_spawn(hp_path, true)
    hp_sync.replication_config = hp_cfg
    hp_sync.delta_interval = 0.05
    p.add_child(hp_sync)
    hp_sync.set_multiplayer_authority(1)  # host owns health, always

## v2.1 reconnect fix: queue_free() leaves the stale node in the tree
## until frame end, so the respawned same-name player was auto-renamed
## (@B_0_0@2) and every synchronizer packet for Players/B_0_0/SyncPos
## missed its node ("Node not found" + "Failed to get cached node"
## spam, ~500 lines in the v1.8 reconnect log, bots frozen on the
## rejoined client). Free immediately so names are reusable at once.
func _free_player_now(p: Player) -> void:
    if p == null or not is_instance_valid(p):
        return
    _net_fire_buckets.erase(p.name)  # v5.4: name reuse starts clean
    _net_raise_until_ms.erase(p.name)  # v5.5: same for raise gate
    # Child BO freed-instance fix: immediate free se pehle har jagah
    # se reference scrub karo. BL LAN flake mein guest join par
    # replaced bot free hua, lekin woh kisi victim ke
    # recent_damagers (6 s assist window) mein tha -- aglay _kill
    # par typed assign `var helper: Player = e["player"]` ne
    # "previously freed instance" SCRIPT ERROR diya (is_instance_
    # valid check us ke BAAD tha, kabhi chala hi nahi). Wohi stale
    # ref grenade/fire-zone thrower, bot target, killcam, aim
    # cache aur emote dict mein bhi reh sakta tha. Grenade/fire
    # dict mein thrower ka naam/team snapshot hai, is liye thrower
    # null karne par bhi kill credit/feed/score sahi rehta hai.
    var pid := p.get_instance_id()
    players.erase(p)  # BO: caller bhool jaye to bhi freed ref na rahe
    if local_player == p:
        local_player = null
    for q in players:
        if q != p:
            q.recent_damagers.erase(pid)
            if q._bot_target == p:
                q._bot_target = null
    for g in _grenades:
        if g.get("thrower") == p:
            g["thrower"] = null
    for z in _fire_zones:
        if z.get("thrower") == p:
            z["thrower"] = null
    if _killcam_killer == p:
        _killcam_killer = null
    if _aim_cache_target == p:
        _aim_cache_target = null
    if hud and hud.has_method("_stop_emote"):
        hud._stop_emote(pid)
    _life_first_dmg.erase(pid)
    # Name-keyed sync ledgers bhi saaf: same-name naya player purani
    # sig se pehli broadcast miss kar sakta tha, stale sane-pos par
    # teleport ho sakta tha, purana death stamp dead-man's frag
    # gate khol sakta tha.
    for ledger in [_net_weapon_sent, _net_stance_sent,
            _net_stance_seq, _net_slide_since, _net_slide_max_speed,
            _net_slide_cd_until, _net_aim_sent, _net_aim_sent_at,
            _net_aim_seq, _net_ads_fast_accum, _net_ads_cd_until,
            _net_reload_sent, _net_reload_weapon, _net_reload_seq,
            _net_buzz_held, _net_sane_pos, _died_at_ms]:
        ledger.erase(p.name)
    if p.get_parent():
        p.get_parent().remove_child(p)
    p.free()

## v2.1: synchronizer packets must not reach a peer before that peer
## has built the matching player node. A sync packet that arrives
## first poisons Godot's scene cache for that node path (every later
## packet fails the cached-node lookup, even after the node exists).
## Host hides syncs from a joining/spawning peer; the peer acks once
## its nodes exist (net_roster_ready / net_spawn_ready) and the host
## shows them again. Only the authority peer's visibility counts, so
## this gates host/bot SyncPos + every SyncHealth (host-owned).
func _set_sync_visibility(p: Player, peer_id: int, on: bool) -> void:
    for sync_name in ["SyncPos", "SyncHealth"]:
        var sync := p.get_node_or_null(sync_name) as MultiplayerSynchronizer
        if sync:
            sync.set_visibility_for(peer_id, on)

func _hide_all_syncs_from(peer_id: int) -> void:
    for p in players:
        _set_sync_visibility(p, peer_id, false)

## Spawn point with nobody standing on it (spawn-overlap prevention):
## prefer a point >1.4 m from every alive player, else the farthest point.
func _pick_spawn(team: int) -> Vector3:
    var spawns: Array = map_info["spawns"][team]
    var best: Vector3 = spawns[randi() % spawns.size()]
    var best_clear := -1.0
    for s in spawns:
        var clear := 999.0
        for p in players:
            if p.alive:
                clear = minf(clear, Vector2(s.x - p.global_position.x,
                    s.z - p.global_position.z).length())
        if clear > best_clear:
            best_clear = clear
            best = s
        if clear > 1.4 and randf() < 0.6:
            return s  # a clear point, with some randomness between them
    return best

var _net_sane_pos := {}  # player name -> last sane remote position (BK)
var net_pos_sanitized := 0  # QA/debug: NaN/absurd remote pos restores

func _physics_process(_delta: float) -> void:
    # Child BK LAN: guest apni position ka authority hai
    # (MultiplayerSynchronizer). NaN/Inf ya absurd position host
    # puppet par aaye to separate_pair ka overlap NaN ban kar
    # movable doosre player (bot/host) ko bhi NaN kar deta tha --
    # poison phailta tha. Remote pos sane hadd se bahar ho to
    # aakhri sane pos wapas; legit arena |x|<=41 |z|<=25 hai,
    # hadd us se oopar hai taake spawn/roof/jump kabhi na katay.
    # Child BT: guard sirf remote par tha -- guest ki apni body
    # NaN velocity se khud poison ho kar har frame NaN position
    # replicate karti rehti thi, host sanitize (physics) aur
    # synchronizer (20 Hz) ki race load par haar jati thi (BK pair
    # 2x fail). Ab har player: NaN/absurd pos aakhri sane par,
    # velocity zero, remote speed sample reset -- self-heal bhi,
    # host defense bhi.
    for p in players:
        var pos: Vector3 = p.global_position
        if is_finite(pos.x) and is_finite(pos.y) and is_finite(pos.z) \
                and absf(pos.x) <= 60.0 and absf(pos.z) <= 40.0 \
                and pos.y >= -5.0 and pos.y <= 30.0:
            _net_sane_pos[p.name] = pos
        else:
            net_pos_sanitized += 1
            p.global_position = _net_sane_pos.get(p.name,
                _pick_spawn(p.team))
            p.velocity = Vector3.ZERO
            p._remote_prev_valid = false
            p._remote_speed = 0.0
        if not (is_finite(p.velocity.x) and is_finite(p.velocity.y)
                and is_finite(p.velocity.z)):
            p.velocity = Vector3.ZERO
        if not (is_finite(p.rotation.x) and is_finite(p.rotation.y)
                and is_finite(p.rotation.z)):
            p.rotation = Vector3(0.0,
                p.yaw if is_finite(p.yaw) else 0.0, 0.0)
    # player-player separation: bodies never mix/overlap (bots included)
    # Child BC perf: har physics frame do range() arrays bantay thay.
    var n_players := players.size()
    var i := 0
    while i < n_players:
        var j := i + 1
        while j < n_players:
            Player.separate_pair(players[i], players[j])
            j += 1
        i += 1
    # safety net: nobody stays outside the arena or under the floor
    # (invisible boundary walls should make this unreachable)
    if is_authority():
        for p in players:
            if p.alive and p.mode != "remote" and (p.global_position.y < -3.0
                    or absf(p.global_position.x) > 41.0
                    or absf(p.global_position.z) > 25.0):
                print("[MATCH] boundary rescue ", p.pname, " from ", p.global_position)
                p.global_position = _pick_spawn(p.team)
                p.velocity = Vector3.ZERO

## Child M bot routes for the reference-picture layout (12 Dec):
## spawn wall |x|=33.5, THREE exits (centre gap + around the wall
## ends z=+-11.8), canopies behind the wall. Lane 0 = north flank
## (square block / angled block / pergola NW / diagonal N / train
## NE), lane 1 = centre (north of the west log pile, south of the
## west L leg, through the warehouse, north of the east L bar),
## lane 2 = south flank (train W / diagonal S / log pile S /
## pergola SE / open frame). Authored team-0 frame, rotated
## (-x,-z) for team 1; the pictured layout is near-rotational and
## every segment was swept both ways (tests/v26_route_test.gd).
const ROUTE_LANES := [
    [[-38.0, -11.8], [-32.0, -11.8], [-29.0, -14.2], [-23.0, -14.8],
     [-18.0, -14.6], [-13.0, -12.6], [-7.0, -11.2], [-1.0, -9.0],
     [6.0, -9.4], [9.0, -11.5], [13.0, -13.8], [19.0, -13.5],
     [24.0, -12.0], [29.0, -12.2], [32.0, -11.8]],
    # Child AO door funnel: [-12,0.6]->[-6,0] segment west door
    # (gap z -1.2..1.2, posts inner |z|=1.11) ko z=0.875 par cross
    # karta tha -- combat drift ke baad bot post/wall edge par phas
    # jata, aur resume-route nearest-waypoint andar walay bot ko
    # east wall ke paar [11,-0.6] bhej deta tha. Funnel points door
    # centre se guzarte hain; placement/geometry untouched.
    [[-36.6, 0.0], [-32.0, 0.0], [-27.0, 1.6], [-22.0, 1.8],
     [-17.0, 1.4], [-12.0, 0.6], [-10.5, 0.0], [-8.0, 0.0],
     [-6.0, 0.0], [0.0, 0.0], [6.0, 0.0], [8.0, 0.0], [10.5, 0.0],
     [11.0, -0.6], [16.0, -1.4], [21.0, -1.7], [26.0, -1.4],
     [29.0, -0.7], [32.0, 0.0]],
    [[-38.0, 11.8], [-32.0, 11.8], [-28.0, 12.3], [-23.0, 13.8],
     [-16.0, 15.2], [-10.0, 15.6], [-5.0, 16.6], [1.0, 15.4],
     [7.0, 14.2], [12.0, 11.9], [17.0, 14.6], [22.0, 13.8],
     [23.0, 14.2], [30.0, 13.6], [32.0, 11.8]],
]

func _route_pts(team: int, xz: Array, jitter := true) -> Array:
    var pts: Array = []
    for i in range(xz.size()):
        var p := Vector3(float(xz[i][0]), 0.0, float(xz[i][1]))
        if team == 1:
            p = Vector3(-p.x, 0.0, -p.z)  # rotational twin
        if jitter and i >= 3 and i < xz.size() - 2:
            p += Vector3(randf_range(-0.3, 0.3), 0,
                randf_range(-0.3, 0.3))
        pts.append(p)
    return pts

func _make_route(team: int, lane := -1, role := "",
        allow_roof := true) -> Array:
    if lane < 0:
        lane = randi() % 3
    # v1.5 vault shortcut: snipers sometimes take the indoor-container
    # roof (step crate 1.3 m -> roof 2.6 m, both climbs via try_vault)
    # and hold the sniper spot there instead of a ground lane
    if allow_roof and role == "sniper" and randf() < 0.55:
        return _make_roof_route(team, lane)
    return _route_pts(team, ROUTE_LANES[lane])

## Container-roof sniper route (v1.5, re-routed v2.6): free side exit
## -> centre corridor -> warehouse door (z=0) -> step crate at
## (+-4, +-3.2) -> indoor container roof (2.6 m) -> sniper spot facing
## the enemy side. Raised waypoints carry their height so player.gd
## probes climbs faster and dwells on the final spot. The bot vault
## probe does the actual mantles; no teleporting.
func _make_roof_route(team: int, lane: int) -> Array:
    var sz := -1.0 if lane == 0 else (1.0 if lane == 2
        else (1.0 if randf() < 0.5 else -1.0))
    # v1.6 fix kept: enter through the door (z=0) and only then turn
    # toward the step crate -- a diagonal across the warehouse wall
    # stuck-jumped forever. v3.0: approach via the centre spawn exit,
    # rounding the spawn-exit container end like lane 1.
    var pts := _route_pts(team, [[-36.6, 0.0], [-32.0, 0.0],
        [-27.0, 1.6], [-22.0, 1.8], [-17.0, 1.4], [-12.0, 0.6],
        [-10.5, 0.0]], false)
    var tail := [Vector3(-6.4, 0, 0), Vector3(-6.4, 0, sz * 3.2),
        Vector3(-4.0, 1.3, sz * 3.2), Vector3(-1.8, 2.6, sz * 3.2),
        Vector3(0.8, 2.62, sz * 3.2)]
    for p in tail:
        pts.append(Vector3(-p.x, p.y, -p.z) if team == 1 else p)
    return pts

## resume=true (v4.4 stuck recovery): trim the fresh route to the
## nearest ground waypoint from where the bot actually is, and keep
## a ground-level bot off the roof route -- the old full route sent
## mid-map bots back to their own spawn exit, and a sniper that fell
## off the indoor container re-took the roof route and pushed the
## container side under the final raised waypoint forever.
func bot_new_route(bot: Player, resume := false, avoid_lane := -1) -> void:
    # Child AS route-end loop (seed99 target10): bot enemy spawn exit
    # par route khatam karke fresh spawn-frame route leta tha, aur
    # player.gd pass-by usay wapas aakhri waypoint par le aata tha --
    # Shaheen (-31,12) par 6 s+ vel=0, stuck detector bhi khamosh
    # (move_dir accept-frame par zero). Resume par bot apni lane ke
    # aakhri point ke qareeb ho to wohi lane ULTI (return trip):
    # doosri lane ulti karne se pehla waypoint map ke paar hota hai.
    # avoid_lane se zyada zaroori hai -- wapas ka rasta yehi hai.
    var returning := false
    if resume and bot.bot_lane >= 0 and bot.bot_lane < 3 \
            and bot.global_position.y <= 1.5:
        var fin_arr: Array = ROUTE_LANES[bot.bot_lane][
            ROUTE_LANES[bot.bot_lane].size() - 1]
        var fin := Vector3(float(fin_arr[0]), 0.0, float(fin_arr[1]))
        if bot.team == 1:
            fin = Vector3(-fin.x, 0.0, -fin.z)
        returning = Vector2(bot.global_position.x - fin.x,
            bot.global_position.z - fin.z).length() < 4.5
    if returning:
        var rroute := _route_pts(bot.team, ROUTE_LANES[bot.bot_lane])
        rroute.reverse()
        bot.bot_init_route(rroute, bot._bot_skill, bot.bot_lane,
            bot.bot_role)
        bot_stats["lane_picks"][bot.team][bot.bot_lane] += 1
        if bot.team == local_team and bot.alive and not countdown_active:
            _bot_bark(bot, "bark_push", "Falling back "
                + ["top", "mid", "bottom"][bot.bot_lane] + "!")
        return
    # pick the lane fewest teammates are using (no 4-man single-lane rush)
    var counts := [0, 0, 0]
    for p in players:
        if p != bot and p.team == bot.team and p.mode == "bot" and p.alive:
            counts[clampi(p.bot_lane, 0, 2)] += 1
    # v1.9: random tie-break among least-used lanes (strict < biased
    # every tie toward top, then mid)
    var min_count: int = mini(counts[0], mini(counts[1], counts[2]))
    var options: Array = []
    for i in range(3):
        if counts[i] == min_count:
            options.append(i)
    # Child AO: stuck-escalation reroute current lane avoid kare --
    # tie par wohi lane dobara milna deadlock ko dobara banata tha.
    if avoid_lane >= 0 and options.size() > 1:
        options.erase(avoid_lane)
    elif avoid_lane >= 0 and options == [avoid_lane]:
        # least-used sirf wohi lane hai: doosri sab se kam wali lo
        var alt := -1
        var alt_count := 99
        for i in range(3):
            if i != avoid_lane and counts[i] < alt_count:
                alt_count = counts[i]
                alt = i
        if alt >= 0:
            options = [alt]
    var lane: int = options[randi() % options.size()]
    var route := _make_route(bot.team, lane, bot.bot_role,
        not resume or bot.global_position.y > 1.5)
    if resume and route.size() > 1:
        var best_i := 0
        var best_d := 1e9
        for i in range(route.size()):
            var wp: Vector3 = route[i]
            if wp.y > 1.5:
                continue  # never resume straight at a raised point
            var d := Vector2(bot.global_position.x - wp.x,
                bot.global_position.z - wp.z).length()
            if d < best_d:
                best_d = d
                best_i = i
        if best_i > 0:
            route = route.slice(best_i)
    bot.bot_init_route(route, bot._bot_skill, lane, bot.bot_role)
    bot_stats["lane_picks"][bot.team][lane] += 1
    if bot.team == local_team and bot.alive and not countdown_active:
        _bot_bark(bot, "bark_push", "Pushing " + ["top", "mid", "bottom"][lane] + "!")

## Cover points around the known hard cover (container stacks, warehouse
## doors/pillars, flank sheds, crouch crates). Returns the nearest point
## within 14 m that actually blocks the target's line of sight, else INF.
const COVER_POINTS := [
    # Child M reference layout cover (clear of geometry, swept in
    # tests/v26_route_test.gd)
    Vector3(-22.5, 0, -10.5), Vector3(-21.5, 0, -5.0),
    Vector3(-16.0, 0, -4.5), Vector3(-13.0, 0, -10.0),
    Vector3(-21.0, 0, 6.0), Vector3(-17.5, 0, 9.0),
    Vector3(-10.5, 0, -13.5), Vector3(-4.5, 0, 9.5),
    Vector3(-11.2, 0, 2.2), Vector3(26.0, 0, 8.5),
    Vector3(28.0, 0, 3.0), Vector3(16.5, 0, 10.5),
    Vector3(13.5, 0, 12.8), Vector3(7.0, 0, 14.0),
    Vector3(-1.0, 0, -9.0), Vector3(12.5, 0, -7.0),
    Vector3(25.0, 0, -1.8), Vector3(20.5, 0, -1.8),
    # warehouse doors (19x11 rectangle, doors x=+-9.5 z=+-5.5)
    Vector3(-11.0, 0, -2.5), Vector3(-11.0, 0, 2.5),
    Vector3(11.0, 0, -2.5), Vector3(11.0, 0, 2.5),
    Vector3(-2.5, 0, -7.5), Vector3(2.5, 0, -7.5),
    Vector3(-2.5, 0, 7.5), Vector3(2.5, 0, 7.5),
    # spawn-wall exit corners (three exits, both ends)
    Vector3(-32.6, 0, -9.6), Vector3(32.6, 0, 9.6),
    Vector3(-32.6, 0, 9.6), Vector3(32.6, 0, -9.6),
    Vector3(-32.6, 0, 2.4), Vector3(32.6, 0, -2.4),
    Vector3(-32.6, 0, -2.4), Vector3(32.6, 0, 2.4),
]

func bot_cover_point(bot: Player, target: Player) -> Vector3:
    var best := Vector3.INF
    var best_dist := 14.0
    var target_eye := target.global_position + Vector3(0, 1.35, 0)
    for c in COVER_POINTS:
        var d := bot.global_position.distance_to(c)
        if d >= best_dist:
            continue
        # cover only counts if the target cannot see a crouched bot there
        if has_los(target_eye, c + Vector3(0, 0.85, 0), target):
            continue
        # Child AO: cover point bot ki seedhi line mein reachable bhi
        # ho -- warna bot container/wall ke paar walay point ki taraf
        # beeline karke side par phasta tha (seed58 centre Baaz).
        # Smoke walking nahi rokta, is liye ignore_smoke.
        if d > 2.5 and not has_los(bot.eye_pos(),
                c + Vector3(0, 0.85, 0), bot, true):
            continue
        best = c
        best_dist = d
    return best

## Nearest hard-cover point regardless of enemy sightline (v1.9 low-HP
## retreat when no target is visible to test LOS against).
func bot_nearest_cover(bot: Player) -> Vector3:
    var best := Vector3.INF
    var best_dist := 18.0
    var fallback := Vector3.INF
    var fallback_dist := 18.0
    for c in COVER_POINTS:
        var d := bot.global_position.distance_to(c)
        if d < fallback_dist:
            fallback = c
            fallback_dist = d
        # Child AO: reachable (bot-LOS clear) cover prefer, upar wala
        # beeline-stuck retreat mein bhi hota tha
        if d < best_dist and (d <= 2.5 or has_los(bot.eye_pos(),
                c + Vector3(0, 0.85, 0), bot, true)):
            best = c
            best_dist = d
    return best if best != Vector3.INF else fallback

## Smoke blocks sight (v4.0): segment a-b passing through an active
## smoke cloud (centre within 0.85 x radius of the segment, cloud at
## least 0.35 s old so it has bloomed) counts as no line of sight.
## Bot perception, aim assist, scope glint and cover checks all route
## through has_los, so smoke is real cover for bots too.
func smoke_blocks(a: Vector3, b: Vector3) -> bool:
    var now := Time.get_ticks_msec() / 1000.0
    for c in _smoke_clouds:
        if now - float(c.get("born", 0.0)) < 0.35:
            continue
        var centre: Vector3 = c["pos"] + Vector3(0, 0.6, 0)
        var radius := float(c.get("radius", 2.6)) * 0.85
        var ab := b - a
        var t := 0.0
        if ab.length_squared() > 0.001:
            t = clampf((centre - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
        if a.lerp(b, t).distance_to(centre) < radius:
            return true
    return false

func has_los(a: Vector3, b: Vector3, exclude: Player,
        ignore_smoke := false) -> bool:
    if not ignore_smoke and smoke_blocks(a, b):
        return false
    var space := get_world_3d().direct_space_state
    var query := PhysicsRayQueryParameters3D.create(a, b, 1)
    if exclude:
        query.exclude = [exclude.get_rid()]
    return space.intersect_ray(query).is_empty()

# ---------------- shooting / damage (authority) ----------------
func resolve_shot(shooter: Player, origin: Vector3, dir: Vector3, weapon_id: String) -> void:
    if countdown_active or shooter.frozen:
        return
    var fx: Dictionary = shooter.attach_fx(weapon_id)
    if Net.is_online and not Net.is_host:
        # client: local tracer + sound, ask host to resolve
        Sfx.play(String(Weapons.get_data(weapon_id)["sound"]),
            -4.0 + float(fx.get("sound_db_delta", 0.0)),
            randf_range(0.97, 1.04) * (0.82 if bool(fx.get("suppressed", false)) else 1.0))
        var end := origin + dir * 120.0
        var hit := _raycast(origin, dir, Weapons.get_data(weapon_id)["range"], shooter)
        if not hit.is_empty():
            end = hit["position"]
            _spawn_impact(hit["position"], hit["normal"],
                FxEffects.surface_kind(hit), weapon_id)
        _spawn_muzzle(shooter, dir, weapon_id,
            bool(fx.get("suppressed", false)))
        _spawn_tracer(shooter.muzzle_global(), end, shooter.team, weapon_id)
        rpc_id(1, "net_shoot", origin, dir, weapon_id)
        return
    if not is_authority():
        return
    var data := Weapons.get_data(weapon_id)
    # suppressor: quieter + lower pitch (and no gunfire dot — player.gd
    # withholds the audible-shot stamp the minimap/compass poll)
    var snd_db := float(fx.get("sound_db_delta", 0.0))
    var snd_pitch := 0.82 if bool(fx.get("suppressed", false)) else 1.0
    if shooter == local_player:
        Sfx.play(String(data["sound"]), -4.0 + snd_db,
            randf_range(0.97, 1.04) * snd_pitch)
    else:
        Sfx.play_at(String(data["sound"]), shooter.global_position + Vector3(0, 1.3, 0),
            -2.0 + snd_db, randf_range(0.94, 1.05) * snd_pitch)
    if shooter.mode == "human" and bool(GS.settings.get("aim_assist", true)):
        var best: Player = null
        var best_angle := 0.055
        for p in players:
            if p.team == shooter.team or not p.alive:
                continue
            var to_p: Vector3 = (p.global_position + Vector3(0, 1.25, 0) - origin)
            if to_p.length() > 60.0:
                continue
            var ang := dir.angle_to(to_p.normalized())
            if ang < best_angle and has_los(origin, p.global_position + Vector3(0, 1.25, 0), shooter):
                best_angle = ang
                best = p
        if best:
            var target_dir := (best.global_position + Vector3(0, 1.25, 0) - origin).normalized()
            dir = dir.slerp(target_dir, 0.35).normalized()
    # TPP camera can sit behind/inside a wall the body is backed against;
    # a ray starting inside that wall would pass through it. If the
    # eye->camera segment is blocked, shoot from the eye instead.
    if shooter.mode == "human" and origin.distance_to(shooter.eye_pos()) > 0.4 \
            and not has_los(shooter.eye_pos(), origin, shooter):
        origin = shooter.eye_pos()
    _spawn_muzzle(shooter, dir, weapon_id, bool(fx.get("suppressed", false)))
    # spread cone in the shot's own frame (world-axis rotation skewed
    # the cone whenever the shooter pitched up/down)
    var right := dir.cross(Vector3.UP)
    if right.length() < 0.01:
        right = Vector3.RIGHT
    right = right.normalized()
    var up := right.cross(dir).normalized()
    for pellet in range(int(data["pellets"])):
        var spread: float = shooter.current_spread_rad()  # v4.8 ADS-blend cone
        var d := dir
        if spread > 0.0:
            d = d.rotated(up, randf_range(-spread, spread))
            d = d.rotated(right, randf_range(-spread, spread))
            d = d.normalized()
        # hitscan, first hit only: walls/containers/teammates block bullets,
        # there is NO penetration (PUBG TDM behaviour for these surfaces)
        var eff_range := float(data["range"]) * float(fx.get("range_mult", 1.0))
        var hit := _raycast(origin, d, eff_range, shooter)
        var end := origin + d * eff_range
        if not hit.is_empty():
            end = hit["position"]
            var collider = hit["collider"]
            if collider is Player and collider.team != shooter.team and collider.alive:
                var hit_h: float = hit["position"].y - collider.global_position.y
                var zone := Weapons.zone_for_height(hit_h,
                    collider.head_height(), collider.stance_top())
                var dmg := Weapons.damage_for_fx(weapon_id, zone,
                    shooter.global_position.distance_to(hit["position"]), fx)
                _spawn_impact(hit["position"], hit["normal"], "player",
                    weapon_id, 1.6 if zone == "head" else 1.0)
                shooter.shots_hit += 1
                _apply_damage(collider, dmg, shooter, weapon_id, zone == "head", zone)
            elif collider is Player and collider.team == shooter.team:
                pass  # teammate blocks the shot, no blood/hole FX
            else:
                # every pellet marks the wall (shotgun pattern of holes);
                # impact sound only on the first pellet to avoid stacking
                _spawn_impact(hit["position"], hit["normal"],
                    FxEffects.surface_kind(hit), weapon_id,
                    0.7 if int(data["pellets"]) > 1 else 1.0,
                    pellet == 0)
        # tracer leaves the barrel, lands exactly on the hit point
        _spawn_tracer(shooter.muzzle_global(), end, shooter.team, weapon_id)
        if Net.is_online:
            rpc("net_tracer", shooter.muzzle_global(), end, shooter.team,
                weapon_id)

func _raycast(origin: Vector3, dir: Vector3, max_dist: float, exclude: Player) -> Dictionary:
    var space := get_world_3d().direct_space_state
    var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * max_dist, 1 | 2)
    if exclude:
        query.exclude = [exclude.get_rid()]
    return space.intersect_ray(query)

func _apply_damage(victim: Player, dmg: float, attacker: Player, weapon_id: String,
        headshot: bool, zone := "torso", attacker_name := "",
        attacker_team := -1) -> void:
    # Child BO: attacker null ho sakta hai (grenade/fire thrower
    # match chhor gaya / replaced bot free ho gaya) -- naam/team
    # snapshot se kill credit phir bhi sahi team ko jata hai.
    if match_over or countdown_active or not victim.alive or victim.is_invincible():
        return
    var dealt := minf(dmg, maxf(0.0, victim.health))
    victim.health -= dmg
    if attacker and attacker.mode == "bot" and weapon_id == "grenade":
        if attacker == victim:
            bot_stats["grenade_self_dmg"] += dealt
        elif attacker.team != victim.team:
            bot_stats["grenade_dmg"] += dealt
    if attacker and attacker != victim and attacker.team != victim.team \
            and not _life_first_dmg.has(victim.get_instance_id()):
        _life_first_dmg[victim.get_instance_id()] = \
            Time.get_ticks_msec() / 1000.0
    if attacker and attacker != victim and attacker.team != victim.team:
        attacker.damage_dealt += dealt
        var key := attacker.get_instance_id()
        var entry: Dictionary = victim.recent_damagers.get(key,
            {"player": attacker, "dmg": 0.0, "at": 0.0})
        entry["dmg"] = float(entry["dmg"]) + dealt
        entry["at"] = Time.get_ticks_msec() / 1000.0
        victim.recent_damagers[key] = entry
        # LAN client attacker: host tells them to float the number locally
        if Net.is_online and Net.is_host and attacker.peer_id > 1:
            rpc_id(attacker.peer_id, "net_damage_number",
                victim.global_position + Vector3(0, 1.9, 0), dmg, headshot)
    # optional floating damage numbers (Settings key "damage_numbers",
    # default off like PUBG; the toggle UI lives in hud/settings files)
    if attacker == local_player and attacker != victim \
            and bool(GS.settings.get("damage_numbers", false)):
        _spawn_damage_number(victim.global_position + Vector3(0, 1.9, 0),
            dmg, headshot)
    victim.last_damage_time = Time.get_ticks_msec() / 1000.0
    victim.on_damaged(attacker, headshot)
    var killed := victim.health <= 0.0
    if attacker == local_player and attacker != victim:
        if bool(GS.settings.get("hitmarker", true)):
            feedback.show_hit(headshot, killed)
        if killed:
            Sfx.play("elimination", -5.0)
            Sfx.play("kill_confirm", -9.0)
            feedback.show_kill(("HEADSHOT  " if headshot else "") + "ELIMINATED " + victim.pname)
        elif headshot:
            Sfx.play("headshot", -8.0)
        else:
            Sfx.play("hitmarker", -10.0)
    if victim == local_player:
        hud.set_health(maxf(0.0, victim.health))
        feedback.set_health_frac(maxf(0.0, victim.health) / 100.0)
        Sfx.play("hurt", -8.0)
        victim.add_shake(0.22)
        if attacker and attacker != victim:
            var to_atk := attacker.global_position - victim.global_position
            var world_ang := atan2(-to_atk.x, -to_atk.z)
            feedback.show_damage(wrapf(victim.yaw - world_ang, -PI, PI))  # v1.7: +angle = attacker right (was mirrored)
    if Net.is_online:
        rpc("net_player_state", victim.name, victim.health, victim.alive, victim.global_position)
    if victim.health <= 0.0:
        _kill(victim, attacker, weapon_id, headshot,
            attacker_name, attacker_team)

var _dmg_numbers: Array = []  # {node, until}

func _spawn_damage_number(pos: Vector3, dmg: float, headshot: bool) -> void:
    # v4.5 OOM audit: hard cap, steal oldest (remove_child first --
    # queue_free alone leaves it counted, the killfeed-loop lesson)
    while _dmg_numbers.size() >= 24:
        var old: Dictionary = _dmg_numbers.pop_front()
        var old_node: Node = old["node"]
        if is_instance_valid(old_node):
            if old_node.get_parent():
                old_node.get_parent().remove_child(old_node)
            old_node.queue_free()
    var label := Label3D.new()
    label.text = str(int(roundf(dmg)))
    label.font_size = 72 if headshot else 56
    label.pixel_size = 0.004
    label.modulate = Color(1.0, 0.35, 0.25) if headshot else Color.WHITE
    label.outline_size = 12
    label.outline_modulate = Color(0, 0, 0, 0.85)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.no_depth_test = true
    add_child(label)
    label.global_position = pos + Vector3(randf_range(-0.25, 0.25), 0, 0)
    _dmg_numbers.append({"node": label,
        "until": Time.get_ticks_msec() / 1000.0 + 0.8})

func _update_damage_numbers(delta: float) -> void:
    # Child AS: duplicate() har frame allocate hota tha, khali list
    # par bhi (damage numbers default off hain). Reverse iterate.
    if _dmg_numbers.is_empty():
        return
    var now := Time.get_ticks_msec() / 1000.0
    for i in range(_dmg_numbers.size() - 1, -1, -1):
        var entry: Dictionary = _dmg_numbers[i]
        var node: Label3D = entry["node"]
        node.global_position.y += delta * 0.9
        var left := float(entry["until"]) - now
        node.modulate.a = clampf(left / 0.35, 0.0, 1.0)
        if now >= float(entry["until"]):
            node.queue_free()
            _dmg_numbers.remove_at(i)

@rpc("authority", "call_remote", "unreliable")
func net_damage_number(pos: Vector3, dmg: float, headshot: bool) -> void:
    if bool(GS.settings.get("damage_numbers", false)):
        _spawn_damage_number(pos, dmg, headshot)

## v2.0 streak/first-blood banner. Called after score[] is updated.
## First blood = first point of the match (same trigger as the sfx
## clip); streaks are the LOCAL player's chained kills inside 4 s,
## reset on local death — identical rules to sfx.gd's voice clips.
func _note_kill_banner(local_killer: bool, killer_name: String,
        killer_team: int, suicide: bool) -> void:
    if hud == null or not hud.has_method("show_streak_banner"):
        return
    if not _first_blood_done and int(score[0]) + int(score[1]) == 1:
        _first_blood_done = true
        var sub := "You drew first blood" if local_killer else \
            killer_name + " drew first blood"
        if killer_team != local_team and not local_killer:
            sub = killer_name + " drew first blood — jawab do!"
        hud.show_streak_banner("first_blood", sub)
        print("[MATCH] banner first_blood by ", killer_name)
        if local_killer and not suicide:
            _streak_count = 1
            _streak_last_at = Time.get_ticks_msec() / 1000.0
        return
    if not local_killer or suicide:
        return
    var now := Time.get_ticks_msec() / 1000.0
    _streak_count = _streak_count + 1 if now - _streak_last_at <= 4.0 else 1
    _streak_last_at = now
    if _streak_count == 2:
        hud.show_streak_banner("double", "2 kills in a row")
    elif _streak_count == 3:
        hud.show_streak_banner("triple", "3 kills in a row")
    elif _streak_count >= 4:
        hud.show_streak_banner("rampage",
            str(_streak_count) + " kills in a row")
    if _streak_count >= 2:
        print("[MATCH] banner streak x", _streak_count)

func _kill(victim: Player, attacker: Player, weapon_id: String,
        headshot: bool, attacker_name := "", attacker_team := -1) -> void:
    # Child BO: attacker null = thrower ja chuka hai; snapshot
    # naam/team istemal karo, warna "?" aur death suicide-scoring
    # (doosri team ko point) -- pehle yahan attacker.team par
    # crash hota tha agar freed thrower ki frag kill karti.
    var atk_name := attacker.pname if attacker else \
        (attacker_name if attacker_name != "" else "?")
    var atk_team := attacker.team if attacker else attacker_team
    if atk_team < 0 or atk_team > 1:
        atk_team = 1 - victim.team
    if _life_first_dmg.has(victim.get_instance_id()):
        var ttk: float = Time.get_ticks_msec() / 1000.0 \
            - float(_life_first_dmg[victim.get_instance_id()])
        _life_first_dmg.erase(victim.get_instance_id())
        if ttk < 30.0 and bot_stats["ttk_samples"].size() < 400:
            bot_stats["ttk_samples"].append(ttk)
    if attacker and attacker.mode == "bot" and weapon_id == "grenade" \
            and attacker.team != victim.team:
        bot_stats["grenade_kills"] += 1
    victim.alive = false
    _died_at_ms[victim.name] = Time.get_ticks_msec()
    victim.health = 0.0
    victim.deaths += 1
    var suicide := attacker == victim or atk_team == victim.team
    if suicide:
        score[1 - victim.team] += 1  # own-team kill points the other team
    else:
        if attacker:
            attacker.kills += 1
            if headshot:
                attacker.headshots += 1
        score[atk_team] += 1
    # assists: anyone else who dealt >=20 dmg in the last 6 s
    if not suicide:
        var now_k := Time.get_ticks_msec() / 1000.0
        for key in victim.recent_damagers:
            var e: Dictionary = victim.recent_damagers[key]
            # Child BO: untyped rakho -- typed assign freed instance
            # par is_instance_valid se pehle hi SCRIPT ERROR deta hai
            # (BL flake). _free_player_now scrub bhi karta hai, ye
            # doosri hifazat hai.
            var helper = e["player"]
            if helper != attacker and is_instance_valid(helper) \
                    and float(e["dmg"]) >= 20.0 and now_k - float(e["at"]) < 6.0:
                helper.assists += 1
    victim.recent_damagers.clear()
    victim.on_death(attacker)  # Death clip plays; body hidden just before respawn
    _drop_enemy_weapon(victim)  # v4.1: enemy weapon equip ke liye gira
    victim.set_deferred("collision_layer", 0)
    var wname: String = "P-Frag Grenade" if weapon_id == "grenade" \
        else String(Weapons.get_data(weapon_id)["name"])
    var feed := atk_name + "  [" + wname + (" ☠HS" if headshot else "") + "]  " + victim.pname
    if hud.has_method("add_kill_entry"):
        hud.add_kill_entry(atk_name, atk_team, wname,
            victim.pname, victim.team, headshot,
            attacker == local_player, victim == local_player)
    else:
        hud.add_killfeed(feed,
            Player.TEAM_COLORS[atk_team].lightened(0.35), "kill")
    _note_kill_banner(attacker == local_player, atk_name,
        atk_team, suicide)
    hud.set_score(score[0], score[1])
    print("[MATCH] kill ", feed, " | score ", score[0], "-", score[1])
    if Net.is_online:
        rpc("net_kill", atk_name, victim.pname, wname, headshot, atk_team, score[0], score[1], attacker.name if attacker else "", victim.name)
        _broadcast_stats()
        rpc("net_player_state", victim.name, 0.0, false, victim.global_position)
    if victim == local_player:
        _streak_count = 0  # v2.0: death breaks the streak (sfx mirror)
        _respawn_base = "ELIMINATED by " + atk_name + " — respawn in "
        _respawn_deadline = Time.get_ticks_msec() / 1000.0 + RESPAWN_TIME
        hud.show_respawn(_respawn_base + "2.5s")
        Sfx.play("eliminated", -7.0)
        if not suicide:
            _start_killcam(attacker, wname, headshot)
    # v1.2 barks: killer bot calls it, victim's bot teammates react
    if attacker and attacker.mode == "bot" and not suicide:
        _bot_bark(attacker, "bark_down", "Down!")
    elif victim.mode == "bot" and victim.team == local_team and not suicide:
        for p in players:
            if p.mode == "bot" and p.team == local_team and p.alive:
                _bot_bark(p, "bark_contact", "Contact!")
                break
    if attacker == local_player and headshot:
        GS.profile["headshots"] = int(GS.profile["headshots"]) + 1
    if score[0] >= target_score or score[1] >= target_score:
        _end_match(0 if score[0] >= target_score else 1)
        return
    await get_tree().create_timer(2.2).timeout
    if is_instance_valid(victim) and not victim.alive:
        victim.visible = false
    await get_tree().create_timer(0.3).timeout
    if is_instance_valid(victim) and not match_over:
        _respawn(victim)

func _respawn(p: Player) -> void:
    p.global_position = _pick_spawn(p.team)
    p.velocity = Vector3.ZERO
    p.health = 100.0
    p.alive = true
    p.visible = true
    p.collision_layer = 2
    p.invincible_until = Time.get_ticks_msec() / 1000.0 + 5.0
    for id in Weapons.DATA:
        p.ammo[id] = 0 if id == "buzzsaw" else p.mag_size(id)
    if p.weapon_id == "buzzsaw":
        p.switch_weapon("viper")  # LMG is lost on death; contest centre again
    _net_buzz_held.erase(p.name)
    p.grenades = Weapons.GRENADE_COUNT
    p.on_respawn()
    p.recent_damagers.clear()
    _life_first_dmg.erase(p.get_instance_id())
    if p.mode == "bot":
        bot_new_route(p)
    if p == local_player:
        _end_killcam()
        hud.set_health(100)
        hud.set_weapon()
        hud.show_respawn("")
        feedback.set_health_frac(1.0)
    if Net.is_online:
        rpc("net_player_state", p.name, 100.0, true, p.global_position)

## PUBG-style results payload: MVP (kills, then damage), per-team rows
## with K/D/A, damage dealt and accuracy. Sent whole to LAN clients.
func results_data(winning_team: int) -> Dictionary:
    if players.is_empty():  # host-leave teardown race guard
        return {"winner": winning_team, "score": [score[0], score[1]],
            "mvp": "", "rows": []}
    var mvp: Player = players[0]
    for p in players:
        if p.kills > mvp.kills or (p.kills == mvp.kills
                and p.damage_dealt > mvp.damage_dealt):
            mvp = p
    var rows: Array = []
    for p in players:
        rows.append({"name": p.pname, "team": p.team, "peer": p.peer_id,
            "kills": p.kills, "deaths": p.deaths, "assists": p.assists,
            "headshots": p.headshots, "shots_fired": p.shots_fired,
            "shots_hit": p.shots_hit,
            "damage": int(roundf(p.damage_dealt)),
            "accuracy": int(roundf(100.0 * float(p.shots_hit)
                / maxf(1.0, float(p.shots_fired)))),
            "mvp": p == mvp, "local": p == local_player})
    rows.sort_custom(func(a, b):
        if a["team"] != b["team"]:
            return a["team"] < b["team"]
        if a["kills"] != b["kills"]:
            return a["kills"] > b["kills"]
        return a["damage"] > b["damage"])
    return {"winner": winning_team, "score": [score[0], score[1]],
        "mvp": mvp.pname, "rows": rows}

func _end_match(winning_team: int) -> void:
    if match_over:
        return  # QA v0.8: simultaneous final kills must not re-end/re-RPC
    match_over = true
    var data := results_data(winning_team)
    var mvp_name := String(data["mvp"])
    print("[MATCH] END winner_team=", winning_team, " score=", score, " mvp=", mvp_name)
    if mode != "sim" and local_player and local_player.mode == "human":
        # GS headshots were already counted live in _kill on this device
        _record_local_result(winning_team == local_team, local_player.kills,
            local_player.deaths, local_player.headshots, local_player.assists,
            int(roundf(local_player.damage_dealt)), local_player.shots_fired,
            local_player.shots_hit, false)
    if hud.has_method("show_results"):
        hud.show_results(data)
    else:
        hud.show_end("VICTORY" if winning_team == local_team else "DEFEAT")
    Sfx.stop_ambient()
    Sfx.play("match_end_win" if winning_team == local_team else "match_end_lose",
        -6.0, 1.0, "Music")
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if Net.is_online and Net.is_host:
        rpc("net_match_end", winning_team, score[0], score[1], mvp_name, data["rows"])

## v0.8.0 profile accumulation: assists/damage/shots join kills/deaths
## in GS.profile + history + Account.record_match_result, so profile
## accuracy and avg damage show real numbers. Runs once per match
## (host/bots path from _end_match, LAN client from net_match_end).
func _record_local_result(won: bool, kills: int, deaths: int,
        headshots: int, assists: int, damage: int, shots_fired: int,
        shots_hit: int, count_headshots_in_gs: bool) -> void:
    if _profile_recorded or mode == "sim":
        return
    _profile_recorded = true
    GS.profile["matches"] = int(GS.profile["matches"]) + 1
    if won:
        GS.profile["wins"] = int(GS.profile["wins"]) + 1
    GS.profile["kills"] = int(GS.profile["kills"]) + kills
    GS.profile["deaths"] = int(GS.profile["deaths"]) + deaths
    if count_headshots_in_gs:
        GS.profile["headshots"] = int(GS.profile["headshots"]) + headshots
    GS.profile["assists"] = int(GS.profile.get("assists", 0)) + assists
    GS.profile["damage_total"] = int(GS.profile.get("damage_total", 0)) + damage
    GS.profile["shots_fired"] = int(GS.profile.get("shots_fired", 0)) + shots_fired
    GS.profile["shots_hit"] = int(GS.profile.get("shots_hit", 0)) + shots_hit
    var history: Array = GS.profile.get("history", [])
    history.push_front({"result": "WIN" if won else "LOSS",
        "score": str(score[0]) + "-" + str(score[1]),
        "kills": kills, "deaths": deaths, "assists": assists,
        "damage": damage, "shots_fired": shots_fired,
        "shots_hit": shots_hit,
        "accuracy": int(roundf(100.0 * float(shots_hit)
            / maxf(1.0, float(shots_fired))))})
    GS.profile["history"] = history.slice(0, 10)
    var xp_gain := 100 + (150 if won else 0) + kills * 10 + assists * 5
    var levels := GS.add_xp(xp_gain)
    if levels > 0:
        print("[MATCH] level up x", levels, " xp +", xp_gain)
    GS.save()
    var acc = get_node_or_null("/root/Account")
    if acc and acc.has_method("record_match_result"):
        acc.record_match_result({"won": won, "kills": kills,
            "deaths": deaths, "headshots": headshots, "assists": assists,
            "damage_total": damage, "shots_fired": shots_fired,
            "shots_hit": shots_hit})
    print("[MATCH] profile recorded K", kills, " D", deaths, " A", assists,
        " dmg=", damage, " shots=", shots_hit, "/", shots_fired)

func spawn_grenade(thrower: Player, origin: Vector3, dir: Vector3,
        fuse := Weapons.GRENADE_FUSE) -> void:
    if countdown_active:
        return
    if thrower and thrower.mode == "bot":
        bot_stats["grenade_throws"] += 1
    if Net.is_online and not Net.is_host:
        rpc_id(1, "net_grenade", origin, dir, fuse)
        _visual_grenade(origin, dir, thrower, fuse)
        return
    _visual_grenade(origin, dir, thrower, fuse)
    if Net.is_online:
        rpc("net_grenade_visual", origin, dir, fuse)

## Overcooked frag: bursts in the thrower's hand (self-damage, suicide
## scoring and killfeed all flow through the normal explosion path).
func explode_in_hand(thrower: Player) -> void:
    print("[MATCH] grenade overcooked in hand by ", thrower.pname)
    if Net.is_online and not Net.is_host:
        rpc_id(1, "net_explode_in_hand")
        _explode(thrower.eye_pos(), thrower)  # local FX; host does damage
        return
    _explode(thrower.eye_pos(), thrower)
    if Net.is_online:
        rpc("net_grenade_visual", thrower.eye_pos(), Vector3.UP, 0.01)

## Child AW host gate shared by both guest grenade RPCs: alive (or
## died <=1.2 s ago -- dead-man's frag, pin was out during wind-up),
## host ledger count > 0, 250 ms between throws (cook+release+press
## cannot legitimately beat that), match live. Spends one grenade.
func _net_grenade_spend(p: Player, sender: int) -> String:
    if countdown_active or match_over or p.frozen:
        return "frozen"
    if not p.alive and Time.get_ticks_msec() \
            - int(_died_at_ms.get(p.name, -100000)) > 1200:
        return "dead"
    if p.grenades <= 0:
        return "empty"
    var now := Time.get_ticks_msec()
    if now - int(_net_grenade_at.get(sender, -10000)) < 250:
        return "rate"
    _net_grenade_at[sender] = now
    p.grenades -= 1
    p.invincible_until = 0.0  # attacking ends spawn protection
    return ""

func _net_grenade_reject(sender: int, reason: String) -> void:
    net_grenade_rejects += 1
    print("[NETTEST] GRENADE_REJECT peer=", sender, " reason=", reason,
        " rejects=", net_grenade_rejects)

@rpc("any_peer", "call_remote", "reliable")
func net_explode_in_hand() -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    for p in players:
        if p.peer_id == sender and p.mode == "remote":
            var reason := _net_grenade_spend(p, sender)
            if reason != "":
                _net_grenade_reject(sender, "hand_" + reason)
                return
            _explode(p.eye_pos(), p)
            return

func _visual_grenade(origin: Vector3, dir: Vector3, thrower: Player,
        fuse := Weapons.GRENADE_FUSE) -> void:
    var gtype := thrower.grenade_type if thrower else "frag"
    var node := Node3D.new()
    var packed = load("res://assets/models_v03/grenade_" + gtype + ".glb")
    if packed:
        var inst: Node3D = packed.instantiate()
        if thrower and thrower.mode == "human":
            WeaponSkins.apply(inst, thrower.grenade_finish)
        node.add_child(inst)
    add_child(node)
    node.global_position = origin
    # Child BO: thrower naam/team snapshot -- thrower fuse ke
    # dauran free ho jaye (guest leave / bot replace) to bhi
    # explosion ka team-damage rule aur kill credit sahi rahe.
    _grenades.append({"node": node, "vel": dir * 17.0, "fuse": fuse,
        "thrower": thrower, "gtype": gtype,
        "thrower_name": thrower.pname if thrower else "",
        "thrower_team": thrower.team if thrower else -1})

func _update_grenades(delta: float) -> void:
    # substep at <=1/60 s so a 17 m/s grenade cannot tunnel through a
    # 0.35 m wall on a slow frame; each substep raycasts its segment and
    # bounces off walls/crates/containers/players (never passes through)
    if _grenades.is_empty():
        return  # Child AW: duplicate() x substeps har frame tha
    var steps := clampi(int(ceil(delta / (1.0 / 60.0))), 1, 6)
    var sub := delta / float(steps)
    for step_i in range(steps):
        # Child BG perf: duplicate() har substep allocate hota tha;
        # reverse index (explode beech mein erase karta hai, reverse
        # mein index mehfooz -- BC pickup wala pattern).
        var gi := _grenades.size() - 1
        while gi >= 0:
            var g: Dictionary = _grenades[gi]
            gi -= 1
            var node: Node3D = g["node"]
            g["fuse"] = float(g["fuse"]) - sub
            var vel: Vector3 = g["vel"]
            vel.y -= 14.0 * sub
            var from: Vector3 = node.global_position
            var to := from + vel * sub
            var space := get_world_3d().direct_space_state
            var query := PhysicsRayQueryParameters3D.create(from, to, 1 | 2)
            var thrower = g["thrower"]  # BO: untyped, freed-safe
            if thrower and is_instance_valid(thrower):
                query.exclude = [thrower.get_rid()]  # never bounce off own body
            var hit := space.intersect_ray(query)
            if not hit.is_empty():
                to = hit["position"] + hit["normal"] * 0.1
                # v1.4: soft impacts (underhand roll) keep rolling instead
                # of bouncing dead; hard lobs still bounce at 0.42
                var rest := 0.42 if vel.length() > 6.0 else 0.22
                vel = vel.bounce(hit["normal"]) * rest
                if (hit["normal"] as Vector3).y > 0.7 and absf(vel.y) < 1.6:
                    vel.y = 0.0  # settled into a roll
                if vel.length() > 1.4:
                    Sfx.play_at("grenade_bounce", to,
                        clampf(-20.0 + vel.length() * 0.7, -20.0, -10.0),
                        randf_range(0.8, 0.95))
            node.global_position = to
            if node.global_position.y < 0.1:
                node.global_position.y = 0.1
                if absf(vel.y) > 2.2:
                    vel.y = absf(vel.y) * 0.35
                    vel.x *= 0.7
                    vel.z *= 0.7
                else:
                    # rolling on the ground: gentle friction (~1.8 /s) so
                    # an underhand throw rolls out metres, not centimetres
                    vel.y = 0.0
                    var damp := maxf(0.0, 1.0 - 1.8 * sub)
                    vel.x *= damp
                    vel.z *= damp
                    var roll_speed := Vector2(vel.x, vel.z).length()
                    node.rotate_x(roll_speed * sub * 6.0)
                    # v1.7: rolling frag ticks softly (was silent)
                    g["roll_t"] = float(g.get("roll_t", 0.0)) - sub
                    if roll_speed > 1.2 and float(g["roll_t"]) <= 0.0:
                        g["roll_t"] = 0.30
                        Sfx.play_at("grenade_bounce", node.global_position,
                            -24.0 + minf(6.0, roll_speed), randf_range(0.62, 0.72))
            g["vel"] = vel
            if float(g["fuse"]) <= 0.0:
                _explode(node.global_position,
                    thrower if is_instance_valid(thrower) else null,
                    String(g.get("gtype", "frag")),
                    String(g.get("thrower_name", "")),
                    int(g.get("thrower_team", -1)))
                node.queue_free()
                _grenades.erase(g)

func _update_grenade_zones(delta: float) -> void:
    if _smoke_clouds.is_empty() and _fire_zones.is_empty():
        return  # Child AW: do duplicate() har frame, khali list par bhi
    var now := Time.get_ticks_msec() / 1000.0
    var ci := _smoke_clouds.size() - 1
    while ci >= 0:
        var c: Dictionary = _smoke_clouds[ci]
        ci -= 1
        var node: Node3D = c["node"]
        var left := float(c["until"]) - now
        if left <= 0.0:
            node.queue_free()
            _smoke_clouds.erase(c)
            continue
        var age := now - float(c.get("born", now))
        # bloom to full size over ~1.1 s, slow drift/rotation, fade last 3 s
        var grow := clampf(age / 1.1, 0.15, 1.0)
        node.scale = Vector3.ONE * (0.35 + 0.65 * grow)
        node.rotation.y += delta * 0.05
        if node.has_meta("mat"):
            var mat := node.get_meta("mat") as StandardMaterial3D
            var a := 0.95 * clampf(age / 0.5, 0.0, 1.0)
            if left < 3.0:
                a *= clampf(left / 3.0, 0.0, 1.0)
            mat.albedo_color.a = a
            if node.has_meta("mat_core"):
                (node.get_meta("mat_core") as StandardMaterial3D)\
                    .albedo_color.a = a * 0.9
    var zi := _fire_zones.size() - 1
    while zi >= 0:
        var z: Dictionary = _fire_zones[zi]
        zi -= 1
        if now >= float(z["until"]):
            _fire_zones.erase(z)
            continue
        z["tick"] = float(z["tick"]) - delta
        if float(z["tick"]) <= 0.0:
            z["tick"] = 0.5
            FxEffects.blast(self, z["pos"] + Vector3(
                randf_range(-1.2, 1.2), 0.25, randf_range(-1.2, 1.2)),
                1.5, "molotov")
            if is_authority():
                var z_thrower = z["thrower"]  # BO: untyped, freed-safe
                if not is_instance_valid(z_thrower):
                    z_thrower = null
                var z_team := int(z.get("thrower_team", -1))
                for p in players:
                    if p.alive and p.global_position.distance_to(z["pos"]) < 2.6:
                        if p != z_thrower and z_team >= 0 \
                                and p.team == z_team:
                            continue  # no team damage, thrower gaya ho tab bhi
                        _apply_damage(p, 7.0, z_thrower, "grenade",
                            false, "torso",
                            String(z.get("thrower_name", "")), z_team)

func _explode(pos: Vector3, thrower: Player, gtype := "frag",
        thrower_name := "", thrower_team := -1) -> void:
    if thrower:
        thrower_name = thrower.pname
        thrower_team = thrower.team
    if gtype == "smoke":
        Sfx.play_at("grenade_smoke", pos, 0.0)
        var cloud := FxEffects.smoke_cloud(self,
            pos + Vector3(0, 0.55, 0), 2.6)
        _smoke_clouds.append({"node": cloud, "pos": pos, "radius": 2.6,
            "born": Time.get_ticks_msec() / 1000.0,
            "until": Time.get_ticks_msec() / 1000.0 + 14.0})
        print("[MATCH] smoke grenade at ", pos.round())
        return
    if gtype == "stun":
        FxEffects.blast(self, pos + Vector3(0, 0.4, 0), 1.9, "stun")
        Sfx.play_at("grenade_stun", pos, 2.0)
        if is_authority():
            for p in players:
                if not p.alive:
                    continue
                var dist := pos.distance_to(
                    p.global_position + Vector3(0, 0.9, 0))
                if dist < 11.0 and has_los(pos + Vector3(0, 0.3, 0),
                        p.global_position + Vector3(0, 1.4, 0), p, true):
                    var dur := lerpf(3.2, 0.7,
                        clampf(dist / 11.0, 0.0, 1.0))
                    p.blind_until = Time.get_ticks_msec() / 1000.0 + dur
                    p.add_shake(0.45)
                    if p == local_player:
                        feedback.show_stun(dur)  # white-out (v4.0)
                        Sfx.play("stun_ring", -7.0)
                    elif Net.is_online and Net.is_host and p.peer_id > 1:
                        rpc_id(p.peer_id, "net_blind", dur)
        print("[MATCH] stun grenade at ", pos.round())
        return
    if gtype == "molotov":
        FxEffects.blast(self, pos + Vector3(0, 0.3, 0), 2.2, "molotov")
        Sfx.play_at("grenade_molotov", pos, 1.0)
        Sfx.play_at("molotov_crackle", pos, -3.0)
        _fire_zones.append({"pos": pos, "thrower": thrower, "tick": 0.0,
            "thrower_name": thrower_name, "thrower_team": thrower_team,
            "until": Time.get_ticks_msec() / 1000.0 + 7.0})
        print("[MATCH] molotov at ", pos.round())
        return
    FxEffects.blast(self, pos + Vector3(0, 0.4, 0), 3.2, "frag")
    Sfx.play_at("explosion", pos, 2.0)
    Sfx.play_at("impact_dirt", pos, -6.0, 0.72)  # debris thump layer
    if local_player and local_player.alive:
        var d := pos.distance_to(local_player.global_position)
        if d < 16.0:
            local_player.add_shake(clampf(1.0 - d / 16.0, 0.0, 0.8))
    print("[MATCH] grenade exploded at ", pos.round(), " by ", thrower_name if thrower_name != "" else "?")
    if not is_authority():
        return
    for p in players:
        if not p.alive:
            continue
        var dist := pos.distance_to(p.global_position + Vector3(0, 0.9, 0))
        # researched frag bands (Weapons.grenade_damage): lethal <=3.5 m,
        # moderate to 8.5 m, light to 10 m; walls/containers block blast.
        # v1.7: exposure sampled at 3 heights over the stance capsule
        # (single chest ray let a prone player behind low cover take full
        # damage, and a standing player behind a crate take none).
        if dist < Weapons.GRENADE_MAX_R:
            if p != thrower and thrower_team >= 0 \
                    and p.team == thrower_team:
                continue  # no team damage, thrower gaya ho tab bhi
            var top: float = p.stance_top()
            var exposed := 0
            for frac in [0.18, 0.55, 0.92]:
                if has_los(pos + Vector3(0, 0.3, 0),
                        p.global_position + Vector3(0, top * frac, 0), p, true):
                    exposed += 1
            if exposed == 0:
                continue  # fully behind cover: blast blocked
            var dmg := Weapons.grenade_damage(dist) \
                * (0.35 + 0.65 * float(exposed) / 3.0)
            if p == thrower:
                dmg *= Weapons.GRENADE_SELF_MULT
            _apply_damage(p, dmg, thrower, "grenade", false,
                "torso", thrower_name, thrower_team)

@rpc("any_peer", "call_remote", "reliable")
func net_grenade(origin: Vector3, dir: Vector3, fuse := Weapons.GRENADE_FUSE) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    for p in players:
        if p.peer_id != sender or p.mode != "remote":
            continue
        # Child AW: legit bounds from player.gd throw paths -- origin
        # is eye (or eye-0.52 underhand), dir length 0.29..1.18
        # (speed/17), fuse 0.08..1.94 after wind-up. Origin bound
        # reuses the shot bound (puppet lag); fuse/dir rejects kill
        # instant-burst-anywhere and railgun frags.
        var reason := ""
        if not (is_finite(origin.x) and is_finite(origin.y)
                and is_finite(origin.z) and is_finite(dir.x)
                and is_finite(dir.y) and is_finite(dir.z)
                and is_finite(fuse)):
            reason = "bad_vec"
        elif dir.length() < 0.2 or dir.length() > 1.25:
            reason = "bad_dir"
        elif fuse < 0.05 or fuse > Weapons.GRENADE_FUSE:
            reason = "bad_fuse"
        elif origin.distance_to(p.eye_pos()) > NET_ORIGIN_MAX_DIST:
            reason = "origin"
        if reason == "":
            reason = _net_grenade_spend(p, sender)
        if reason != "":
            _net_grenade_reject(sender, reason)
            return
        _visual_grenade(origin, dir, p, fuse)
        rpc("net_grenade_visual", origin, dir, fuse)
        return

@rpc("authority", "call_remote", "reliable")
func net_grenade_visual(origin: Vector3, dir: Vector3, fuse := Weapons.GRENADE_FUSE) -> void:
    _visual_grenade(origin, dir, local_player, fuse)

# ---------------- LAN emotes (v2.7.0) ----------------
# hud.gd owns the gesture; this is only the relay. Local human start/
# cancel: guest -> host request, host validates + applies + broadcasts
# to every guest (sender ignores its own echo by node name). Host local
# + host bot emotes broadcast directly. Remote-applied emotes are
# flagged in hud and never re-relayed, so no echo loop.
const EMOTE_STYLES := ["wave", "dance", "spin", "bow", "jump"]
var _emote_req_at := {}  # peer_id -> last accepted start msec (anti-spam)
# Child AW: grenade host ledger. net_grenade/net_explode_in_hand had
# NO validation -- a guest could RPC an instant-fuse frag at any map
# point, any velocity, forever (host puppet grenades count existed
# for pickups/respawn but was never spent). Rate + death stamps:
var _net_grenade_at := {}  # peer_id -> last accepted throw msec
var _died_at_ms := {}  # player name -> death msec (dead-man's frag)
var _profile_req_at := {}  # peer_id -> last net_profile msec
var net_grenade_rejects := 0  # QA/debug
# Child BC LAN audit: baaki any_peer RPCs par rate limit nahi thi --
# ping/emote-off/roster_ready/weapon/stance/heal/pickup spam se host
# broadcast/reply amplification hota tha (profile AW mein band hua,
# grenade bhi; ye reh gaye thay). Window legit istemal se bohat
# oopar hain (ping 2 s, stance change-only, weapon switch >120 ms).
var _net_rpc_at := {}  # "kind:peer" -> last accepted msec
var _net_spawn_ready_at := {}  # peer -> [window_start_ms, count]
var net_rate_drops := 0  # QA/debug: rate-limit par giray RPC

## True = guzarnay do. Drop par counter barhta hai (QA proof).
func _net_rate_ok(kind: String, sender: int, window_ms: int) -> bool:
    var key := kind + ":" + str(sender)
    var now := Time.get_ticks_msec()
    if now - int(_net_rpc_at.get(key, -1000000)) < window_ms:
        net_rate_drops += 1
        return false
    _net_rpc_at[key] = now
    return true
var _respawn_tenth := -1  # Child AW respawn label cache
var _emote_test_stage := 0
var _emote_test_t := 0.0

func net_emote_notify(p: Player, style: String, on: bool) -> void:
    if not Net.is_online or p == null or not is_instance_valid(p):
        return
    if Net.is_host:
        rpc("net_emote", p.name, style, on)
        print("[NETTEST] EMOTE_HOST_BROADCAST ", p.name, " ", style,
            " on=", on)
    elif p == local_player:
        rpc_id(1, "net_emote_request", style, on)
        print("[NETTEST] EMOTE_GUEST_REQUEST ", style, " on=", on)

@rpc("any_peer", "call_remote", "reliable")
func net_emote_request(style: String, on: bool) -> void:
    if not Net.is_host or not EMOTE_STYLES.has(style):
        return
    var sender := multiplayer.get_remote_sender_id()
    for p in players:
        if p.peer_id != sender or p.mode != "remote":
            continue
        if on:
            var now := Time.get_ticks_msec()
            if now - int(_emote_req_at.get(sender, -10000)) < 350:
                return  # spam guard; the running emote stays up
            if not p.alive or p.stance != "stand" or p.ads \
                    or countdown_active:
                return
            _emote_req_at[sender] = now
            if hud:
                hud.apply_remote_emote(p, style, true)
            if hud == null or not hud.emote_active(p):
                return  # hud gate rejected it: do not show peers either
        elif hud and hud.emote_active(p):
            # Child BC: off-branch par koi hadd nahi thi -- spam off
            # har dafa sab ko broadcast hota tha. Cancel sirf tab jab
            # emote asal mein chal raha ho, woh bhi 350 ms hadd mein.
            if not _net_rate_ok("emote_off", sender, 350):
                return
            hud.apply_remote_emote(p, style, false)
        elif not on:
            net_rate_drops += 1
            return  # band emote ka cancel: broadcast bekaar hai
        rpc("net_emote", p.name, style, on)
        print("[NETTEST] EMOTE_HOST_RELAY peer=", sender, " ", p.name,
            " ", style, " on=", on)
        return

@rpc("authority", "call_remote", "reliable")
func net_emote(node_name: String, style: String, on: bool) -> void:
    if local_player and node_name == local_player.name:
        return  # own emote already playing locally
    if not EMOTE_STYLES.has(style) or hud == null:
        return
    for p in players:
        if p.name == node_name:
            hud.apply_remote_emote(p, style, on)
            return
    print("[NETTEST] EMOTE_DROPPED no player ", node_name)

## Headless pair proof (--host-test/--join-test --ws --emote-test):
## each side waves once after GO, then cancels; both logs must show
## the other side's EMOTE_REMOTE_START + EMOTE_REMOTE_CANCEL.
func _update_emote_test(delta: float) -> void:
    if _emote_test_stage >= 2 or not Net.is_online \
            or not OS.get_cmdline_user_args().has("--emote-test"):
        return
    if countdown_active or local_player == null or not local_player.alive \
            or hud == null:
        return
    if Net.is_host and multiplayer.get_peers().is_empty():
        return
    if not Net.is_host and players.size() < 8:
        return
    local_player.touch_move = Vector2.ZERO  # stand still for the gesture
    _emote_test_t += delta
    # host waits longer: the guest may still be building its match
    # when the peer connects, and an emote is too short to replay
    var wait_s := 6.0 if Net.is_host and _emote_test_stage == 0 else 1.0
    if _emote_test_t < wait_s:
        return
    _emote_test_t = 0.0
    if _emote_test_stage == 0:
        if hud.play_local_emote("wave"):
            print("[NETTEST] EMOTE_TEST_SENT wave")
            _emote_test_stage = 1
        else:
            print("[NETTEST] EMOTE_TEST_RETRY wave blocked")
    else:
        hud._stop_emote(local_player.get_instance_id())
        print("[NETTEST] EMOTE_TEST_CANCEL_SENT")
        _emote_test_stage = 2

func update_grenade_arc(points: Array, underhand := false) -> void:
    # v1.5: the caller's flag is authoritative -- hud.gd/player.gd pass
    # throw_underhand() every frame, so the HUD throw toggle recolours
    # the arc (amber overhand / cyan underhand) the same frame it flips
    while _arc_dots.size() < points.size():
        var dot := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.045
        sphere.height = 0.09
        var m := StandardMaterial3D.new()
        m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        # amber = overhand lob, cyan = underhand roll (v1.4)
        m.albedo_color = Color(0.35, 0.9, 1.0, 0.9) if underhand \
            else Color(1.0, 0.85, 0.3, 0.85)
        m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        sphere.material = m
        dot.mesh = sphere
        add_child(dot)
        _arc_dots.append(dot)
    for i in range(_arc_dots.size()):
        var dm := (_arc_dots[i].mesh as SphereMesh).material as StandardMaterial3D
        if dm:
            dm.albedo_color = Color(0.35, 0.9, 1.0, 0.9) if underhand \
                else Color(1.0, 0.85, 0.3, 0.85)
        _arc_dots[i].visible = i < points.size()
        if i < points.size():
            _arc_dots[i].global_position = points[i]

func clear_grenade_arc() -> void:
    for dot in _arc_dots:
        dot.visible = false

## v0.7.0 scope-glint hook: a scoped (4x/8x ADS) enemy whose aim line
## passes near the local camera gives away a lens glint, PUBG-style.
## Throttled scan, per-enemy cooldown, LOS required (no through-wall
## glints), range window so point-blank/very far scopes stay clean.
func _update_scope_glints(delta: float) -> void:
    _glint_t -= delta
    if _glint_t > 0.0:
        return
    _glint_t = 0.12
    if match_over or countdown_active or local_player == null \
            or not local_player.alive:
        return
    var cam := local_player.get_camera()
    var cam_pos: Vector3 = cam.global_position if cam \
        else local_player.eye_pos()
    var now := Time.get_ticks_msec() / 1000.0
    for p in players:
        if p.team == local_team or not p.is_scoped():
            continue
        var eye: Vector3 = p.eye_pos()
        var dist: float = eye.distance_to(cam_pos)
        if dist < 10.0 or dist > 75.0:
            continue
        if now < float(_glint_cd.get(p.get_instance_id(), 0.0)):
            continue
        # aim line must pass near the camera (~5.7 degree cone)
        if p.aim_dir().angle_to((cam_pos - eye).normalized()) > 0.10:
            continue
        if not has_los(eye, cam_pos, p):
            continue
        _glint_cd[p.get_instance_id()] = now + randf_range(1.7, 2.6)
        glint_count += 1
        FxEffects.scope_glint(self, p.glint_pos(), 1.3)
        print("[MATCH] scope glint from ", p.pname, " dist=", snappedf(dist, 0.1))

## Impact FX + sound (v4.0): melee contact (pan_hit/crowbar_hit/
## sickle_hit/melee_hit), player blood, per-surface bullet impact
## clips. Sound is positional and quiet; caller gates pellet spam.
func _spawn_impact(pos: Vector3, normal := Vector3.UP, kind := "concrete",
        weapon_id := "", strength := 1.0, with_sound := true) -> void:
    var is_melee := weapon_id != "" and String(
        Weapons.get_data(weapon_id)["kind"]) == "Melee"
    if is_melee:
        FxEffects.melee_impact(self, pos, normal, weapon_id, kind == "player")
    else:
        FxEffects.impact(self, pos, normal, kind, strength)
    if not with_sound:
        return
    var clip := ""
    var db := -13.0
    if is_melee:
        match weapon_id:
            "pan": clip = "pan_hit"; db = -4.0
            "crowbar": clip = "crowbar_hit"; db = -6.0
            "sickle": clip = "sickle_hit"; db = -7.0
            _: clip = "melee_hit"; db = -7.0
        if kind != "player" and weapon_id in ["machete", "sickle"]:
            clip = "impact_wood" if kind == "wood" else "impact_metal"
            db = -11.0
    elif kind == "player":
        clip = "melee_hit"; db = -16.0
    else:
        clip = "impact_" + (kind if kind in ["metal", "wood", "glass",
            "dirt"] else "concrete")
        if kind == "grass":
            clip = "impact_dirt"
    Sfx.play_at(clip, pos, db, randf_range(0.94, 1.06))

# ------------------------------------------------------- v1.2 killcam --
## Simple killcam: 0.55 s of death-fall on the victim camera, then cut
## to a shoulder camera tracking the killer (highlight ring + beam +
## banner) until respawn restores the local camera. No replay buffer -
## it shows where the killer is NOW, which is the useful part in TDM.
func _start_killcam(killer: Player, wname: String, headshot: bool) -> void:
    if killer == null or killer == local_player or match_over:
        return
    _killcam_killer = killer
    _killcam_from = local_player.global_position
    _killcam_until = Time.get_ticks_msec() / 1000.0 + 2.45
    _killcam_started_at = Time.get_ticks_msec() / 1000.0
    killcam_count += 1
    if _killcam_cam == null:
        _killcam_cam = Camera3D.new()
        _killcam_cam.name = "KillcamCam"
        _killcam_cam.fov = 55.0
        _killcam_cam.near = 0.1
        _killcam_cam.far = 300.0
        add_child(_killcam_cam)
        var ring := TorusMesh.new()
        ring.inner_radius = 0.52
        ring.outer_radius = 0.66
        ring.rings = 28
        ring.ring_segments = 8
        _killcam_ring = MeshInstance3D.new()
        _killcam_ring.mesh = ring
        _killcam_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(_killcam_ring)
        var beam := CylinderMesh.new()
        beam.top_radius = 0.30
        beam.bottom_radius = 0.42
        beam.height = 3.4
        beam.radial_segments = 14
        _killcam_beam = MeshInstance3D.new()
        _killcam_beam.mesh = beam
        _killcam_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(_killcam_beam)
        var mat := StandardMaterial3D.new()
        mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        mat.albedo_color = Color(1.0, 0.30, 0.22, 0.85)
        mat.no_depth_test = true
        _killcam_ring.material_override = mat
        var bmat := mat.duplicate() as StandardMaterial3D
        bmat.albedo_color = Color(1.0, 0.30, 0.22, 0.16)
        _killcam_beam.material_override = bmat
        _killcam_label = Label3D.new()
        _killcam_label.font_size = 64
        _killcam_label.pixel_size = 0.005
        _killcam_label.modulate = Color(1.0, 0.45, 0.35)
        _killcam_label.outline_size = 14
        _killcam_label.outline_modulate = Color(0, 0, 0, 0.9)
        _killcam_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        _killcam_label.no_depth_test = true
        add_child(_killcam_label)
    _killcam_label.text = "▼ " + killer.pname
    _respawn_base = "KILLCAM — " + killer.pname + "  [" + wname \
        + (" ☠HS" if headshot else "") + "]  •  respawn in "
    hud.show_respawn(_respawn_base + "2.5s")
    print("[MATCH] killcam on ", killer.pname, " [", wname, "]")

func _end_killcam() -> void:
    _killcam_killer = null
    _killcam_until = 0.0
    if _killcam_ring: _killcam_ring.visible = false
    if _killcam_beam: _killcam_beam.visible = false
    if _killcam_label: _killcam_label.visible = false
    if local_player and local_player.get_camera():
        local_player.get_camera().current = true

func _update_killcam(delta: float) -> void:
    if _killcam_killer == null:
        return
    var now := Time.get_ticks_msec() / 1000.0
    if match_over or not is_instance_valid(_killcam_killer) \
            or (local_player and local_player.alive):
        _end_killcam()
        return
    if now >= _killcam_until:
        # low-FPS safety: if the cut never got a frame before expiry
        # (respawn is frame-delayed too), hold the killcam briefly so
        # the highlight actually shows; respawn still ends it above
        if _killcam_cam and not _killcam_cam.current:
            _killcam_until = now + 1.4
        else:
            _end_killcam()
            return
    var k := _killcam_killer
    var kp := k.global_position
    # highlight follows the killer, pulsing
    var pulse := 1.0 + 0.13 * sin(now * 9.0)
    _killcam_ring.visible = true
    _killcam_ring.global_position = kp + Vector3(0, 0.06, 0)
    _killcam_ring.scale = Vector3(pulse, 1.0, pulse)
    _killcam_beam.visible = true
    _killcam_beam.global_position = kp + Vector3(0, 1.7, 0)
    _killcam_label.visible = true
    _killcam_label.global_position = kp + Vector3(0, 2.45, 0)
    # camera: cut in after the death fall, then shoulder-track with a
    # slow push-in; look from killer toward where the victim fell
    if now - _killcam_started_at < 0.55:
        return  # first ~0.55 s stays on the victim's falling camera
    if not _killcam_cam.current:
        var to_victim := (_killcam_from - kp)
        to_victim.y = 0
        var back := to_victim.normalized() if to_victim.length() > 0.5 else Vector3.BACK
        var side := Vector3(-back.z, 0, back.x)
        _killcam_cam.global_position = kp - back * 4.6 + side * 1.6 + Vector3(0, 2.3, 0)
        _killcam_cam.current = true
        print("[MATCH] killcam cut to ", k.pname, " cam_current=",
            _killcam_cam.current)
    var focus := kp + Vector3(0, 1.35, 0)
    var desired := focus + (_killcam_cam.global_position - focus).normalized() \
        * lerpf(5.2, 3.9, clampf((now - _killcam_started_at - 0.55) / 1.9, 0.0, 1.0)) \
        + Vector3(0, 0.55, 0)
    _killcam_cam.global_position = _killcam_cam.global_position.lerp(
        desired, clampf(delta * 3.2, 0.0, 1.0))
    _killcam_cam.look_at(focus, Vector3.UP)

# --------------------------------------------------------- v1.2 barks --
## Original radio barks (squelch + formant-buzz calls, no speech):
## contact on first sighting, push on lane change, frag on throw,
## reload on reload start, down on kill. Teammates come over the radio
## (2D + feed line); enemies are positional so direction still matters.
func _bot_bark(bot: Player, sound: String, text: String) -> void:
    if bot == null or not bot.alive or countdown_active or match_over or hud == null:
        return
    var now := Time.get_ticks_msec() / 1000.0
    var key: int = bot.get_instance_id()
    if now < float(_bark_cd.get(key, 0.0)) or now < _bark_global_cd:
        return
    if local_player == null:
        return
    var dist := bot.global_position.distance_to(local_player.global_position)
    var pitch := 0.90 + float(absi(hash(bot.pname)) % 23) / 100.0
    if bot.team == local_team:
        Sfx.play(sound, -15.0, pitch)  # radio in the ear
        hud.add_killfeed("[radio] " + bot.pname + ": " + text,
            Color(0.65, 0.85, 1.0), "note")  # v4.9: capped, yields to kills
    else:
        if dist > 58.0:
            return  # too far to hear, and no free intel
        Sfx.play_at(sound, bot.global_position + Vector3(0, 1.5, 0),
            -6.0, pitch)
    _bark_cd[key] = now + randf_range(8.0, 13.0)
    _bark_global_cd = now + 2.4
    bark_count += 1
    print("[MATCH] bark ", bot.pname, " ", sound)

func _update_barks(delta: float) -> void:
    _bark_poll_t -= delta
    if _bark_poll_t > 0.0 or countdown_active or match_over:
        return
    _bark_poll_t = 0.25
    for p in players:
        if p.mode != "bot" or not p.alive:
            continue
        var key: int = p.get_instance_id()
        var prev: Dictionary = _bark_prev.get(key, {})
        var has_target: bool = p._bot_target != null \
            and is_instance_valid(p._bot_target) and p._bot_target.alive
        if not prev.is_empty():
            if has_target and not bool(prev["target"]):
                _bot_bark(p, "bark_contact", "Contact!")
            elif int(p.grenades) < int(prev["grenades"]):
                _bot_bark(p, "bark_frag", "Frag out!")
            elif p.is_reloading() and not bool(prev["reloading"]) \
                    and randf() < 0.4:
                _bot_bark(p, "bark_reload", "Reloading!")
        # Child AS: har poll (0.25 s) har bot par naya dict banta tha;
        # prev dict hi mutate karo, pehli dafa banao.
        if prev.is_empty():
            _bark_prev[key] = {"target": has_target,
                "grenades": p.grenades, "reloading": p.is_reloading()}
        else:
            prev["target"] = has_target
            prev["grenades"] = p.grenades
            prev["reloading"] = p.is_reloading()

func _announce(text: String) -> void:
    hud.add_killfeed(text, Color(1, 0.9, 0.5))

# ---------------- walk-over pickups (v0.8.0) ----------------
# Centre LMG + ammo boxes + frag grenades on the flank lanes. Local
# human honours Pick-Up settings: auto_pickup + pickup_style
# (auto = walk-over, tap = prompt button / F key), pickup_range,
# pickup_auto_equip (switch to LMG), auto_equip_attachments (LMG comes
# with its fitted set equipped for this match). Bots always walk-over
# at 2 m. LAN: host grants + syncs availability; a client detects
# walk-over/prompt locally (its own settings) and requests the grant.
const PICKUP_DEFS := [
    {"kind": "lmg", "pos": Vector3.ZERO, "label": "P-249",
        "respawn": 30.0},  # pos filled from map_info lmg_pos
    {"kind": "ammo", "pos": Vector3(-12, 0.35, -14), "label": "Ammo",
        "respawn": 20.0},
    {"kind": "ammo", "pos": Vector3(12, 0.35, 14), "label": "Ammo",
        "respawn": 20.0},
    {"kind": "grenade", "pos": Vector3(-12, 0.35, 14), "label": "P-Frag Grenade +1",
        "respawn": 20.0},
    {"kind": "grenade", "pos": Vector3(12, 0.35, -14), "label": "P-Frag Grenade +1",
        "respawn": 20.0},
]
const GRENADE_CAP := 4

func _build_pickups() -> void:
    _pickups.clear()
    for def in PICKUP_DEFS:
        var kind := String(def["kind"])
        var pos: Vector3 = map_info["lmg_pos"] if kind == "lmg" else def["pos"]
        var node := Node3D.new()
        node.position = pos + Vector3(0, 0.35, 0)
        add_child(node)
        if kind == "lmg":
            var packed = load(String(Weapons.get_data("buzzsaw")["model"]))
            if packed:
                var inst: Node3D = packed.instantiate()
                inst.scale = Vector3.ONE * float(
                    Weapons.get_data("buzzsaw")["view_scale"])
                inst.rotation.y = PI / 2.0
                node.add_child(inst)
            _lmg_node = node
        elif kind == "ammo":
            var mi := MeshInstance3D.new()
            var box := BoxMesh.new()
            box.size = Vector3(0.55, 0.32, 0.38)
            box.material = MapBuilder._mat(Color(0.32, 0.38, 0.22))
            mi.mesh = box
            node.add_child(mi)
            var lid := MeshInstance3D.new()
            var lid_box := BoxMesh.new()
            lid_box.size = Vector3(0.58, 0.07, 0.41)
            lid_box.material = MapBuilder._mat(Color(0.85, 0.62, 0.18))
            lid.mesh = lid_box
            lid.position.y = 0.19
            node.add_child(lid)
        else:  # grenade
            var mi := MeshInstance3D.new()
            var sphere := SphereMesh.new()
            sphere.radius = 0.17
            sphere.height = 0.40
            sphere.material = MapBuilder._mat(Color(0.22, 0.30, 0.20))
            mi.mesh = sphere
            node.add_child(mi)
            var pin := MeshInstance3D.new()
            var pin_box := BoxMesh.new()
            pin_box.size = Vector3(0.08, 0.14, 0.08)
            pin_box.material = MapBuilder._mat(Color(0.75, 0.75, 0.78))
            pin.mesh = pin_box
            pin.position.y = 0.26
            node.add_child(pin)
        var label := Label3D.new()
        label.text = String(def["label"])
        label.font_size = 72
        label.pixel_size = 0.005
        label.modulate = Color(1, 0.8, 0.25) if kind == "lmg" \
            else Color(0.75, 1.0, 0.7)
        label.outline_size = 14
        label.position.y = 0.75
        label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        label.no_depth_test = true
        node.add_child(label)
        _pickups.append({"kind": kind, "pos": pos, "node": node,
            "available": true, "respawn_at": 0.0,
            "respawn": float(def["respawn"]), "label": String(def["label"]),
            "base_y": node.position.y})

## v4.1 enemy weapon drop + v4.2 LAN sync: host drop banata hai, stable
## drop_id ke saath sab clients ko node milta hai; uthana host validate
## karta hai (distance + useful), grant sirf uthane wale ko, node sab
## se gayab. 25 s expiry bhi host broadcast karta hai.
func _drop_enemy_weapon(victim: Player) -> void:
    if Net.is_online and not Net.is_host:
        return
    var wid := victim.weapon_id
    if wid in Weapons.MELEE_IDS or wid == "buzzsaw":
        return
    var drop_id := _next_drop_id
    _next_drop_id += 1
    _spawn_weapon_drop(drop_id, wid, victim.global_position)
    if Net.is_online and Net.is_host:
        rpc("net_weapon_drop", drop_id, wid, victim.global_position)

func _spawn_weapon_drop(drop_id: int, wid: String, pos: Vector3) -> void:
    for pk in _pickups:
        if int(pk.get("drop_id", -1)) == drop_id:
            return
    var node := Node3D.new()
    node.position = pos + Vector3(0, 0.35, 0)
    add_child(node)
    var packed = load(String(Weapons.get_data(wid)["model"]))
    if packed:
        var inst: Node3D = packed.instantiate()
        inst.rotation.y = PI / 2.0
        node.add_child(inst)
    var label := Label3D.new()
    label.text = String(Weapons.get_data(wid)["name"]).to_upper()
    label.font_size = 64
    label.pixel_size = 0.005
    label.modulate = Color(1, 0.8, 0.25)
    label.outline_size = 14
    label.position.y = 0.75
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.no_depth_test = true
    node.add_child(label)
    _pickups.append({"kind": "enemy_weapon", "weapon": wid,
        "drop_id": drop_id,
        "pos": pos, "node": node, "available": true,
        "respawn_at": Time.get_ticks_msec() / 1000.0 + 25.0,
        "respawn": 99999.0, "label": String(Weapons.get_data(wid)["name"]),
        "base_y": node.position.y, "expires": true})

@rpc("authority", "call_remote", "reliable")
func net_weapon_drop(drop_id: int, wid: String, pos: Vector3) -> void:
    if Weapons.DATA.has(wid) and wid not in Weapons.MELEE_IDS \
            and wid != "buzzsaw":
        _spawn_weapon_drop(drop_id, wid, pos)

@rpc("authority", "call_remote", "reliable")
func net_weapon_drop_taken(drop_id: int, who: String) -> void:
    for pk in _pickups.duplicate():
        if int(pk.get("drop_id", -1)) == drop_id:
            if who != "":
                _announce(who + " ne enemy weapon uthaya: "
                    + String(pk["label"]))
            (pk["node"] as Node3D).queue_free()
            _pickups.erase(pk)
            return

@rpc("authority", "call_remote", "reliable")
func net_drop_grant(wid: String) -> void:
    if local_player and Weapons.DATA.has(wid):
        local_player.equip_enemy_weapon(wid)
        _local_weapon_sent = wid
        hud.set_weapon()

@rpc("any_peer", "call_remote", "reliable")
func net_drop_pickup_request(drop_id: int) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _net_rate_ok("drop_pickup", sender, 100):
        return
    for p in players:
        if p.peer_id == sender and p.alive and p.mode == "remote":
            for pk in _pickups:
                if int(pk.get("drop_id", -1)) == drop_id \
                        and p.global_position.distance_to(pk["pos"]) <= 5.0:
                    _grant_pickup(p, pk)
            return

func _set_pickup_available(pk: Dictionary, available: bool) -> void:
    pk["available"] = available
    (pk["node"] as Node3D).visible = available
    if String(pk["kind"]) == "lmg":
        _lmg_available = available
        _lmg_node.visible = available

func _pickup_useful(p: Player, pk: Dictionary) -> bool:
    match String(pk["kind"]):
        "ammo":
            return int(p.ammo[p.weapon_id]) < p.mag_size(p.weapon_id) \
                or p.is_reloading()
        "grenade":
            return p.grenades < GRENADE_CAP
        "enemy_weapon":
            # Carried-but-not-held still counts: walking over that
            # drop should equip it (the old carried check made a
            # secondary-slot weapon's drop permanently unusable).
            return String(pk.get("weapon", "")) != p.weapon_id
        _:  # LMG: re-grabbing at full belt just wastes the respawn
            return p.weapon_id != "buzzsaw" \
                or int(p.ammo.get("buzzsaw", 0)) < p.mag_size("buzzsaw")

## Grant a pickup (authority). Returns false when it would be wasted
## (full mag / grenade cap) so it stays on the ground.
func _grant_pickup(p: Player, pk: Dictionary) -> bool:
    # Child BC: countdown/match_over check yahan nahi tha -- local
    # scan gated tha lekin guest RPC (net_pickup_request) countdown
    # mein kharay kharay centre LMG utha sakta tha, GO se pehle.
    if countdown_active or match_over:
        return false
    if not pk["available"] or not p.alive or not _pickup_useful(p, pk):
        return false
    var kind := String(pk["kind"])
    var is_local_human: bool = p == local_player and p.mode == "human"
    match kind:
        "lmg":
            # auto-equip attachments: LMG arrives with its fitted set
            # (2x + ext belt box + foregrip + laser) for this match
            if p.mode == "bot" or (is_local_human and bool(
                    GS.settings.get("auto_equip_attachments", true))):
                p.set_match_attachments("buzzsaw", {"scope": "scope2",
                    "grip": "vertical", "mag": "extended",
                    "muzzle": "none", "stock": "tactical", "laser": "laser"})
            p.ammo["buzzsaw"] = p.mag_size("buzzsaw")
            _net_buzz_held[p.name] = true
            if p.mode == "bot" or (is_local_human and bool(
                    GS.settings.get("pickup_auto_equip", true))):
                p.switch_weapon("buzzsaw")
            _announce(p.pname + " picked up P-249!")
        "ammo":
            p.refill_current_mag()
        "grenade":
            p.grenades = mini(GRENADE_CAP, p.grenades + 1)
        "enemy_weapon":
            p.equip_enemy_weapon(String(pk["weapon"]))
            _announce(p.pname + " ne enemy weapon uthaya: "
                + String(Weapons.get_data(String(pk["weapon"]))["name"]))
    _set_pickup_available(pk, false)
    pk["respawn_at"] = Time.get_ticks_msec() / 1000.0 + float(pk["respawn"])
    if kind == "enemy_weapon" and not (Net.is_online and Net.is_host):
        (pk["node"] as Node3D).queue_free()
        _pickups.erase(pk)
    if is_local_human:
        Sfx.play("pickup_lmg" if kind == "lmg" else "pickup", -6.0)
        hud.set_weapon()
    else:
        Sfx.play_at("pickup", p.global_position, -4.0)
    print("[MATCH] pickup ", kind, " by ", p.pname)
    if Net.is_online and Net.is_host:
        if kind == "enemy_weapon":
            rpc("net_weapon_drop_taken", int(pk["drop_id"]), p.pname)
            if p.peer_id > 1 and p.mode == "remote":
                rpc_id(p.peer_id, "net_drop_grant", String(pk["weapon"]))
            (pk["node"] as Node3D).queue_free()
            _pickups.erase(pk)
        else:
            rpc("net_pickup_state", _pickups.find(pk), false, p.pname)
        if kind == "lmg" and p.mode == "remote":
            var att: Dictionary = p.net_attach.duplicate(true)
            att["buzzsaw"] = p.attach_selection("buzzsaw")
            rpc("net_player_profile", p.name, p.pname,
                p.net_look_items, att)
        if p.peer_id > 1 and p.mode == "remote":
            rpc_id(p.peer_id, "net_pickup_grant", kind,
                int(p.ammo.get("buzzsaw", 0)), p.grenades)
    return true

func _pickup_range_for(p: Player) -> float:
    if p == local_player and p.mode == "human":
        return clampf(float(GS.settings.get("pickup_range", 2.0)), 1.0, 4.0)
    return 2.0

func _pickup_is_auto(p: Player) -> bool:
    if p == local_player and p.mode == "human":
        return bool(GS.settings.get("auto_pickup", true)) \
            and String(GS.settings.get("pickup_style", "auto")) == "auto"
    return true  # bots / remote puppets (their client requests instead)

## Nearest available, useful pickup within the local human's range.
func _nearest_local_pickup() -> Dictionary:
    if local_player == null or not local_player.alive or match_over:
        return {}
    var best: Dictionary = {}
    var best_d := _pickup_range_for(local_player)
    for pk in _pickups:
        if not pk["available"] or not _pickup_useful(local_player, pk):
            continue
        var d: float = local_player.global_position.distance_to(pk["pos"])
        if d <= best_d:
            best_d = d
            best = pk
    return best

## Manual pickup (F key / HUD prompt tap).
func try_manual_pickup() -> void:
    var pk := _nearest_local_pickup()
    if pk.is_empty():
        return
    if is_authority():
        _grant_pickup(local_player, pk)
    elif Net.is_online:
        if String(pk["kind"]) == "enemy_weapon":
            rpc_id(1, "net_drop_pickup_request", int(pk["drop_id"]))
        else:
            rpc_id(1, "net_pickup_request", _pickups.find(pk))

func _update_pickups() -> void:
    var now := Time.get_ticks_msec() / 1000.0
    # Child BC perf: bob ka sin + Time har pickup par alag banta tha;
    # aik dafa hisaab, sab par wohi.
    var bob := sin(Time.get_ticks_msec() / 400.0) * 0.10
    var spin := get_process_delta_time() * 1.2
    for pk in _pickups:
        var node := pk["node"] as Node3D
        if pk["available"]:
            node.rotation.y += spin
            node.position.y = float(pk["base_y"]) + bob
    if match_over or countdown_active:
        if hud and hud.has_method("show_pickup_prompt"):
            hud.show_pickup_prompt("")
        return
    # Child AS: grant scan har frame 5 pickup x 8 player distance_to
    # + settings lookups + duplicate() tha. 20 Hz par walk-over
    # 50 ms late grant hota hai -- feel waisa, kaam 1/3. Prompt
    # neeche per-frame hi hai (sirf local player).
    _pickup_scan_t -= get_process_delta_time()
    var scan_due := _pickup_scan_t <= 0.0
    if scan_due:
        _pickup_scan_t = 0.05
    if is_authority() and scan_due:
        # Child BC perf: duplicate() + `pk not in` scan hata kar
        # reverse index -- grant beech mein pk erase kar sakta hai,
        # reverse mein baaki index mehfooz rehte hain.
        for pk_i in range(_pickups.size() - 1, -1, -1):
            var pk: Dictionary = _pickups[pk_i]
            if pk.get("expires", false) and now >= float(pk["respawn_at"]):
                (pk["node"] as Node3D).queue_free()
                _pickups.erase(pk)
                continue
            if not pk["available"]:
                if now >= float(pk["respawn_at"]):
                    _set_pickup_available(pk, true)
                    if Net.is_online:
                        rpc("net_pickup_state", _pickups.find(pk), true, "")
                continue
            # QA v0.8: contested pickup goes to the NEAREST player, not
            # the first in roster order (team 0 always won ties before)
            var best_p: Player = null
            var best_d := INF
            for p in players:
                if not p.alive or p.mode == "remote":
                    continue  # remote: their client requests (own settings)
                if not _pickup_is_auto(p):
                    continue
                var d: float = p.global_position.distance_to(pk["pos"])
                if d <= _pickup_range_for(p) and d < best_d:
                    best_d = d
                    best_p = p
            if best_p:
                _grant_pickup(best_p, pk)
    elif scan_due and Net.is_online and local_player \
            and local_player.alive and _pickup_is_auto(local_player):
        # LAN client walk-over: detect locally, host validates + grants
        var pk := _nearest_local_pickup()
        if not pk.is_empty() and now >= _pickup_req_at:
            _pickup_req_at = now + 0.6
            rpc_id(1, "net_pickup_request", _pickups.find(pk))
    # manual prompt for the local human (tap style / auto off)
    # Child BC perf: nearest scan + string har frame banta tha;
    # prompt 20 Hz scan par hi refresh ho (grant scan wohi cadence).
    if scan_due and hud and hud.has_method("show_pickup_prompt"):
        var prompt := ""
        if local_player and local_player.mode == "human" \
                and not _pickup_is_auto(local_player):
            var pk := _nearest_local_pickup()
            if not pk.is_empty():
                prompt = "F / Tap — Pick up " + String(pk["label"])
        hud.show_pickup_prompt(prompt)

@rpc("any_peer", "call_remote", "reliable")
func net_pickup_request(idx: int) -> void:
    if not Net.is_host or idx < 0 or idx >= _pickups.size():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _net_rate_ok("pickup", sender, 100):
        return
    for p in players:
        if p.peer_id == sender and p.alive:
            var pk: Dictionary = _pickups[idx]
            # generous slack: client range setting up to 4 m + lag
            if p.global_position.distance_to(pk["pos"]) <= 5.0:
                _grant_pickup(p, pk)
            return

@rpc("authority", "call_remote", "reliable")
func net_pickup_state(idx: int, available: bool, who: String) -> void:
    if idx < 0 or idx >= _pickups.size():
        return
    var pk: Dictionary = _pickups[idx]
    _set_pickup_available(pk, available)
    if not available and who != "" and String(pk["kind"]) == "lmg":
        _announce(who + " picked up P-249!")

@rpc("authority", "call_remote", "reliable")
func net_pickup_grant(kind: String, buzz_ammo: int, grenades: int) -> void:
    if local_player == null:
        return
    match kind:
        "lmg":
            if bool(GS.settings.get("auto_equip_attachments", true)):
                local_player.set_match_attachments("buzzsaw",
                    {"scope": "scope2", "grip": "vertical",
                    "mag": "extended", "muzzle": "none",
                    "stock": "tactical", "laser": "laser"})
            local_player.ammo["buzzsaw"] = maxi(buzz_ammo,
                local_player.mag_size("buzzsaw"))
            if bool(GS.settings.get("pickup_auto_equip", true)):
                local_player.switch_weapon("buzzsaw")
        "ammo":
            local_player.refill_current_mag()
        "grenade":
            local_player.grenades = grenades
    Sfx.play("pickup_lmg" if kind == "lmg" else "pickup", -6.0)
    hud.set_weapon()

func _process(delta: float) -> void:
    _update_countdown(delta)
    if _respawn_deadline > 0.0 and hud:
        var left := _respawn_deadline - Time.get_ticks_msec() / 1000.0
        if left <= 0.0 or (local_player and local_player.alive):
            _respawn_deadline = 0.0
            _respawn_tenth = -1
        else:
            # Child AW: string + label relayout sirf tenth badle par
            var tenth := int(maxf(left, 0.0) * 10.0)
            if tenth != _respawn_tenth:
                _respawn_tenth = tenth
                hud.show_respawn(_respawn_base
                    + String.num(maxf(left, 0.0), 1) + "s")
    _update_emote_test(delta)
    _update_lan_ping(delta)
    _update_grenades(delta)
    _update_grenade_zones(delta)
    _update_scope_glints(delta)
    # stun-blinded bots cannot track: drop target while blind (v4.0)
    var _now_s := Time.get_ticks_msec() / 1000.0
    for p in players:
        if p.mode == "bot" and p.alive and p.blind_until > _now_s:
            p._bot_target = null
    _update_damage_numbers(delta)
    _update_killcam(delta)
    _update_barks(delta)
    _apply_gyro(delta)
    _apply_aim_assist(delta)
    if local_player and feedback:
        feedback.set_health_frac(maxf(0.0, local_player.health) / 100.0)
    _update_pickups()
    if is_authority() and not match_over:
        # spawn protection ends on leaving the spawn strip
        for p in players:
            if p.alive and p.is_invincible():
                var bounds: AABB = map_info["hut_bounds"][p.team]
                if not bounds.has_point(p.global_position):
                    p.invincible_until = 0.0
    if Net.is_online and not Net.is_host and local_player \
            and local_player.weapon_id != _local_weapon_sent:
        _local_weapon_sent = local_player.weapon_id
        rpc_id(1, "net_weapon_request", _local_weapon_sent)
    # reload before aim: a reload-end + buffered-ADS pair leaving in
    # the same frame must reach the host in that order, or the ADS
    # request hits a still-reloading puppet and is rejected
    _sync_reload()
    _sync_stance()
    _sync_aim()
    _team_list_t -= delta
    if _team_list_t <= 0.0 and hud:
        _team_list_t = 0.5
        if Net.is_online and Net.is_host:
            for p in players:
                rpc("net_player_state", p.name, p.health, p.alive, p.global_position)
                if String(_net_weapon_sent.get(p.name, "")) != p.weapon_id:
                    _net_weapon_sent[p.name] = p.weapon_id
                    rpc("net_player_weapon", p.name, p.weapon_id)
        # Child AS: yahan team-list string banti thi jo hud
        # set_team_list istemal hi nahi karta (players se khud
        # refresh karta hai, apne 0.25 s timer par bhi). String
        # banana + dohra refresh dono hataye; LAN host sync upar
        # waisa hi hai.

func _spawn_tracer(from: Vector3, to: Vector3, team: int,
        weapon_id := "") -> void:
    FxEffects.tracer(self, from, to, team, weapon_id)

func _spawn_muzzle(shooter: Player, dir: Vector3, weapon_id := "",
        suppressed := false) -> void:
    # flash at the real muzzle node (v4.0; was body-approximated),
    # per-gun size/tint/shell inside FxEffects.weapon_fx.
    FxEffects.muzzle_flash(self, shooter.muzzle_global(), dir, 1.0,
        weapon_id, suppressed)

# HUD callbacks
func on_hud_health() -> void:
    if local_player:
        hud.set_health(maxf(0.0, local_player.health))

func on_hud_weapon() -> void:
    if hud:
        hud.set_weapon()

# ---------------- LAN identity / profile / meds (v0.9.0) ----------------
## Hashed device+profile token: stable across reconnects on the same
## phone, reveals nothing usable to the host. Keys med counts and the
## departed-stats restore.
func _local_token() -> String:
    var raw := "tdm|" + OS.get_unique_id() + "|" \
        + String(GS.profile.get("id", "")) + "|" \
        + String(GS.profile.get("name", ""))
    return raw.sha256_text().substr(0, 24)

static func sanitize_attachments(attach: Dictionary) -> Dictionary:
    var out := {}
    for wid in attach:
        # Child BG: galat-type wid/slot value par String(Variant)
        # abort karta tha (guest payload); sirf String guzarta hai.
        if not (wid is String) or not Weapons.DATA.has(wid):
            continue
        var raw_sel: Dictionary = attach[wid] \
            if attach[wid] is Dictionary else {}
        var sel_in := {}
        for slot in raw_sel:
            if slot is String and raw_sel[slot] is String:
                sel_in[slot] = raw_sel[slot]
        # child AR: kind rules (Weapons.sanitize_selection) --
        # purana ATTACH_OPTIONS subset legal thumb/brake/choke/
        # cheek/loops/scope6 gira deta tha, aur crossbow par
        # compensator/laser guzar jata tha
        var sel := Weapons.sanitize_selection(wid, sel_in)
        if not sel.is_empty():
            out[wid] = sel
    return out

## What this device sends the host after joining: display name, look
## items, per-gun attachment selections, reconnect token.
func local_profile_payload() -> Dictionary:
    var attach := {}
    if local_player:
        for wid in Weapons.DATA:
            attach[wid] = local_player.attach_selection(wid)
    var lo: Dictionary = GS.loadout_data()
    return {"name": String(GS.profile.get("name", "Player")),
        "token": _local_token(),
        "look": CharacterLook.equipped_items(), "attach": attach,
        "loadout": {"primaries": (lo["primaries"] as Array).duplicate(),
            "pistol": String(lo["pistol"]),
            "melee": String(lo["melee"])}}

## Roster/spawn profile for an existing player (host human + remotes
## carry their synced choices; bots send empty = deterministic look).
func _profile_of(p: Player) -> Dictionary:
    if p == local_player and p.mode == "human":
        var payload := local_profile_payload()
        return {"look": payload["look"], "attach": payload["attach"]}
    return {"look": p.net_look_items, "attach": p.net_attach}

func _med_key(p: Player) -> String:
    # v1.9: bots all carry peer_id 1 and no token — without this every
    # bot (and the host human) shared one "peer_1" med pool.
    if p.mode == "bot":
        return "bot_" + p.name
    return p.net_token if p.net_token != "" else "peer_" + str(p.peer_id)

## Bot med use (v1.9): same stock/rules as humans -- since v3.2 that
## stock is 0/0 (researched TDM: regen/boost only), so this returns
## false and bots heal by breaking contact, like PUBG TDM. Kept so a
## granted stock (LAN restore) still works host-validated.
func bot_request_heal(p: Player) -> bool:
    if p.health < 30.0 and _apply_heal(p, true):
        return true
    return _apply_heal(p, false)

func _med_counts(key: String) -> Dictionary:
    if not _med_state.has(key):
        _med_state[key] = {"bandages": MED_START_BANDAGES,
            "medkits": MED_START_MEDKITS, "last_heal": -99.0}
    return _med_state[key]

## HUD med button entry point. Offline/host: validated + applied here.
## LAN guest: request goes to the host (optimistic count in HUD,
## refunded on reject) — health itself is only ever host-written, so
## the host health sync can no longer overwrite a guest heal.
func request_heal(full: bool) -> bool:
    if local_player == null or not local_player.alive or match_over \
            or countdown_active or local_player.health >= 100.0:
        return false
    if is_authority():
        return _apply_heal(local_player, full)
    if Net.is_online:
        rpc_id(1, "net_heal_request", full)
        return true
    return false

## Authority heal validation: alive, hurt, med in stock (host-tracked
## count), 0.9 s between heals. Bandage = classic +10, cap 75 (not
## usable at/above cap, nothing consumed); medkit = to 100.
## Returns false = nothing consumed.
func _apply_heal(p: Player, full: bool) -> bool:
    if not is_authority() or match_over or countdown_active \
            or not p.alive or p.health >= 100.0:
        return false
    var meds := _med_counts(_med_key(p))
    var now := Time.get_ticks_msec() / 1000.0
    if now - float(meds["last_heal"]) < HEAL_COOLDOWN:
        return false
    if full and int(meds["medkits"]) <= 0:
        return false
    if not full and (int(meds["bandages"]) <= 0
            or p.health >= MED_BANDAGE_CAP):
        return false
    if full:
        meds["medkits"] = int(meds["medkits"]) - 1
        p.health = 100.0
    else:
        meds["bandages"] = int(meds["bandages"]) - 1
        p.health = minf(MED_BANDAGE_CAP, p.health + MED_BANDAGE_HEAL)
    meds["last_heal"] = now
    if p.mode == "bot":
        bot_stats["heals"] += 1
    print("[MATCH] heal ", p.pname, " ", "medkit" if full else "bandage",
        " hp=", int(p.health), " left b=", meds["bandages"],
        " m=", meds["medkits"])
    Sfx.play("heal", -8.0) if p == local_player else \
        Sfx.play_at("heal", p.global_position, -6.0)
    if p == local_player:
        hud.set_health(p.health)
        feedback.set_health_frac(p.health / 100.0)
    if Net.is_online and Net.is_host:
        rpc("net_player_state", p.name, p.health, p.alive,
            p.global_position)
    return true

@rpc("any_peer", "call_remote", "reliable")
func net_heal_request(full: bool) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    for p in players:
        if p.peer_id == sender and p.mode == "remote":
            # Child BC: _apply_heal ka cooldown sirf kamyabi par lagta
            # tha; full-HP/no-med spam par har RPC reply + print deta
            # tha. 250 ms hadd (heal cooldown 0.9 s hai); hadd par bhi
            # maujooda halat reply hoti hai taake guest ka optimistic
            # med count refund ho jaye, sirf apply/print rukta hai.
            var ok := false
            if _net_rate_ok("heal", sender, 250):
                ok = _apply_heal(p, full)
            var meds := _med_counts(_med_key(p))
            rpc_id(sender, "net_heal_result", full, ok, p.health,
                int(meds["bandages"]), int(meds["medkits"]))
            if ok:
                print("[NETTEST] HEAL_REQ peer=", sender, " full=", full,
                    " ok=", ok, " hp=", int(p.health))
            return

@rpc("authority", "call_remote", "reliable")
func net_heal_result(full: bool, ok: bool, hp: float,
        bandages: int, medkits: int) -> void:
    if local_player:
        local_player.health = hp
        hud.set_health(maxf(0.0, hp))
        feedback.set_health_frac(maxf(0.0, hp) / 100.0)
    if hud.has_method("set_meds"):
        hud.set_meds(bandages, medkits)  # host count wins (also refund)
    print("[NETTEST] HEAL_RESULT full=", full, " ok=", ok, " hp=", int(hp),
        " meds=", bandages, "/", medkits)

## v2.0 results REMATCH (bots): back through the lobby's loading
## screen so the map rebuild is chunked, not a sync freeze.
## v2.1 LAN rematch (host-triggered): in-place reset + roster re-sync
## through the same net_roster path as a (re)join, syncs gated until
## each guest acks its rebuilt roster. Guests cannot trigger it.
func can_rematch() -> bool:
    return mode == "bots" or mode == "lan_host"

func rematch() -> void:
    if _exiting or not can_rematch():
        return
    if mode == "lan_host":
        _lan_rematch()
        return
    _exiting = true
    Sfx.stop_ambient()
    var target := target_score
    var parent := get_parent()
    parent.show_lobby()  # queue_frees this match
    var lob = parent.get("_lobby")
    if lob and lob.has_method("begin_rematch"):
        lob.begin_rematch(target)
    print("[MATCH] rematch target=", target)

## Roster snapshot for net_roster (join + LAN rematch share the shape).
func _roster_array() -> Array:
    var roster: Array = []
    for p in players:
        var prof := _profile_of(p)
        roster.append({"node": p.name, "pname": p.pname, "team": p.team,
            "peer": p.peer_id, "pos": p.global_position, "yaw": p.yaw,
            "weapon": p.weapon_id, "look": prof["look"],
            "attach": prof["attach"], "kills": p.kills,
            "deaths": p.deaths, "assists": p.assists,
            "health": p.health, "alive": p.alive})
    return roster

## v2.1 host-triggered LAN rematch: reset score/stats/players/pickups
## in place (map + nodes keep their names, so synchronizer paths stay
## valid), then re-sync every guest through net_roster with syncs
## hidden until each guest acks (net_roster_ready).
func _lan_rematch() -> void:
    score = [0, 0]
    match_over = false
    _profile_recorded = false
    _streak_count = 0
    _first_blood_done = false
    _departed.clear()
    _med_state.clear()
    _net_weapon_sent.clear()
    _net_stance_sent.clear()
    _net_slide_since.clear()
    _net_slide_max_speed.clear()
    _net_slide_cd_until.clear()
    _net_stance_seq.clear()
    _net_aim_sent.clear()
    _net_aim_sent_at.clear()
    _net_aim_seq.clear()
    _net_aim_req_at.clear()
    _net_aim_corr_at.clear()
    _net_ads_fast_accum.clear()
    _net_ads_cd_until.clear()
    _net_reload_sent.clear()
    _net_reload_weapon.clear()
    _net_reload_seq.clear()
    _net_reload_req_at.clear()
    _net_reload_corr_at.clear()
    _net_ammo_corr_at.clear()
    _net_shot_reject_at.clear()
    _net_buzz_held.clear()
    for g in _grenades:
        if is_instance_valid(g["node"]):
            (g["node"] as Node).queue_free()
    _grenades.clear()
    for pk in _pickups.duplicate():
        if String(pk["kind"]) == "enemy_weapon":
            rpc("net_weapon_drop_taken", int(pk["drop_id"]), "")
            (pk["node"] as Node3D).queue_free()
            _pickups.erase(pk)
        else:
            _set_pickup_available(pk, true)
    var spawns_used := {0: 0, 1: 0}
    for p in players:
        p.kills = 0
        p.deaths = 0
        p.assists = 0
        p.headshots = 0
        p.damage_dealt = 0.0
        p.shots_fired = 0
        p.shots_hit = 0
        p.health = 100.0
        p.alive = true
        p.visible = true
        p.collision_layer = 2
        p.grenades = 2
        for wid in p.ammo:
            p.ammo[wid] = p.mag_size(wid)
        p.switch_weapon("viper")
        if p.ammo.has("buzzsaw"):
            p.ammo["buzzsaw"] = 0  # centre LMG is a pickup again
        p.on_respawn()
        var team_spawns: Array = map_info["spawns"][p.team]
        p.global_position = team_spawns[spawns_used[p.team] % team_spawns.size()]
        spawns_used[p.team] += 1
        p.yaw = -PI / 2.0 if p.team == 0 else PI / 2.0
        p.rotation.y = p.yaw
        p.velocity = Vector3.ZERO
        p.invincible_until = Time.get_ticks_msec() / 1000.0 + 8.0
        if p.mode == "bot":
            bot_new_route(p)
    _end_killcam()
    if hud.has_method("reset_for_rematch"):
        hud.reset_for_rematch()
    hud.set_score(0, 0)
    hud.set_health(100.0)
    hud.set_weapon()
    if hud.has_method("set_meds"):
        hud.set_meds(MED_START_BANDAGES, MED_START_MEDKITS)
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    Sfx.start_ambient()
    _begin_countdown(3.0)
    var roster := _roster_array()
    for peer_id in multiplayer.get_peers():
        _hide_all_syncs_from(peer_id)
        rpc_id(peer_id, "net_roster", roster, 0, 0, target_score, 3.0,
            MED_START_BANDAGES, MED_START_MEDKITS)
    print("[NETTEST] LAN_REMATCH peers=", multiplayer.get_peers().size())

func exit_to_lobby() -> void:
    if _exiting:
        return
    _exiting = true
    Sfx.stop_ambient()
    if Net.is_online and Net.is_host:
        # graceful goodbye so clients show a message + return to lobby
        # instead of auto-reconnecting to a room that is gone (v0.9.0)
        rpc("net_host_leaving")
        print("[NETTEST] HOST_LEAVING announced")
        await get_tree().create_timer(0.35).timeout
    Net.leave()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    get_parent().show_lobby()
    queue_free()

## Centre-screen net status (host left / reconnecting); independent of
## the HUD, which may not be built yet when the host drops.
func _show_net_message(text: String) -> void:
    if _net_msg == null:
        _net_msg = CanvasLayer.new()
        _net_msg.layer = 90
        var label := Label.new()
        label.name = "NetMsgLabel"
        label.set_anchors_preset(Control.PRESET_CENTER)
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        label.add_theme_font_size_override("font_size", 30)
        label.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
        label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
        label.add_theme_constant_override("shadow_offset_x", 2)
        label.add_theme_constant_override("shadow_offset_y", 2)
        _net_msg.add_child(label)
        add_child(_net_msg)
    var lbl := _net_msg.get_node("NetMsgLabel") as Label
    lbl.text = text
    lbl.reset_size()
    lbl.position = (get_viewport().get_visible_rect().size - lbl.size) / 2.0
    if hud and hud.get("_built") == true:
        hud.add_killfeed(text, Color(1, 0.9, 0.5))
    print("[NETTEST] NET_MSG ", text)

@rpc("authority", "call_remote", "reliable")
func net_host_leaving() -> void:
    _on_host_gone(true)

func _on_host_lost() -> void:
    if _host_left or _exiting:
        return
    _show_net_message("Host se connection toot gaya — dobara connect try kar rahe hain…")

func _on_reconnecting(attempt: int) -> void:
    if _host_left or _exiting:
        return
    _show_net_message("Dobara connect ho raha hai… (" + str(attempt) + "/3)")

func _on_reconnected() -> void:
    _show_net_message("Dobara connect ho gaya — match wapas sync ho raha hai…")

func _on_reconnect_failed() -> void:
    _on_host_gone(false)

## Host gone for good (graceful goodbye or reconnect exhausted):
## message, brief pause, back to lobby. No profile record — the match
## never finished, so nothing is counted.
func _on_host_gone(graceful: bool) -> void:
    if _host_left or _exiting:
        return
    _host_left = true
    Net.expect_host_leave()
    _show_net_message("Host ne room chhor diya — lobby wapas ja rahe hain…" \
        if graceful else
        "Host wapas nahi aaya — lobby wapas ja rahe hain…")
    print("[NETTEST] HOST_LEFT graceful=", graceful)
    await get_tree().create_timer(2.5).timeout
    if is_inside_tree() and not _exiting:
        exit_to_lobby()

# ---------------- input: look ----------------
func _look_sensitivity() -> float:
    # ADS sensitivity comes from the equipped weapon's scope bucket, exactly
    # as set in Settings (sens_reddot / sens_2x / sens_4x / sens_8x).
    if local_player.ads:
        return float(GS.settings.get("sens_" + Weapons.scope_bucket(local_player.weapon_id, local_player.attach_selection(local_player.weapon_id)), 0.55))
    return float(GS.settings.get("sens_tpp", 1.25))

## Aim acceleration curve (v2.8.0, PUBG-like): fine aim slow, flick
## fast. Multiplier on the slider sensitivity by per-event drag
## magnitude (px). Normalised to 1.0 at a normal 15px touch drag, so
## existing slider values keep their meaning: touch (knee 25) gives
## 0.64x at 2px, 0.88x at 10px, 1.0x at 15px, 1.48x at 80px flick
## table; mouse events are smaller, knee 12. Direction preserved
## (both axes scaled by the same factor).
static func aim_curve_mult(mag_px: float, knee_px: float) -> float:
    var raw := 0.45 + 0.75 * (1.0 - exp(-maxf(mag_px, 0.0) / knee_px))
    var norm := 0.45 + 0.75 * (1.0 - exp(-15.0 / 25.0))  # 1.0 @ 15px touch
    return raw / norm

var _aim_cache_frame := -1
var _aim_cache_target: Player = null

func _aim_assist_target() -> Player:
    # Nearest visible enemy inside a soft cone around the crosshair.
    # Child BC perf: ye har frame ADS par + har look input event par
    # chalta tha, har dafa cone walay dushmanon par LOS raycast.
    # Aik physics frame mein jawab wohi hai; cache kar lo (input
    # slowdown + magnetism dono isi frame ka target lete hain).
    var frame := Engine.get_physics_frames()
    if frame == _aim_cache_frame:
        return _aim_cache_target if is_instance_valid(_aim_cache_target) else null
    _aim_cache_frame = frame
    _aim_cache_target = _aim_assist_scan()
    return _aim_cache_target

func _aim_assist_scan() -> Player:
    if local_player == null or local_player.mode != "human" or not local_player.alive:
        return null
    if not bool(GS.settings.get("aim_assist", true)):
        return null
    var cam := local_player.get_camera()
    if cam == null:
        return null
    var origin := cam.global_position
    var dir := -cam.global_transform.basis.z
    var best: Player = null
    var best_angle := 0.11 if local_player.ads else 0.085  # ~6.3 / 4.9 degrees
    for p in players:
        if p.team == local_player.team or not p.alive:
            continue
        var to_p: Vector3 = (p.global_position + Vector3(0, 1.25, 0)) - origin
        if to_p.length() > 60.0:
            continue
        var ang := dir.angle_to(to_p.normalized())
        if ang < best_angle and has_los(origin, p.global_position + Vector3(0, 1.25, 0), local_player):
            best_angle = ang
            best = p
    return best

func _apply_aim_assist(delta: float) -> void:
    # Soft magnetism: while ADS, gently pull the crosshair toward a target
    # already near it. Never snaps; player input always wins.
    if match_over or local_player == null or not local_player.ads:
        return
    var target := _aim_assist_target()
    if target == null:
        return
    var cam := local_player.get_camera()
    var to_p: Vector3 = (target.global_position + Vector3(0, 1.25, 0)) - cam.global_position
    var desired_yaw := atan2(-to_p.x, -to_p.z)
    var desired_pitch := asin(clampf(to_p.normalized().y, -1.0, 1.0))
    var pull := delta * 2.4
    local_player.yaw += wrapf(desired_yaw - local_player.yaw, -PI, PI) * pull
    local_player.pitch = clampf(local_player.pitch +
        (desired_pitch - local_player.pitch) * pull, -1.25, 1.25)

func _look_mode() -> String:
    return String(GS.settings.get("look_mode", "pubg_halves"))

func _sync_look_circles() -> void:
    if hud and hud.has_method("set_look_circles"):
        hud.set_look_circles(
            _cam_origin if _cam_touch_id != -1 else Vector2.INF, _cam_pos,
            _aim_origin if _look_touch_id != -1 else Vector2.INF, _aim_pos)

func _release_look_finger(index: int) -> void:
    if index == _look_touch_id:
        _look_touch_id = -1
    if index == _cam_touch_id:
        _cam_touch_id = -1
        if local_player:
            local_player.cam_orbit_held = false
    _sync_look_circles()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch and not event.pressed:
        _release_look_finger(event.index)  # release always clears
    if local_player == null or local_player.mode != "human" or match_over:
        return
    if event.is_action_pressed("interact"):
        try_manual_pickup()
        return
    var sens := _look_sensitivity()
    # Aim-assist slowdown: look speed eases off while the crosshair is on/near
    # a visible enemy, so tracking does not overshoot.
    if _aim_assist_target() != null:
        sens *= 0.52 if local_player.ads else 0.68
    # v2.3 phone-test fix: emulated mouse twins (negative device id) of real
    # touches must never drive the desktop paths -- a tap used to
    # capture the mouse, and its emulated motion then rotated the
    # camera a second time on top of the ScreenDrag below.
    if event is InputEventMouseMotion and event.device >= 0 \
            and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        var mm := event as InputEventMouseMotion
        var mcurve := aim_curve_mult(mm.relative.length(), 12.0)
        local_player.yaw -= mm.relative.x * 0.0035 * sens * mcurve
        local_player.pitch = clampf(local_player.pitch - mm.relative.y * 0.0035 * sens * mcurve, -1.25, 1.25)
    elif event is InputEventScreenTouch:
        # Claim look fingers only when the touch STARTS on empty
        # screen: touches starting on a HUD button are consumed by
        # that button and never reach _unhandled_input, so button
        # fingers (fire/ADS/jump) can never rotate aim/camera when
        # they slide. The joystick does not consume, so its grab
        # disc is excluded explicitly via hud.look_touch_blocked().
        var t := event as InputEventScreenTouch
        if t.pressed:
            var vp_w := get_viewport().get_visible_rect().size.x
            var blocked: bool = hud != null and hud.has_method("look_touch_blocked") \
                and hud.look_touch_blocked(t.position)
            if not blocked:
                if _look_mode() == "classic":
                    if _look_touch_id == -1 and t.position.x > vp_w * 0.32:
                        _look_touch_id = t.index
                        _aim_origin = t.position
                        _aim_pos = t.position
                elif t.position.x >= vp_w * 0.5:
                    # RIGHT half: aim circle
                    if _look_touch_id == -1:
                        _look_touch_id = t.index
                        _aim_origin = t.position
                        _aim_pos = t.position
                else:
                    # LEFT half: camera free-look circle
                    if _cam_touch_id == -1:
                        _cam_touch_id = t.index
                        _cam_origin = t.position
                        _cam_pos = t.position
                        local_player.cam_orbit_held = true
            _sync_look_circles()
        else:
            _release_look_finger(t.index)
    elif event is InputEventScreenDrag:
        var d := event as InputEventScreenDrag
        if d.index == _look_touch_id:
            _aim_pos = d.position
            var tcurve := aim_curve_mult(d.relative.length(), 25.0)
            local_player.yaw -= d.relative.x * 0.0070 * sens * tcurve
            local_player.pitch = clampf(local_player.pitch - d.relative.y * 0.0070 * sens * tcurve, -1.25, 1.25)
            _sync_look_circles()
        elif d.index == _cam_touch_id:
            # camera only: orbit the lens, body/aim do not turn.
            # Clamped like PUBG free-look (not a full spin), and the
            # orbit springs back when the finger lifts.
            _cam_pos = d.position
            var ccurve := aim_curve_mult(d.relative.length(), 25.0)
            local_player.cam_orbit.x = clampf(local_player.cam_orbit.x
                - d.relative.x * 0.0046 * sens * ccurve, -1.25, 1.25)
            local_player.cam_orbit.y = clampf(local_player.cam_orbit.y
                - d.relative.y * 0.0046 * sens * ccurve, -0.62, 0.62)
            _sync_look_circles()
    elif event is InputEventMouseButton and event.device >= 0 \
            and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _apply_gyro(delta: float) -> void:
    if local_player == null or local_player.mode != "human" or match_over:
        return
    var gyro_mode := String(GS.settings.get("gyro_mode", "off"))
    if gyro_mode == "off" or (gyro_mode == "scope" and not local_player.ads):
        _gyro_smooth = Vector3.ZERO
        return
    # Deadzone + smoothing so hand tremor does not jitter the crosshair;
    # sensitivity setting scaled down while scoped (finer control at 4x/8x).
    var raw := Input.get_gyroscope()
    if raw.length() < 0.035:
        raw = Vector3.ZERO
    _gyro_smooth = _gyro_smooth.lerp(raw, clampf(delta * 14.0, 0.0, 1.0))
    var rates := _gyro_rates(_gyro_smooth)
    local_player.yaw += rates.x * delta
    local_player.pitch = clampf(local_player.pitch + rates.y * delta, -1.25, 1.25)

## Gyro yaw/pitch rates (rad/s) for a smoothed gyro vector. Split out
## so the invert settings are testable without a real sensor.
func _gyro_rates(smoothed: Vector3) -> Vector2:
    var gs := float(GS.settings.get("gyro_sens", 3.0)) * 0.14
    if local_player and local_player.ads:
        var scope := Weapons.scope_bucket(local_player.weapon_id, local_player.attach_selection(local_player.weapon_id))
        gs *= {"reddot": 0.75, "2x": 0.6, "4x": 0.42, "8x": 0.3}.get(scope, 0.7)
    var yaw_rate := -smoothed.y * gs
    var pitch_rate := -smoothed.x * gs
    if bool(GS.settings.get("gyro_invert_x", false)):
        yaw_rate = -yaw_rate
    if bool(GS.settings.get("gyro_invert_y", false)):
        pitch_rate = -pitch_rate
    return Vector2(yaw_rate, pitch_rate)

# ---------------- LAN ----------------
# Host migration note: ENet host-authoritative — if the host phone dies,
# the match cannot migrate (state lives on the host). Clients auto-
# reconnect (net.gd) if the host comes back on the same IP; true host
# migration arrives with the GD-Sync online relay (ONLINE-PLAN.md).
func _update_lan_ping(delta: float) -> void:
    if not Net.is_online or Net.is_host:
        return
    if not Net.use_ws:
        Net.ping_ms = Net.enet_ping_ms()  # ENet tracks RTT itself
        return
    _ping_t -= delta
    if _ping_t <= 0.0:
        _ping_t = 2.0
        rpc_id(1, "net_ping", Time.get_ticks_msec())

@rpc("any_peer", "call_remote", "unreliable")
func net_ping(sent_msec: int) -> void:
    # Child BC: bina hadd pong amplification tha (legit 2 s par hai).
    # Child BG: host check bhi -- guest doosre guest ko ping karke
    # pong RPC trigger nahi kar sakta (authority pong waisay bhi
    # guest se qabool nahi hota, lekin kaam hi na ho).
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _net_rate_ok("ping", sender, 500):
        return
    rpc_id(sender, "net_pong", sent_msec)

@rpc("authority", "call_remote", "unreliable")
func net_pong(sent_msec: int) -> void:
    Net.ping_ms = clampi(Time.get_ticks_msec() - sent_msec, 0, 9999)
func _on_peer_joined(peer_id: int) -> void:
    for p0 in players:
        if p0.peer_id == peer_id and p0.mode == "remote":
            return  # ready signal dobara (reconnect race)
    print("[NETTEST] PEER_JOINED id=", peer_id)
    # no sync packets to the new peer until its roster is built + acked
    _hide_all_syncs_from(peer_id)
    # replace one enemy bot with the joining human
    var replaced: Player = null
    for p in players:
        if p.team == 1 and p.mode == "bot":
            replaced = p
            break
    var roster: Array = []
    for p in players:
        if p == replaced:
            continue
        var prof := _profile_of(p)
        roster.append({"node": p.name, "pname": p.pname, "team": p.team,
            "peer": p.peer_id, "pos": p.global_position, "yaw": p.yaw,
            "weapon": p.weapon_id, "look": prof["look"],
            "attach": prof["attach"], "kills": p.kills,
            "deaths": p.deaths, "assists": p.assists,
            "health": p.health, "alive": p.alive})
    roster.append({"node": "P_" + str(peer_id),
        "pname": "Guest-" + str(peer_id % 1000), "team": 1,
        "peer": peer_id, "pos": map_info["spawns"][1][0],
        "yaw": PI / 2.0,
        "weapon": String(Net.lobby_roster.get(str(peer_id), {}).get(
            "weapon", "viper")),
        "look": Net.lobby_roster.get(str(peer_id), {}).get("look", {}),
        "attach": {},
        "kills": 0, "deaths": 0, "assists": 0, "health": 100.0,
        "alive": true})
    if replaced:
        players.erase(replaced)
        rpc("net_remove_player", replaced.name)
        _free_player_now(replaced)
    var guest := _spawn_player(1, "Guest-" + str(peer_id % 1000),
        "remote", peer_id, "P_" + str(peer_id))
    # v4.2 lobby roster se exact look/loadout pehle hi seed (profile RPC
    # baad mein confirm karega) — pehle frame se sahi kapray/weapon
    var lobby_entry: Dictionary = Net.lobby_roster.get(str(peer_id), {})
    if not lobby_entry.is_empty():
        guest.set_pname(String(lobby_entry.get("name", guest.pname)))
        guest.set_net_look(lobby_entry.get("look", {}))
        guest.net_loadout = Net.sanitize_loadout(
            lobby_entry.get("loadout", {}))
        guest.carried = [String(guest.net_loadout["primaries"][0]),
            String(guest.net_loadout["pistol"])]
        guest.melee_id = String(guest.net_loadout["melee"])
        guest.switch_weapon(String(lobby_entry.get(
            "weapon", guest.carried[0])))
    guest.global_position = map_info["spawns"][1][0]
    guest.frozen = countdown_active
    # guest SyncHealth (host-owned) must not race net_spawn_player to
    # the other clients, nor the roster to the guest itself
    for peer_id2 in multiplayer.get_peers():
        _set_sync_visibility(guest, peer_id2, false)
    # med counts: fresh guest starts full; a reconnecting guest's real
    # counts arrive with its profile token (net_meds_sync corrects)
    rpc_id(peer_id, "net_roster", roster, score[0], score[1], target_score,
        _countdown_left if countdown_active else 0.0,
        MED_START_BANDAGES, MED_START_MEDKITS)
    for other in multiplayer.get_peers():
        if other != peer_id:
            rpc_id(other, "net_spawn_player", "P_" + str(peer_id),
                guest.pname, 1, peer_id, guest.global_position, {}, {})
    _announce(guest.pname + " joined the room")
    # zameen par pare enemy-weapon drops naye dost ko bhi dikhen
    for pk in _pickups:
        if String(pk["kind"]) == "enemy_weapon" and pk["available"]:
            rpc_id(peer_id, "net_weapon_drop", int(pk["drop_id"]),
                String(pk["weapon"]), pk["pos"])

func _on_peer_left(peer_id: int) -> void:
    print("[NETTEST] PEER_LEFT id=", peer_id)
    for p in players.duplicate():
        if p.peer_id == peer_id and p.mode == "remote":
            # remember stats + meds by token so a reconnect within
            # DEPARTED_TTL restores K/D instead of starting at zero
            if p.net_token != "":
                _departed[p.net_token] = {"kills": p.kills,
                    "deaths": p.deaths, "assists": p.assists,
                    "headshots": p.headshots,
                    "damage_dealt": p.damage_dealt,
                    "shots_fired": p.shots_fired, "shots_hit": p.shots_hit,
                    "meds": _med_counts(_med_key(p)).duplicate(),
                    "at": Time.get_ticks_msec() / 1000.0}
                print("[NETTEST] DEPARTED_SAVED ", p.pname, " K", p.kills,
                    " D", p.deaths)
            players.erase(p)
            rpc("net_remove_player", p.name)
            _free_player_now(p)
            var bot_name := "B_1_" + str(randi() % 10000)
            var name_tries := 0  # v4.5 hang audit: bounded retry
            while _players_node.has_node(bot_name) and name_tries < 64:
                bot_name = "B_1_" + str(randi() % 10000)
                name_tries += 1
            if _players_node.has_node(bot_name):
                bot_name = "B_1_x" + str(Time.get_ticks_msec())
            var bot := _spawn_player(1, BOT_NAMES[1][randi() % 4], "bot", 1, bot_name)
            bot.bot_difficulty = bot_difficulty
            bot_new_route(bot)
            for peer_id2 in multiplayer.get_peers():
                _set_sync_visibility(bot, peer_id2, false)
            rpc("net_spawn_player", bot.name, bot.pname, 1, 1,
                bot.global_position, {}, {})

@rpc("authority", "call_remote", "reliable")
func net_roster(roster: Array, s0: int, s1: int, target: int,
        countdown_left := 0.0, bandages := MED_START_BANDAGES,
        medkits := MED_START_MEDKITS) -> void:
    score = [s0, s1]
    target_score = target
    match_over = false
    _profile_recorded = false
    _streak_count = 0
    _first_blood_done = score[0] + score[1] > 0
    for g in _grenades:
        if is_instance_valid(g["node"]):
            (g["node"] as Node).queue_free()
    _grenades.clear()
    for pk in _pickups.duplicate():
        if String(pk["kind"]) == "enemy_weapon":
            (pk["node"] as Node3D).queue_free()
            _pickups.erase(pk)
    # reconnect/rematch: drop the stale roster before rebuilding it.
    # Immediate free (v2.1): queue_free left same-name stale nodes in
    # the tree, the respawns were auto-renamed and synchronizer
    # packets missed them (error spam + frozen bots).
    for p in players.duplicate():
        players.erase(p)
        _free_player_now(p)
    local_player = null
    _local_stance_sent = ""
    _local_stance_acked_seq = _local_stance_seq  # BS: purana retry band
    _local_stance_retries = 0
    _local_aim_sent = ""
    for entry in roster:
        var is_me: bool = int(entry["peer"]) == multiplayer.get_unique_id()
        var p := _spawn_player(int(entry["team"]), String(entry["pname"]),
            "human" if is_me else "remote", int(entry["peer"]),
            String(entry["node"]), entry.get("look", {}),
            entry.get("attach", {}))
        p.global_position = entry["pos"]
        p.yaw = float(entry["yaw"])
        p.rotation.y = p.yaw
        p.switch_weapon(String(entry["weapon"]))
        p.kills = int(entry.get("kills", 0))
        p.deaths = int(entry.get("deaths", 0))
        p.assists = int(entry.get("assists", 0))
        p.health = float(entry.get("health", 100.0))
        p.alive = bool(entry.get("alive", true))
        if not p.alive:
            p.visible = false
            p.set_deferred("collision_layer", 0)
        if is_me:
            local_player = p
            local_team = p.team
    if hud.get("_built") == true:
        # reconnect: HUD closures captured the old local player; rebuild
        # it (immediate free: same-name CanvasLayer collision otherwise)
        remove_child(hud)
        hud.free()
        hud = CanvasLayer.new()
        hud.set_script(HudScript)
        add_child(hud)
    hud.build(self)
    hud.set_score(score[0], score[1])
    if hud.has_method("set_meds"):
        hud.set_meds(bandages, medkits)
    if local_player:
        hud.set_health(maxf(0.0, local_player.health))
    if countdown_left > 0.05:
        _begin_countdown(countdown_left)
    _announce("Connected — match in progress")
    print("[NETTEST] CLIENT_ROSTER players=", players.size(), " me=", local_player.pname if local_player else "none")
    # send our identity: name + look + attachments + reconnect token.
    # The host validates, applies, broadcasts to other clients, and
    # restores K/D + meds if this token departed earlier (v0.9.0).
    if Net.is_online and not Net.is_host:
        # nodes exist with host-matching names now: host may start
        # sending synchronizer packets to us (v2.1 gating)
        rpc_id(1, "net_roster_ready")
        rpc_id(1, "net_profile", local_profile_payload())

## Guest identity sync (host-validated): name/look/attachments/token.
@rpc("any_peer", "call_remote", "reliable")
func net_profile(payload: Dictionary) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    # Child AW: profile rebuilds look + broadcasts stats; legit send
    # is once per roster build. 1 s/peer stops RPC spam amplification
    # (reconnect = new peer id, rematch roster is minutes apart).
    var now_ms := Time.get_ticks_msec()
    if now_ms - int(_profile_req_at.get(sender, -10000)) < 1000:
        return
    _profile_req_at[sender] = now_ms
    for p in players:
        if p.peer_id != sender or p.mode != "remote":
            continue
        # Child BG: galat-type name/token par String(Variant) abort
        # karta tha; type-check pehle (Net._s wala usool).
        var raw_name: Variant = payload.get("name", "")
        var clean_name := (raw_name as String).strip_edges() \
            .substr(0, 16) if raw_name is String else ""
        if clean_name != "":
            p.set_pname(clean_name)
        # Child BK LAN audit: profile sirf roster build par aata hai
        # (join/rematch/late-join -- countdown ya spawn-invincible
        # window), lekin host har 1 s par dobara qabool kar leta tha.
        # Match ke beech resend se guest melee foran badal sakta tha
        # (_host_can_switch melee_id maanta hai), attachments badal
        # kar mag_size/damage fx le sakta tha (set_net_attachments ->
        # refresh_attachments), aur token badal kar fresh med pool /
        # departed K/D restore le sakta tha. Gear/token sirf gear
        # window mein: pehla profile (token abhi khali), countdown,
        # dead, ya spawn-invincible. Naam/look cosmetic hain, woh
        # har dafa -- lekin identical look/attach par rebuild skip
        # (CharacterLook.apply + gun equip mehenga hai, 1 s spam).
        var gear_window: bool = p.net_token == "" or countdown_active \
            or not p.alive or p.is_invincible()
        var raw_token: Variant = payload.get("token", "")
        var token := (raw_token as String).substr(0, 64) \
            if raw_token is String else ""
        if gear_window:
            p.net_token = token
        else:
            token = p.net_token  # restore/med key purana hi rahe
        var clean_look: Dictionary = Net.clean_look(payload.get("look", {}))
        if CharacterLook.sanitize_look_items(clean_look) \
                != p.net_look_items:
            p.set_net_look(clean_look)
        if gear_window:
            var clean_attach: Dictionary = sanitize_attachments(
                payload.get("attach", {})
                if payload.get("attach", {}) is Dictionary else {})
            if clean_attach != p.net_attach:
                p.set_net_attachments(clean_attach)
            # v4.2 loadout host-validate: carry host copy isi se banti hai
            p.net_loadout = Net.sanitize_loadout(
                payload.get("loadout", {})
                if payload.get("loadout") is Dictionary else {})
            if String(p.carried[1]) not in Weapons.PRIMARY_IDS:
                p.carried = [String(p.net_loadout["primaries"][0]),
                    String(p.net_loadout["pistol"])]
            p.melee_id = String(p.net_loadout["melee"])
        var restored := false
        if gear_window and token != "" and _departed.has(token):
            var d: Dictionary = _departed[token]
            if Time.get_ticks_msec() / 1000.0 - float(d["at"]) \
                    <= DEPARTED_TTL:
                p.kills = int(d["kills"])
                p.deaths = int(d["deaths"])
                p.assists = int(d["assists"])
                p.headshots = int(d["headshots"])
                p.damage_dealt = float(d["damage_dealt"])
                p.shots_fired = int(d["shots_fired"])
                p.shots_hit = int(d["shots_hit"])
                _med_state[token] = (d["meds"] as Dictionary).duplicate()
                restored = true
            _departed.erase(token)
        var meds := _med_counts(_med_key(p))
        rpc("net_player_profile", p.name, p.pname, p.net_look_items,
            p.net_attach)
        rpc_id(sender, "net_player_stats", p.name, p.kills, p.deaths,
            p.assists)
        _broadcast_stats()  # other guests see restored K/D/A too
        rpc_id(sender, "net_meds_sync", int(meds["bandages"]),
            int(meds["medkits"]))
        var fx: Dictionary = p.attach_fx(p.weapon_id)
        print("[NETTEST] PROFILE peer=", sender, " name=", p.pname,
            " look=", p.net_look_items, " attach_viper=",
            p.net_attach.get("viper", {}), " suppressed=",
            bool(fx.get("suppressed", false)), " dmg_mult=",
            float(fx.get("damage_mult", 1.0)), " restored=", restored,
            " K", p.kills, " D", p.deaths)
        return

@rpc("authority", "call_remote", "reliable")
func net_player_profile(node_name: String, pname: String,
        look: Dictionary, attach: Dictionary) -> void:
    for p in players:
        if p.name == node_name:
            if p == local_player:
                return  # our own echo; local choices already applied
            p.set_pname(pname)
            p.set_net_look(look)
            p.set_net_attachments(sanitize_attachments(attach))
            print("[NETTEST] PROFILE_APPLIED ", node_name, " ", pname,
                " look=", p.net_look_items)
            return

@rpc("authority", "call_remote", "reliable")
func net_player_stats(node_name: String, kills: int, deaths: int,
        assists: int) -> void:
    for p in players:
        if p.name == node_name:
            p.kills = kills
            p.deaths = deaths
            p.assists = assists
            print("[NETTEST] STATS ", node_name, " K", kills, " D", deaths)
            return

## v1.8 authoritative scoreboard sync: absolute K/D/A for everyone,
## sent on every kill and after a reconnect restore. The old guest
## path incremented kills/deaths locally in net_kill, which credited
## teamkills, never synced assists at all, and left other guests
## seeing a reconnected player's restored stats as 0.
func _broadcast_stats() -> void:
    if not (Net.is_online and Net.is_host):
        return
    var rows: Array = []
    for p in players:
        rows.append([p.name, p.kills, p.deaths, p.assists])
    rpc("net_stats_sync", rows)

@rpc("authority", "call_remote", "reliable")
func net_stats_sync(rows: Array) -> void:
    for row in rows:
        if row is Array and row.size() >= 4:
            for p in players:
                if p.name == String(row[0]):
                    p.kills = int(row[1])
                    p.deaths = int(row[2])
                    p.assists = int(row[3])
                    break

@rpc("authority", "call_remote", "reliable")
func net_meds_sync(bandages: int, medkits: int) -> void:
    if hud and hud.has_method("set_meds"):
        hud.set_meds(bandages, medkits)
    print("[NETTEST] MEDS_SYNC ", bandages, "/", medkits)

## Held-weapon sync so attachment meshes on remotes match the gun the
## owner actually has out (damage already used the net_shoot weapon).
## v4.2 loadout host-validate: guest sirf carried/melee, host-granted
## buzzsaw, ya respawn no-damage window mein apne loadout primaries par
## switch kar sakta hai. Ghalat request reject + asal weapon wapas bhejo.
func _host_can_switch(p: Player, weapon_id: String) -> bool:
    if weapon_id in p.carried or weapon_id == p.melee_id:
        return true
    if weapon_id == "buzzsaw":
        # counted belt, or an empty belt granted this life (switch
        # back to reload it; respawn/rematch revoke the grant)
        return int(p.ammo.get("buzzsaw", 0)) > 0 \
            or bool(_net_buzz_held.get(p.name, false))
    if p.is_invincible() and not p.net_loadout.is_empty():
        return weapon_id in p.net_loadout["primaries"] \
            or weapon_id == String(p.net_loadout["pistol"]) \
            or weapon_id == String(p.net_loadout["melee"])
    return false

@rpc("any_peer", "call_remote", "reliable")
func net_weapon_request(weapon_id: String) -> void:
    if not Net.is_host or not Weapons.DATA.has(weapon_id):
        return
    var sender := multiplayer.get_remote_sender_id()
    for p in players:
        if p.peer_id == sender and p.mode == "remote":
            # Child BC: switch spam har dafa broadcast + raise gate
            # dobara arm karta tha. 120 ms hadd (raise time is se
            # zyada hai); drop par asal weapon correction jata hai
            # taake guest ki halat host se alag na rahe.
            if not _net_rate_ok("weapon", sender, 120):
                rpc_id(sender, "net_player_weapon", p.name, p.weapon_id)
                return
            if _host_can_switch(p, weapon_id):
                if p.is_invincible() and weapon_id in Weapons.PRIMARY_IDS \
                        and not p.net_loadout.is_empty() \
                        and weapon_id in p.net_loadout["primaries"]:
                    p.carried[0] = weapon_id
                # v5.2 switch-during-reload rule (mirrors local):
                # switching is legal mid-reload and CANCELS it, mag
                # not refilled. Broadcast the reload end with the
                # weapon change so no screen keeps the old gun's
                # reload visual running on the new gun.
                var was_reloading: bool = p.is_reloading() \
                    and weapon_id != p.weapon_id
                var reload_wid: String = p.reload_weapon_id()
                var prev_weapon: String = p.weapon_id
                p.switch_weapon(weapon_id)
                if p.weapon_id == weapon_id \
                        and prev_weapon != weapon_id:
                    # v5.5 raise gate (see NET_RAISE_GRACE): first
                    # shot delayed by the raise unlock minus grace,
                    # from host receipt of this switch. Only an
                    # actual change arms it -- same-weapon asks and
                    # host-granted equips already held arm nothing.
                    _net_raise_until_ms[p.name] = \
                        Time.get_ticks_msec() + int(round(
                            (Weapons.switch_time(weapon_id) * 0.8
                            - NET_RAISE_GRACE) * 1000.0))
                rpc("net_player_weapon", p.name, weapon_id)
                if was_reloading:
                    print("[NETTEST] RELOAD_CANCEL_SWITCH ", p.pname,
                        " ", reload_wid, " -> ", weapon_id)
                    _net_reload_sent[p.name] = "0"
                    _net_reload_weapon[p.name] = reload_wid
                    rpc("net_player_reload", p.name, false,
                        reload_wid, 0.0, -1,
                        int(_net_reload_seq.get(p.name, 0)))
            else:
                print("[NETTEST] WEAPON_REJECT ", p.pname, " -> ",
                    weapon_id, " carried=", p.carried)
                rpc_id(sender, "net_player_weapon", p.name, p.weapon_id)
            return

@rpc("authority", "call_remote", "reliable")
func net_player_weapon(node_name: String, weapon_id: String) -> void:
    if not Weapons.DATA.has(weapon_id):
        return
    for p in players:
        if p.name == node_name:
            if p == local_player:
                if p.weapon_id != weapon_id:
                    p._force_weapon(weapon_id)  # host reject: wapas asal
                    _local_weapon_sent = weapon_id
                    hud.set_weapon()
            else:
                p.switch_weapon(weapon_id)
            return

## v5.0 LAN stance sync. Guest stance/slide changes go to the host
## (net_stance_request, sender-owned puppet only); the host validates
## and the change is broadcast to everyone (net_player_stance) from
## the _sync_stance poll, which also covers the host human and bots
## and any host-side correction (headroom-cancelled rise, death,
## respawn, countdown pose). Remote capsule+eye then glide with the
## owner's timing (Player.apply_remote_stance), so a crouched/prone/
## sliding guest finally reads -- and hit-tests -- that way on every
## screen instead of standing tall with a 1.80 m capsule.
func _stance_sig(p: Player) -> String:
    return p.stance + "|" + ("1" if p.sliding else "0")

func _sync_stance() -> void:
    if not Net.is_online:
        return
    if not Net.is_host:
        if local_player and is_instance_valid(local_player):
            var sig := _stance_sig(local_player)
            if sig != _local_stance_sent:
                _local_stance_sent = sig
                _local_stance_seq += 1
                _local_stance_sent_at = Time.get_ticks_msec()
                _local_stance_retries = 0
                rpc_id(1, "net_stance_request", local_player.stance,
                    local_player.sliding, _local_stance_seq)
            elif _local_stance_acked_seq < _local_stance_seq \
                    and _local_stance_retries < 4 \
                    and Time.get_ticks_msec() - _local_stance_sent_at \
                        >= 250:
                # BS: request rate-drop hua hoga (ya echo nahi aaya);
                # wohi seq dobara -- host seq ledger overwrite hi
                # karta hai, duplicate accept idempotent hai.
                _local_stance_retries += 1
                _local_stance_sent_at = Time.get_ticks_msec()
                print("[NETTEST] STANCE_RESEND seq=",
                    _local_stance_seq, " try=", _local_stance_retries,
                    " stance=", local_player.stance)
                rpc_id(1, "net_stance_request", local_player.stance,
                    local_player.sliding, _local_stance_seq)
        return
    var now := Time.get_ticks_msec()
    for p in players:
        if p.mode == "remote" and p.sliding:
            # host slide policing: a slide is 0.42-0.85 s at speed.
            # Past the grace it must have shown real replicated speed
            # (stationary fake slide) and it may not run forever
            # (permanent low capsule + slide pose). Force-end stays
            # crouched; the broadcast below corrects the owner too.
            var since := int(_net_slide_since.get(p.name, now))
            var fastest := maxf(float(_net_slide_max_speed.get(
                p.name, 0.0)), p.remote_speed())
            _net_slide_max_speed[p.name] = fastest
            var age := (now - since) / 1000.0
            if age > NET_SLIDE_MAX_TIME or (age > NET_SLIDE_SPEED_GRACE
                    and fastest < NET_SLIDE_MIN_SPEED):
                print("[NETTEST] STANCE_SLIDE_END ", p.pname,
                    " age=", snappedf(age, 0.01), " max_speed=",
                    snappedf(fastest, 0.1))
                p.apply_remote_stance("crouch", false)
                _net_slide_since.erase(p.name)
                _net_slide_max_speed.erase(p.name)
                _net_slide_cd_until[p.name] = now + 900
        var sig2 := _stance_sig(p)
        if String(_net_stance_sent.get(p.name, "")) != sig2:
            _net_stance_sent[p.name] = sig2
            if not p.sliding:
                _net_slide_since.erase(p.name)
                _net_slide_max_speed.erase(p.name)
            rpc("net_player_stance", p.name, p.stance, p.sliding,
                int(_net_stance_seq.get(p.name, 0)))

@rpc("any_peer", "call_remote", "reliable")
func net_stance_request(new_stance: String, new_sliding: bool,
        seq := 0) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    # Child BC: stance toggle spam broadcast amplification tha.
    # 40 ms hadd (aim 25 ms precedent); legit change-only hai.
    if not _net_rate_ok("stance", sender, 40):
        return
    for p in players:
        if p.peer_id != sender or p.mode != "remote":
            continue
        var ok := new_stance in ["stand", "crouch", "prone"]
        if ok and new_sliding and new_stance != "crouch":
            ok = false  # slide is crouch-height only
        if ok and not p.alive and (new_stance != "stand" or new_sliding):
            ok = false  # dead bodies do not crouch/prone/slide
        if ok and new_sliding and (countdown_active or match_over):
            ok = false  # frozen countdown / finished match: no slide
        if ok and new_sliding and not p.sliding and Time.get_ticks_msec() \
                < int(_net_slide_cd_until.get(p.name, 0)):
            ok = false  # slide cooldown (mirrors the local 0.90 s)
        if not ok:
            print("[NETTEST] STANCE_REJECT ", p.pname, " -> ",
                new_stance, " slide=", new_sliding, " alive=", p.alive)
            rpc_id(sender, "net_player_stance", p.name, p.stance,
                p.sliding, seq)
            return
        _net_stance_seq[p.name] = seq
        var was_sliding: bool = p.sliding
        p.apply_remote_stance(new_stance, new_sliding)
        if p.sliding and not was_sliding:
            _net_slide_since[p.name] = Time.get_ticks_msec()
            _net_slide_max_speed[p.name] = p.remote_speed()
        elif was_sliding and not p.sliding:
            _net_slide_since.erase(p.name)
            _net_slide_max_speed.erase(p.name)
            _net_slide_cd_until[p.name] = \
                Time.get_ticks_msec() + 900
        print("[NETTEST] STANCE ", p.pname, " -> ", p.stance,
            " slide=", p.sliding, " capsule=",
            snappedf(p.capsule_target_height(), 0.01))
        if String(_net_stance_sent.get(p.name, "")) == _stance_sig(p):
            # BS: sig pehle se broadcast hai, _sync_stance echo nahi
            # bhejega -- sender ko direct ack (1:1) taake guest ka
            # unacked-retry bekaar na chale.
            rpc_id(sender, "net_player_stance", p.name, p.stance,
                p.sliding, seq)
        return

@rpc("authority", "call_remote", "reliable")
func net_player_stance(node_name: String, new_stance: String,
        new_sliding: bool, seq := 0) -> void:
    if new_stance not in ["stand", "crouch", "prone"]:
        return
    for p in players:
        if p.name == node_name:
            if p == local_player and seq > 0 \
                    and seq < _local_stance_seq:
                return  # stale echo: we already sent a newer stance;
                # applying it would revert a rapid crouch->prone toggle
            if p == local_player:
                var incoming2 := new_stance + "|" \
                    + ("1" if new_sliding else "0")
                if incoming2 != _stance_sig(p) \
                        and _stance_sig(p) != _local_stance_sent:
                    return  # echo vs unsent newer local stance (v5.1
                    # aim-sync find; same clobber, same guard)
            var changed: bool = p.apply_remote_stance(new_stance,
                new_sliding and new_stance == "crouch")
            if p == local_player:
                # BS: host ne is seq tak confirm kar diya (echo,
                # correction ya no-change ack) -- retry band.
                if seq > _local_stance_acked_seq:
                    _local_stance_acked_seq = seq
                # host correction on our own body: remember what the
                # host believes; if local headroom reverted us, the
                # poll re-sends our actual stance and it converges
                _local_stance_sent = new_stance + "|" + \
                    ("1" if new_sliding else "0")
            if changed and (p.mode == "remote" or p == local_player):
                print("[NETTEST] STANCE_APPLY ", p.pname, " -> ",
                    p.stance, " slide=", p.sliding, " capsule=",
                    snappedf(p.capsule_target_height(), 0.01))
            return

## v5.1 LAN ADS/peek sync. Guest ADS/peek changes go to the host
## (net_aim_request, sender-owned puppet only); the host validates
## and the change is broadcast to everyone (net_player_aim) from the
## _sync_aim poll, which also covers the host human and bots and any
## host-side correction (death clear, ADS-at-speed force-end,
## respawn/countdown pose). Remote gun raise + peek lean then run
## through the normal _animate path (Player.apply_remote_aim), and
## scope glint reads the real ADS state with the scope bucket derived
## host-side from the validated weapon+attachments -- a guest cannot
## claim a scope it does not carry. Peek quantizes to 0.05 (human
## peek is exactly -1/0/1; bot lean values are coarser than that).
func _aim_peek_q(peek_val: float) -> float:
    return snappedf(clampf(peek_val, -1.0, 1.0), 0.05)

func _aim_sig(p: Player) -> String:
    return ("1" if p.ads else "0") + "|" \
        + String.num(_aim_peek_q(p.peek), 2)

func _sync_aim() -> void:
    if not Net.is_online:
        return
    if not Net.is_host:
        if local_player and is_instance_valid(local_player):
            var sig := _aim_sig(local_player)
            var now_g := Time.get_ticks_msec()
            if sig != _local_aim_sent \
                    and now_g - _local_aim_sent_at >= NET_AIM_GUEST_MS:
                _local_aim_sent = sig
                _local_aim_sent_at = now_g
                _local_aim_seq += 1
                rpc_id(1, "net_aim_request", local_player.ads,
                    _aim_peek_q(local_player.peek), _local_aim_seq)
        return
    var now := Time.get_ticks_msec()
    var poll_dt := clampf((now - _aim_poll_last_ms) / 1000.0, 0.0, 0.1) \
        if _aim_poll_last_ms > 0 else 0.0
    _aim_poll_last_ms = now
    for p in players:
        if p.is_reloading() and p.ads:
            # reload start drops ADS (guest puppets get this in
            # apply_remote_reload; host human/bots land here)
            p.apply_remote_aim(false, p.peek)
        if not p.alive and (p.ads or p.peek != 0.0):
            # corpses do not aim or lean; the broadcast below also
            # corrects the owner (respawn resets aim anyway)
            p.apply_remote_aim(false, 0.0)
        if p.mode == "remote" and p.ads and p.alive:
            # ADS-at-speed policing: local ADS caps move speed at
            # 2.35 m/s (scoped 1.6, crouch less, prone 0) once the
            # blend lands, so sustained replicated speed over 3.4
            # with ADS up is not a legal state. Grace covers the
            # enter-ADS deceleration + replication lag.
            # accumulate, decay slowly: replicated speed jitters
            # around the cap between synchronizer updates, so a
            # strict continuous timer would reset on every dip
            var accum := float(_net_ads_fast_accum.get(p.name, 0.0))
            if p.remote_speed() > NET_ADS_MAX_SPEED:
                accum += poll_dt
            else:
                accum = maxf(0.0, accum - poll_dt * 0.5)
            _net_ads_fast_accum[p.name] = accum
            if accum > NET_ADS_SPEED_GRACE:
                print("[NETTEST] AIM_ADS_SPEED_END ", p.pname,
                    " speed=", snappedf(p.remote_speed(), 0.1))
                p.apply_remote_aim(false, p.peek)
                ads_speed_end_count += 1
                _net_ads_fast_accum.erase(p.name)
                _net_ads_cd_until[p.name] = now + 900
        elif not p.ads:
            _net_ads_fast_accum.erase(p.name)
        var sig2 := _aim_sig(p)
        if String(_net_aim_sent.get(p.name, "")) != sig2 \
                and now - int(_net_aim_sent_at.get(p.name, -1000)) \
                    >= NET_AIM_BCAST_MS:
            _net_aim_sent[p.name] = sig2
            _net_aim_sent_at[p.name] = now
            rpc("net_player_aim", p.name, p.ads, _aim_peek_q(p.peek),
                int(_net_aim_seq.get(p.name, 0)))

@rpc("any_peer", "call_remote", "reliable")
func net_aim_request(new_ads: bool, new_peek: float, seq := 0) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    for p in players:
        if p.peer_id != sender or p.mode != "remote":
            continue
        var now := Time.get_ticks_msec()
        if now - int(_net_aim_req_at.get(sender, -1000)) \
                < NET_AIM_HOST_MS:
            # rate limit: drop, and (throttled) correct the sender so
            # its poll re-sends the latest state once the window opens
            if now - int(_net_aim_corr_at.get(sender, -1000)) >= 150:
                _net_aim_corr_at[sender] = now
                print("[NETTEST] AIM_RATE_DROP ", p.pname)
                rpc_id(sender, "net_player_aim", p.name, p.ads,
                    _aim_peek_q(p.peek), seq)
            return
        _net_aim_req_at[sender] = now
        var ok := is_finite(new_peek) and absf(new_peek) <= 1.0
        if ok and not p.alive and (new_ads or new_peek != 0.0):
            ok = false  # dead bodies do not aim or lean
        if ok and new_ads and p.sliding:
            ok = false  # slide drops ADS locally; same rule here
        if ok and new_ads and p.is_reloading():
            ok = false  # v5.2: no ADS while reloading (local rule;
            # a press during reload buffers owner-side and engages
            # after the reload end, which is sent before the aim)
        if ok and new_ads and (countdown_active or match_over):
            ok = false  # frozen countdown / finished match: no ADS
        if ok and new_ads and now \
                < int(_net_ads_cd_until.get(p.name, 0)):
            ok = false  # ADS cooldown after a speed force-end
        # weapon/scope: ADS is legal with every held weapon (melee
        # ADS zooms locally too, so rejecting it would fight the
        # owner's input), but the scope state is never guest-claimed:
        # glint derives the bucket from this host-validated weapon +
        # sanitized attachments. An unknown weapon id never aims.
        if ok and new_ads and not Weapons.DATA.has(p.weapon_id):
            ok = false
        if not ok:
            print("[NETTEST] AIM_REJECT ", p.pname, " ads=", new_ads,
                " peek=", snappedf(new_peek, 0.01), " alive=", p.alive,
                " sliding=", p.sliding, " reloading=", p.is_reloading(),
                " weapon=", p.weapon_id)
            _net_aim_corr_at[sender] = now
            rpc_id(sender, "net_player_aim", p.name, p.ads,
                _aim_peek_q(p.peek), seq)
            return
        _net_aim_seq[p.name] = seq
        p.apply_remote_aim(new_ads, _aim_peek_q(new_peek))
        print("[NETTEST] AIM ", p.pname, " ads=", p.ads,
            " peek=", snappedf(p.peek, 0.01), " scope=",
            Weapons.scope_bucket(p.weapon_id,
                p.attach_selection(p.weapon_id)))
        return

@rpc("authority", "call_remote", "reliable")
func net_player_aim(node_name: String, new_ads: bool,
        new_peek: float, seq := 0) -> void:
    if not is_finite(new_peek) or absf(new_peek) > 1.0:
        return
    for p in players:
        if p.name == node_name:
            if p == local_player and seq > 0 \
                    and seq < _local_aim_seq:
                return  # stale echo: we already sent a newer aim
            if p == local_player:
                var incoming := ("1" if new_ads else "0") + "|" \
                    + String.num(_aim_peek_q(new_peek), 2)
                if incoming != _aim_sig(p) \
                        and _aim_sig(p) != _local_aim_sent:
                    return  # echo of the last sent aim, but a newer
                    # local change is still unsent (throttle window):
                    # applying it would clobber that change (peek is
                    # a plain var, nothing would restore it). The
                    # poll sends the newer aim; a real correction
                    # for it then applies with sig == sent.
            var changed: bool = p.apply_remote_aim(new_ads, new_peek)
            if p == local_player:
                # host correction on our own body: remember what the
                # host believes; if input still holds a different
                # aim, the poll re-sends it and it converges (or the
                # host keeps rejecting an illegal state, rate-limited)
                _local_aim_sent = _aim_sig(p)
                if changed:
                    # a real correction (not our own echo): back off
                    # before re-sending so a held-but-illegal aim
                    # (ADS cooldown) cannot reject-loop at full rate
                    _local_aim_sent_at = Time.get_ticks_msec() + 160
            if changed and (p.mode == "remote" or p == local_player):
                print("[NETTEST] AIM_APPLY ", p.pname, " ads=", p.ads,
                    " peek=", snappedf(p.peek, 0.01))
            return

## v5.2 LAN reload sync. Guest reload start/end goes to the host
## (net_reload_request, sender-owned puppet only); the host
## validates and derives the duration from the validated weapon +
## sanitized attachments + claimed ammo_left, applies it to the
## puppet (reload clip/prop via Player.apply_remote_reload, ADS
## dropped), and the _sync_reload poll broadcasts start/end to
## everyone (net_player_reload) -- also covering the host human,
## bots, death/respawn clears and natural completion (the puppet
## timer expires host-side even if the guest never sends the end,
## so a withheld end cannot stretch the reload). End is cancel
## semantics (sprint/slide/vault/switch/death): accepted any time,
## magazine not refilled. A weapon switch mid-reload stays legal
## and cancels (see net_weapon_request); ADS mid-reload is
## rejected in net_aim_request.
func _reload_sig(p: Player) -> String:
    if not p.is_reloading():
        return "0"
    return "1|" + p.reload_weapon_id() + "|" \
        + str(p.reload_ammo_left())

func _send_reload_state(peer_id: int, p: Player, seq: int) -> void:
    rpc_id(peer_id, "net_player_reload", p.name, p.is_reloading(),
        p.reload_weapon_id(), p.reload_remaining(),
        p.reload_ammo_left(), seq)

func _sync_reload() -> void:
    if not Net.is_online:
        return
    if not Net.is_host:
        if local_player and is_instance_valid(local_player):
            var sig := _reload_sig(local_player)
            if sig != _local_reload_sent:
                # v5.3: an end is a completion (not a cancel) when the
                # gun that was reloading now holds a full mag -- the
                # physics refill landed. Sprint/slide/switch/death
                # cancels keep the counted rounds, so they read false.
                # v5.4: the poll can also land between wall-clock
                # expiry and the physics refill frame (physics lags
                # under load): the timer is expired but not yet
                # cleared and the mag is not yet full. That is still
                # a completion -- reading it as a cancel made the
                # host drop the ledger refill for a legit reload.
                var completed := false
                if sig == "0" and _local_reload_sent.begins_with("1|"):
                    var prev_wid := _local_reload_sent.split("|")[1]
                    completed = Weapons.DATA.has(prev_wid) \
                        and (int(local_player.ammo.get(prev_wid, 0)) \
                            >= local_player.mag_size(prev_wid)
                            or _reload_expired_pending(local_player,
                                prev_wid))
                _local_reload_sent = sig
                _local_reload_seq += 1
                rpc_id(1, "net_reload_request",
                    local_player.is_reloading(),
                    local_player.reload_weapon_id(),
                    local_player.reload_ammo_left(),
                    _local_reload_seq, completed)
        return
    for p in players:
        if not p.alive and p.is_reloading():
            p.apply_remote_reload(false, p.reload_weapon_id())
        var sig2 := _reload_sig(p)
        if String(_net_reload_sent.get(p.name, "")) != sig2:
            _net_reload_sent[p.name] = sig2
            if p.is_reloading():
                _net_reload_weapon[p.name] = p.reload_weapon_id()
                # held gun first: a bot/host switch + instant reload
                # must not land on screens still showing the old gun
                # (receiver refuses a start for a gun not held)
                if String(_net_weapon_sent.get(p.name, "")) \
                        != p.weapon_id:
                    _net_weapon_sent[p.name] = p.weapon_id
                    rpc("net_player_weapon", p.name, p.weapon_id)
                rpc("net_player_reload", p.name, true,
                    p.reload_weapon_id(), p.reload_remaining(),
                    p.reload_ammo_left(),
                    int(_net_reload_seq.get(p.name, 0)))
            else:
                rpc("net_player_reload", p.name, false,
                    String(_net_reload_weapon.get(p.name, "")), 0.0,
                    -1, int(_net_reload_seq.get(p.name, 0)))

## v5.3: counted rounds in a guest puppet's magazine (host ledger).
func _counted_ammo(p: Player, weapon_id: String) -> int:
    return int(p.ammo.get(weapon_id, 0))

## v5.3: push the counted rounds back to the guest so a rejected
## shot/reload claim resyncs its local mag instead of desyncing by
## the rejected rounds. Throttled per peer (a shot flood while
## reloading must not become a correction flood); reload-claim
## mismatches force one through.
func _send_ammo_correction(p: Player, weapon_id: String,
        force := false) -> void:
    if p.peer_id <= 1 or not Weapons.DATA.has(weapon_id):
        return
    var now := Time.get_ticks_msec()
    if not force and now - int(_net_ammo_corr_at.get(p.peer_id,
            -1000)) < 150:
        return
    _net_ammo_corr_at[p.peer_id] = now
    rpc_id(p.peer_id, "net_ammo_sync", weapon_id,
        _counted_ammo(p, weapon_id))

## v5.4: reload timer expired by wall clock but the physics
## refill frame has not run yet (physics lags under load): the
## timer fields are still set, unlike every cancel path which
## clears them. Optionally require a specific weapon.
func _reload_expired_pending(p: Player, wid := "") -> bool:
    return p._reload_until > 0.0 \
        and Time.get_ticks_msec() / 1000.0 >= p._reload_until \
        and p._reload_weapon_id != "" \
        and (wid == "" or p._reload_weapon_id == wid)

## v5.3: finalize a puppet reload that completed owner-side inside
## the grace window: refill the ledger to mag+chamber (the same
## capacity player physics would apply at timer expiry), then end
## the replicated reload. v5.4: also finalizes an expired-pending
## reload (timer done, physics refill frame not yet run) so the
## ledger never lags the guest mag by a frame. Returns false when
## neither reloading nor expired-pending.
func _finalize_reload(p: Player) -> bool:
    if not p.is_reloading() and not _reload_expired_pending(p):
        return false
    var wid: String = p._reload_weapon_id
    p.ammo[wid] = Weapons.reload_capacity(wid,
        p.attach_selection(wid), p._reload_ammo_left)
    p.apply_remote_reload(false, wid)
    print("[NETTEST] RELOAD_FINALIZE ", p.pname, " ", wid,
        " counted=", _counted_ammo(p, wid))
    return true

@rpc("authority", "call_remote", "reliable")
func net_ammo_sync(weapon_id: String, rounds: int) -> void:
    if local_player == null or not Weapons.DATA.has(weapon_id):
        return
    if String(Weapons.get_data(weapon_id).get("kind", "")) == "Melee":
        return  # melee is never counted
    local_player.ammo[weapon_id] = clampi(rounds, 0,
        local_player.mag_size(weapon_id) + 1)  # +1 = chamber round
    if weapon_id == local_player.weapon_id:
        on_hud_weapon()
    print("[NETTEST] AMMO_APPLY ", weapon_id, " rounds=",
        int(local_player.ammo[weapon_id]))

@rpc("any_peer", "call_remote", "reliable")
func net_reload_request(reloading: bool, weapon_id: String,
        ammo_left: int, seq := 0, completed := false) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    for p in players:
        if p.peer_id != sender or p.mode != "remote":
            continue
        var now := Time.get_ticks_msec()
        if now - int(_net_reload_req_at.get(sender, -1000)) \
                < NET_RELOAD_HOST_MS:
            if now - int(_net_reload_corr_at.get(sender, -1000)) \
                    >= 150:
                _net_reload_corr_at[sender] = now
                print("[NETTEST] RELOAD_RATE_DROP ", p.pname)
                _send_reload_state(sender, p, seq)
            return
        _net_reload_req_at[sender] = now
        if not reloading:
            # end/cancel: always legal (completion, sprint, slide,
            # vault, switch, death all land here). v5.3: a claimed
            # completion inside the grace window refills the counted
            # ledger (the guest finished one hop before the puppet
            # timer). v5.4: a completion claimed earlier than the
            # grace (frame stall delayed the start request, so the
            # puppet timer legitimately lags) no longer cancels the
            # refill -- the host timer keeps running and refills the
            # ledger at its own expiry, shots before the grace
            # window still reject as reloading, so an early claim
            # gains a cheat nothing and a legit reload always lands.
            # A true cancel (completed=false) still ends it with
            # the counted rounds kept.
            _net_reload_seq[p.name] = seq
            if completed and ((p.is_reloading()
                    and p.reload_remaining() <= NET_RELOAD_GRACE)
                    or _reload_expired_pending(p)):
                _finalize_reload(p)
            elif completed and p.is_reloading():
                print("[NETTEST] RELOAD_END_EARLY ", p.pname, " ",
                    p.reload_weapon_id(), " remaining=",
                    snappedf(p.reload_remaining(), 0.01),
                    " counted=", _counted_ammo(p, p.reload_weapon_id()))
            elif p.apply_remote_reload(false, p.reload_weapon_id()):
                print("[NETTEST] RELOAD_END ", p.pname, " ",
                    p.weapon_id, " completed=", completed,
                    " counted=", _counted_ammo(p, p.weapon_id))
            return
        var ok: bool = Weapons.DATA.has(weapon_id) \
            and weapon_id == p.weapon_id
        if ok and String(Weapons.get_data(weapon_id).get(
                "kind", "")) == "Melee":
            ok = false  # melee never reloads locally (mag = ammo)
        if ok and (ammo_left < 0
                or ammo_left >= p.mag_size(weapon_id)):
            ok = false  # reload only from a non-full magazine
        if ok and not p.alive:
            ok = false  # dead bodies do not reload
        if ok and p.sliding:
            ok = false  # slide cancels/queues reload locally
        if ok and (countdown_active or match_over):
            ok = false  # frozen countdown / finished match
        if ok and p.is_reloading() \
                and p.reload_weapon_id() != weapon_id:
            ok = false  # finish/cancel/switch out of this one first
        if not ok:
            print("[NETTEST] RELOAD_REJECT ", p.pname, " -> ",
                weapon_id, " ammo_left=", ammo_left, " alive=",
                p.alive, " sliding=", p.sliding, " held=",
                p.weapon_id, " reloading=", p.is_reloading())
            _net_reload_corr_at[sender] = now
            _send_reload_state(sender, p, seq)
            return
        if p.is_reloading():
            _net_reload_seq[p.name] = seq
            return  # duplicate start: first start wins, no restart
        # v5.3: the claim must equal the host-counted rounds. A
        # mismatch (cheat claim, or a legit desync from a rejected
        # shot) is rejected and the counted rounds are pushed back;
        # the guest re-presses reload with the true mag. Duration
        # below is therefore priced from counted ammo, never claimed.
        var counted := _counted_ammo(p, weapon_id)
        if ammo_left != counted:
            print("[NETTEST] RELOAD_AMMO_MISMATCH ", p.pname, " ",
                weapon_id, " claim=", ammo_left, " counted=", counted)
            _net_reload_corr_at[sender] = now
            _send_ammo_correction(p, weapon_id, true)
            _send_reload_state(sender, p, seq)
            return
        _net_reload_seq[p.name] = seq
        # host-derived duration: weapon + sanitized attachments +
        # counted ammo state; the guest cannot claim a shorter reload
        var dur := Weapons.reload_time(weapon_id,
            p.attach_selection(weapon_id), counted)
        p.apply_remote_reload(true, weapon_id, dur, counted)
        print("[NETTEST] RELOAD ", p.pname, " ", weapon_id,
            " ammo_left=", counted, " dur=", snappedf(dur, 0.01))
        return

@rpc("authority", "call_remote", "reliable")
func net_player_reload(node_name: String, reloading: bool,
        weapon_id: String, duration: float, ammo_left: int,
        seq := 0) -> void:
    if reloading and (not Weapons.DATA.has(weapon_id)
            or not is_finite(duration) or duration <= 0.0
            or duration > 9.0):
        return
    for p in players:
        if p.name == node_name:
            if p == local_player and seq > 0 \
                    and seq < _local_reload_seq:
                return  # stale echo: a newer reload change is sent
            if p == local_player:
                var incoming := ("1|" + weapon_id + "|"
                    + str(ammo_left)) if reloading else "0"
                if incoming != _reload_sig(p) \
                        and _reload_sig(p) != _local_reload_sent:
                    return  # echo vs unsent newer local change; the
                    # poll sends it and a real correction then lands
            # v5.3: an end broadcast landing inside the grace window
            # of our own reload expiry is that reload completing --
            # finalize the refill instead of cancelling it (a frame
            # stall can deliver the broadcast before local physics
            # applies the completion refill).
            var changed := false
            if not reloading and p == local_player \
                    and ((p.is_reloading()
                        and p.reload_remaining() <= NET_RELOAD_GRACE)
                        or _reload_expired_pending(p, weapon_id)):
                changed = _finalize_reload(p)
            else:
                changed = p.apply_remote_reload(reloading,
                    weapon_id, duration, ammo_left)
            if p == local_player:
                # host correction on our own body: remember what the
                # host believes; the poll re-sends any difference
                _local_reload_sent = _reload_sig(p)
            if changed and (p.mode == "remote" or p == local_player):
                print("[NETTEST] RELOAD_APPLY ", p.pname,
                    " reloading=", p.is_reloading(), " weapon=",
                    p.weapon_id, " remaining=",
                    snappedf(p.reload_remaining(), 0.01))
            return

## v2.1 sync gating acks: guest built its roster / a spawned player,
## so the host can show that peer the synchronizers (see
## _set_sync_visibility). Sender-validated against live peers.
@rpc("any_peer", "call_remote", "reliable")
func net_roster_ready() -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    # Child BC: aik roster_ready = 8 players x 3 RPC wapas. Legit
    # join/rematch par aik dafa hai; 2 s hadd.
    if not _net_rate_ok("roster_ready", sender, 2000):
        return
    if sender in multiplayer.get_peers():
        for p in players:
            _set_sync_visibility(p, sender, true)
            # v5.0 late joiner/reconnect: current stance of everyone
            # (a prone bot / crouched host must not read as standing)
            rpc_id(sender, "net_player_stance", p.name, p.stance,
                p.sliding, int(_net_stance_seq.get(p.name, 0)))
            # v5.1 late joiner/reconnect: current ADS/peek of everyone
            rpc_id(sender, "net_player_aim", p.name, p.ads,
                _aim_peek_q(p.peek), int(_net_aim_seq.get(p.name, 0)))
            # v5.2 late joiner/reconnect: reload in progress (with
            # remaining time) or explicitly not reloading
            _send_reload_state(sender, p,
                int(_net_reload_seq.get(p.name, 0)))
        print("[NETTEST] SYNC_ON peer=", sender, " (roster)")

@rpc("any_peer", "call_remote", "reliable")
func net_spawn_ready(node_name: String) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    # Child BC: legit join par ~8 spawn_ready aik saath aatay hain,
    # is liye burst hadd hai: 16 / 2 s / peer, us se oopar drop.
    var now_ms := Time.get_ticks_msec()
    var win: Array = _net_spawn_ready_at.get(sender, [0, 0])
    if now_ms - int(win[0]) >= 2000:
        win = [now_ms, 0]
    win[1] = int(win[1]) + 1
    _net_spawn_ready_at[sender] = win
    if int(win[1]) > 16:
        net_rate_drops += 1
        return
    if sender in multiplayer.get_peers():
        for p in players:
            if p.name == node_name:
                _set_sync_visibility(p, sender, true)
                rpc_id(sender, "net_player_stance", p.name, p.stance,
                    p.sliding, int(_net_stance_seq.get(p.name, 0)))
                rpc_id(sender, "net_player_aim", p.name, p.ads,
                    _aim_peek_q(p.peek),
                    int(_net_aim_seq.get(p.name, 0)))
                _send_reload_state(sender, p,
                    int(_net_reload_seq.get(p.name, 0)))
                print("[NETTEST] SYNC_ON peer=", sender, " node=", node_name)

@rpc("authority", "call_remote", "reliable")
func net_spawn_player(node_name: String, pname: String, team: int,
        peer: int, pos: Vector3, look := {}, attach := {}) -> void:
    var existing := _players_node.get_node_or_null(node_name)
    if existing:
        if existing in players and not existing.is_queued_for_deletion():
            return  # genuine duplicate spawn
        # stale same-name node (queued free / not in roster): drop it
        # now or the spawn below is auto-renamed and sync misses it
        players.erase(existing)
        _free_player_now(existing)
    var p := _spawn_player(team, pname, "remote", peer, node_name,
        look, attach)
    p.global_position = pos
    if Net.is_online and not Net.is_host:
        rpc_id(1, "net_spawn_ready", node_name)

@rpc("authority", "call_remote", "reliable")
func net_remove_player(node_name: String) -> void:
    for p in players.duplicate():
        if p.name == node_name:
            players.erase(p)
            _free_player_now(p)

## v5.4: burst capacity for a weapon's token bucket (see the
## NET_FIRE_BURST_WINDOW note at the state declarations).
func _net_fire_capacity(weapon_id: String) -> float:
    var interval := float(Weapons.get_data(weapon_id)["interval"])
    return 1.0 + floorf(NET_FIRE_BURST_WINDOW / interval)

## v5.4: refill p's bucket for weapon_id by elapsed host time at
## the weapon RPM and spend one token if available. The refilled
## state is stored either way, so a rejected shot neither gains
## nor loses refill credit. 0.001 token epsilon absorbs msec
## clock quantization only (0.1% of rate, not a cheat margin).
func _net_fire_take(p: Player, weapon_id: String) -> bool:
    var interval := float(Weapons.get_data(weapon_id)["interval"])
    var cap := _net_fire_capacity(weapon_id)
    var now_ms := Time.get_ticks_msec()
    var per_weapon: Dictionary = _net_fire_buckets.get(p.name, {})
    var bucket: Dictionary = per_weapon.get(weapon_id,
        {"tokens": cap, "at_ms": now_ms})
    var elapsed := maxf(0.0,
        float(now_ms - int(bucket["at_ms"])) / 1000.0)
    var tokens := minf(cap,
        float(bucket["tokens"]) + elapsed / interval)
    var ok := tokens >= 0.999
    if ok:
        tokens -= 1.0
    per_weapon[weapon_id] = {"tokens": tokens, "at_ms": now_ms}
    _net_fire_buckets[p.name] = per_weapon
    return ok

## v5.3 host shot counting: every accepted guest shot decrements
## the puppet's counted magazine for that weapon (melee exempt --
## infinite swings, never reloads). Shots are rejected host-side
## while reloading (past the completion grace), on an empty counted
## mag, during countdown/match-over, or with a non-finite direction;
## a reject pushes the counted rounds back so the guest's local mag
## resyncs. Respawn/rematch refill the ledger, switches preserve it
## per weapon (and cancel any reload), pickups refill it -- all the
## paths that already wrote the puppet ammo dict. v5.4: an
## otherwise-legal shot must also spend a fire-rate token (melee
## included -- a flooded pan is still damage); excess shots are
## rejected as "fire_rate" with the same ammo correction, so the
## guest mag resyncs to the counted rounds instead of desyncing.
## v5.5: before the token, a shot inside the weapon-raise gate
## (armed by net_weapon_request) rejects as "raise" and a claimed
## origin farther than NET_ORIGIN_MAX_DIST from the puppet eye
## rejects as "origin" -- neither spends a token or a round, and
## the ammo correction resyncs the guest mag the same way.
@rpc("any_peer", "call_remote", "reliable")
func net_shoot(origin: Vector3, dir: Vector3, weapon_id: String) -> void:
    if not Net.is_host:
        return
    var sender := multiplayer.get_remote_sender_id()
    for p in players:
        if p.peer_id != sender or p.mode != "remote":
            continue
        if not p.alive or weapon_id != p.weapon_id \
                or not Weapons.DATA.has(weapon_id):
            return  # loadout se bahar ki goli host nahi manta
        var melee: bool = String(Weapons.get_data(weapon_id).get(
            "kind", "")) == "Melee"
        if _reload_expired_pending(p, weapon_id):
            _finalize_reload(p)  # physics refill frame lagged expiry
        var reject := ""
        if countdown_active or match_over or p.frozen:
            reject = "frozen"
        elif not (is_finite(origin.x) and is_finite(origin.y)
                and is_finite(origin.z) and is_finite(dir.x)
                and is_finite(dir.y) and is_finite(dir.z)) \
                or dir.length() < 0.5:
            reject = "bad_dir"
        elif not melee and p.is_reloading():
            if p.reload_remaining() <= NET_RELOAD_GRACE \
                    and p.reload_weapon_id() == weapon_id:
                _finalize_reload(p)  # completed owner-side, one hop ago
            else:
                reject = "reloading"
        if reject == "" and not melee \
                and _counted_ammo(p, weapon_id) <= 0:
            reject = "empty"
        var now_ms := Time.get_ticks_msec()
        var raise_left_ms := maxi(0,
            int(_net_raise_until_ms.get(p.name, 0)) - now_ms)
        var eye_dist := origin.distance_to(p.eye_pos()) \
            if is_finite(origin.x) and is_finite(origin.y) \
            and is_finite(origin.z) else 0.0
        if reject == "" and raise_left_ms > 0:
            reject = "raise"
            net_raise_rejects += 1
        if reject == "" and eye_dist > NET_ORIGIN_MAX_DIST:
            reject = "origin"
            net_origin_rejects += 1
        if reject == "" and not _net_fire_take(p, weapon_id):
            reject = "fire_rate"
            net_rate_rejects += 1
        if reject != "":
            net_shot_rejects += 1
            if now_ms - int(_net_shot_reject_at.get(sender,
                    -1000)) >= 150:
                _net_shot_reject_at[sender] = now_ms
                print("[NETTEST] SHOT_REJECT ", p.pname, " ", weapon_id,
                    " reason=", reject, " counted=",
                    _counted_ammo(p, weapon_id), " reloading=",
                    p.is_reloading(), " raise_left_ms=",
                    raise_left_ms, " eye_dist=",
                    snappedf(eye_dist, 0.01))
            if not melee:
                _send_ammo_correction(p, weapon_id)
            return
        if not melee:
            p.ammo[weapon_id] = _counted_ammo(p, weapon_id) - 1
            net_shots_counted += 1
        p.shots_fired += int(Weapons.get_data(weapon_id)["pellets"])
        p.invincible_until = 0.0  # attacking ends spawn protection
        resolve_shot(p, origin, dir.normalized(), weapon_id)
        return

@rpc("authority", "call_remote", "unreliable")
func net_tracer(from: Vector3, to: Vector3, team: int,
        weapon_id := "") -> void:
    _spawn_tracer(from, to, team, weapon_id)

## Stun white-out on the victim's own screen (LAN guest).
@rpc("authority", "call_remote", "reliable")
func net_blind(duration: float) -> void:
    if local_player:
        local_player.blind_until = \
            Time.get_ticks_msec() / 1000.0 + duration
    if feedback:
        feedback.show_stun(duration)
    Sfx.play("stun_ring", -7.0)

@rpc("authority", "call_remote", "reliable")
func net_player_state(node_name: String, hp: float, is_alive: bool, pos: Vector3) -> void:
    for p in players:
        if p.name == node_name:
            p.health = hp
            if is_alive and not p.alive:
                p.alive = true
                p.visible = true
                p.collision_layer = 2
                p.global_position = pos
                # v5.2: mirror host _respawn loadout reset -- guest
                # local ammo/grenades were never refilled, so a
                # death-cancelled reload respawned with the old mag
                for id in Weapons.DATA:
                    p.ammo[id] = 0 if id == "buzzsaw" \
                        else p.mag_size(id)
                if p.weapon_id == "buzzsaw":
                    p.switch_weapon("viper")
                p.grenades = Weapons.GRENADE_COUNT
                p.on_respawn()
                if p == local_player:
                    _end_killcam()
                    hud.set_health(100)
                    hud.show_respawn("")
            elif not is_alive and p.alive:
                p.alive = false
                p.on_death(null)
                p.set_deferred("collision_layer", 0)
                if p == local_player:
                    _respawn_base = "ELIMINATED — respawn in "
                    _respawn_deadline = Time.get_ticks_msec() / 1000.0 + RESPAWN_TIME
                    hud.show_respawn(_respawn_base + "2.5s")
            if p == local_player:
                hud.set_health(maxf(0.0, hp))
            return

@rpc("authority", "call_remote", "reliable")
func net_kill(killer: String, victim: String, wname: String, headshot: bool, team: int, s0: int, s1: int, killer_node := "", victim_node := "") -> void:
    score = [s0, s1]
    # K/D/A arrive as absolute values via net_stats_sync (host sends
    # it right after this RPC); incrementing here credited teamkills
    # and could never represent assists.
    hud.set_score(s0, s1)
    var local_killer: bool = local_player != null \
        and killer_node == local_player.name
    var local_victim: bool = local_player != null \
        and victim_node == local_player.name
    var victim_team := 1 - team
    for p in players:
        if p.name == victim_node:
            victim_team = p.team  # teamkill/suicide: victim keeps own colour
            break
    if hud.has_method("add_kill_entry"):
        hud.add_kill_entry(killer, team, wname, victim, victim_team,
            headshot, local_killer, local_victim)
    else:
        hud.add_killfeed(killer + "  [" + wname
            + (" ☠HS" if headshot else "") + "]  " + victim,
            Player.TEAM_COLORS[team].lightened(0.35), "kill")
    # v2.0 banner on the client too (host path is _kill/_note_kill_banner)
    if local_victim:
        _streak_count = 0
    _note_kill_banner(local_killer, killer, team, killer == victim)
    # v1.2 LAN-client killcam: killer node is in the roster payload
    if local_player and victim_node == local_player.name and killer != victim:
        for p in players:
            if p.name == killer_node:
                _start_killcam(p, wname, headshot)
                break

@rpc("authority", "call_remote", "reliable")
func net_lmg(available: bool, who: String) -> void:
    net_pickup_state(0, available, who)  # legacy alias; LMG is pickup 0

@rpc("authority", "call_remote", "reliable")
func net_match_end(winning_team: int, s0: int, s1: int, mvp_name: String,
        rows: Array = []) -> void:
    score = [s0, s1]
    match_over = true
    for row in rows:
        if int(row.get("peer", -1)) == multiplayer.get_unique_id():
            _record_local_result(winning_team == local_team,
                int(row.get("kills", 0)), int(row.get("deaths", 0)),
                int(row.get("headshots", 0)), int(row.get("assists", 0)),
                int(row.get("damage", 0)), int(row.get("shots_fired", 0)),
                int(row.get("shots_hit", 0)), true)
            break
    if hud.has_method("show_results") and not rows.is_empty():
        hud.show_results({"winner": winning_team, "score": [s0, s1],
            "mvp": mvp_name, "rows": rows})
    else:
        var text := ("VICTORY\n" if winning_team == local_team else "DEFEAT\n")
        text += "Score  " + str(s0) + " — " + str(s1) + "\nMVP: " + mvp_name
        hud.show_end(text)
    Sfx.stop_ambient()
    Sfx.play("match_end_win" if winning_team == local_team else "match_end_lose",
        -6.0, 1.0, "Music")
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
