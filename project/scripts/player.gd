class_name Player
extends CharacterBody3D
# Human / bot / remote-puppet player. Match (authority) resolves damage & score.
# v0.2 gameplay pass: animation states (Quaternius clips), team colours,
# nameplates, hit flash / death fall / spawn shield, gun-in-hand view model
# with sway/bob/recoil/reload procedural animation, recoil patterns, spread
# bloom, footsteps, sprint FOV kick, landing dip, smarter bots.

signal damaged(attacker: Player, headshot: bool)
signal died(attacker: Player)

var team := 0
var pname := "Player"
var mode := "bot"  # human | bot | remote
var peer_id := 1
var match_ref: Node = null
var health := 100.0
var alive := true
var kills := 0
var deaths := 0
var assists := 0
var headshots := 0  # headshot kills this match (profile accumulation)
var damage_dealt := 0.0
var shots_fired := 0
var shots_hit := 0
var frozen := false  # match-start countdown: look around, no move/fire
var recent_damagers := {}  # attacker instance id -> {player, dmg, at} (assists)
var weapon_id := "viper"
# v4.1 carry-2 (Omer): [selected primary, secondary]. Secondary shuru
# mein pistol; enemy weapon equip ho to secondary woh ban jata hai.
# Melee alag quick slot. Loadout change sirf respawn no-damage window.
var carried: Array = ["viper", "pistol"]
var melee_id := "pan"
var net_loadout := {}  # v4.2 host-validated loadout (remote guest)
var ammo := {}
var invincible_until := 0.0
var last_damage_time := -99.0
var stance := "stand"  # stand | crouch | prone
var ads := false
var yaw := 0.0
var pitch := 0.0
var peek := 0.0  # -1 left, 1 right (HUD writes this directly)
var sprinting := false
# v3.1 slide (PUBG Mobile TDM/Arena: hold crouch while running,
# longer hold = farther slide, shooting stays free). Burst decays
# 8.6 -> 3.2 m/s, stance reads crouch (low capsule + camera dip),
# jump cancels with momentum kept, ADS is dropped, cooldown after.
var sliding := false
var slide_count := 0  # harness / bot-slide proof counter
var touch_slide := false  # HUD slide button held
var _slide_t := 0.0
var _slide_dir := Vector3.ZERO
var _slide_cd_until := 0.0
var _slide_held := false  # crouch/slide input still held (extends)
var _slide_dust: CPUParticles3D = null
const SLIDE_MIN_TIME := 0.42
const SLIDE_MAX_TIME := 0.85
const SLIDE_COOLDOWN := 0.90
const SLIDE_START_SPEED := 8.6
const SLIDE_END_SPEED := 3.2
# v3.1 TDM boost gauge (Weapons.REGEN_*): 50% spawn, kill +50,
# assist +20; regen drains it 1:1. Kills/assists are match-written,
# so the gauge tops up by watching those counters change.
var boost_gauge := Weapons.BOOST_GAUGE_SPAWN
var blind_until := 0.0  # stun grenade: white-out + slow turn
var _gauge_kills_seen := 0
var _gauge_assists_seen := 0
var spread_mult := 1.0  # read by match.resolve_shot
var bot_difficulty := 1.0  # >1 harder; match sets it, nothing else drives it yet

# touch input (written by HUD)
var touch_move := Vector2.ZERO
var touch_fire := false
var touch_ads := false
var touch_jump := false
var touch_sprint := false
var _sprint_lock := false  # AW: joystick full-push sprint lock (PUBG)
var _crouch_held := false  # HUD crouch button held (slide trigger)
var grenades := 2
var grenade_type := "frag"  # frag|smoke|stun|molotov (equipped item)
var grenade_finish := "factory"

# v1.8 input buffer: a press that lands while the action is blocked
# (weapon raise / reload tail / airborne for jump) is queued instead
# of dropped, and executes the frame the window opens. Plain buffer
# is 0.25 s; when the blocking window's end is known and near, the
# queue extends to just past it (raise block alone is 0.36-0.64 s, so
# a flat 0.25 s from an early press would still expire mid-raise).
# Total queue is capped so a stale press never fires seconds later.
const INPUT_BUFFER := 0.25
const INPUT_BUFFER_MAX_QUEUE := 1.05  # longest block: slide 0.85 + tail
var _buf_reload_until := 0.0
var _buf_fire_until := 0.0
var _buf_ads_until := 0.0
var _buf_jump_until := 0.0
var _buf_slide_until := 0.0
var _buf_vault_action := ""  # crouch|prone|grenade|weapon_N pressed mid-vault
var _reload_sprint_hold := false  # reload pressed while sprinting: jog until done/re-push
var _ads_input_was := false
var _fire_input_was := false
# v2.3 phone-test fix: desktop mouse fire/ADS is TRACKED from real
# mouse events only, never polled. Polling the left mouse button
# also reports the emulated mouse twin of every screen touch
# (emulate_mouse_from_touch=true, needed for menu Buttons), so
# polling made ANY tap anywhere on the phone fire the gun.
# Emulated events carry a negative device id (-1 observed, not -2
# as the old HUD swallow assumed); accept_event() cannot clear the
# polled state, hence this event-tracked replacement.
var _mouse_fire := false
var _mouse_ads := false

func _input(event: InputEvent) -> void:
    if mode != "human":
        return
    if event is InputEventMouseButton:
        var mb := event as InputEventMouseButton
        if mb.device < 0:
            return  # emulated twin of a touch: HUD buttons own it
        if not mb.pressed:
            if mb.button_index == MOUSE_BUTTON_LEFT:
                _mouse_fire = false
            elif mb.button_index == MOUSE_BUTTON_RIGHT:
                _mouse_ads = false
        elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            # uncaptured clicks (menus / click-to-capture) never fire
            if mb.button_index == MOUSE_BUTTON_LEFT:
                _mouse_fire = true
            elif mb.button_index == MOUSE_BUTTON_RIGHT:
                _mouse_ads = true

func mouse_fire_held() -> bool:
    return _mouse_fire and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

func mouse_ads_held() -> bool:
    return _mouse_ads and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

func _queue_until(block_end: float) -> float:
    var now := Time.get_ticks_msec() / 1000.0
    if block_end - now > INPUT_BUFFER_MAX_QUEUE:
        return now + INPUT_BUFFER  # too early: plain buffer, then drop
    return maxf(now + INPUT_BUFFER, block_end + 0.10)

func clear_input_buffer() -> void:
    _buf_reload_until = 0.0
    _buf_fire_until = 0.0
    _buf_ads_until = 0.0
    _buf_jump_until = 0.0
    _buf_slide_until = 0.0
    _buf_vault_action = ""
    touch_jump = false

## Press entry points (HUD buttons / tests). Keyboard + touch-hold
## edges are polled in _poll_buffered_presses().
func press_jump() -> void:
    # slide jump-cancel gets a longer buffer: the press must survive
    # until the next grounded physics frame, not expire mid-slide.
    # Mid-vault jump queues to just past the mantle end (vault lasts
    # 0.42-0.78 s, so a flat 0.25 s buffer always expired mid-vault).
    var now := Time.get_ticks_msec() / 1000.0
    if is_vaulting():
        _buf_jump_until = _queue_until(
            now + maxf(0.0, 1.0 - _vault_t) * _vault_dur)
    else:
        _buf_jump_until = now + (0.45 if sliding else INPUT_BUFFER)

## HUD slide button / tests: hold = longer slide (PUBG rule).
func press_slide() -> void:
    touch_slide = true
    if try_slide():
        return
    # v3.5 buffer: a slide press a beat early (airborne, mid-vault,
    # cooldown tail, still accelerating through 4.4 m/s) queues
    # instead of vanishing; a standing-still tap still does nothing.
    var now := Time.get_ticks_msec() / 1000.0
    var h_speed := Vector2(velocity.x, velocity.z).length()
    if h_speed >= 3.2 or is_vaulting() or now < _slide_cd_until:
        var block_end := _slide_cd_until
        if is_vaulting():
            block_end = maxf(block_end,
                now + maxf(0.0, 1.0 - _vault_t) * _vault_dur)
        _buf_slide_until = _queue_until(block_end)
        if not is_on_floor():
            _buf_slide_until = maxf(_buf_slide_until, now + 0.65)

func release_slide() -> void:
    touch_slide = false

## Crouch press (HUD button / keyboard): sprinting/running into it
## slides (PUBG TDM); otherwise toggles crouch as before. Hold
## state feeds slide extension.
func press_crouch() -> void:
    _crouch_held = true
    if sliding:
        return
    var h_speed := Vector2(velocity.x, velocity.z).length()
    if stance == "stand" and h_speed >= 4.4 and try_slide():
        return
    # v3.5: crouch pressed while airborne/vaulting/accelerating at
    # run speed means SLIDE on touchdown, not a mid-air crouch toggle
    # that kills the sprint and eats the slide.
    if stance == "stand" and h_speed >= 3.2 and (sprinting \
            or touch_sprint or not is_on_floor() or is_vaulting()):
        var now := Time.get_ticks_msec() / 1000.0
        var block_end := _slide_cd_until
        if is_vaulting():
            block_end = maxf(block_end,
                now + maxf(0.0, 1.0 - _vault_t) * _vault_dur)
        _buf_slide_until = _queue_until(block_end)
        if not is_on_floor():
            _buf_slide_until = maxf(_buf_slide_until, now + 0.65)
        return
    stance = "stand" if stance == "crouch" else "crouch"
    _apply_stance()

## Prone toggle (HUD button + keyboard share this): ends any slide
## first -- the old HUD path set stance directly and the slide kept
## driving a prone capsule at slide speed.
func press_prone() -> void:
    if is_vaulting():
        _buf_vault_action = "prone"
        return
    _end_slide(true)
    stance = "stand" if stance == "prone" else "prone"
    _apply_stance()

func release_crouch() -> void:
    _crouch_held = false

func press_reload() -> void:
    start_reload()  # buffers itself when blocked (see start_reload)

func _action_block_end(now: float) -> float:
    var block_end := maxf(_switch_until, _reload_until)
    if is_vaulting():
        block_end = maxf(block_end,
            now + maxf(0.0, 1.0 - _vault_t) * _vault_dur)
    return block_end

func press_fire() -> void:
    var now := Time.get_ticks_msec() / 1000.0
    var block_end := _action_block_end(now)
    if now < block_end or _shoot_cooldown > 0.0:
        _buf_fire_until = _queue_until(
            maxf(block_end, now + _shoot_cooldown))
    elif is_cooking():
        _buf_fire_until = now + INPUT_BUFFER

func press_ads() -> void:
    var now := Time.get_ticks_msec() / 1000.0
    var block_end := _action_block_end(now)
    if sliding:
        # ADS tap mid-slide (hold mode, released before slide end)
        # queues to the slide exit instead of dropping
        block_end = maxf(block_end, _slide_end_est(now))
    if now < block_end:
        _buf_ads_until = _queue_until(block_end)

## Estimated slide-exit time (hold extends min -> max duration).
func _slide_end_est(now: float) -> float:
    var held := _crouch_held or touch_slide \
        or (mode == "bot" and _bot_slide_held)
    var dur := SLIDE_MAX_TIME if held else SLIDE_MIN_TIME
    return now + maxf(0.0, dur - _slide_t)

## Edge-detect human presses every physics frame — including while
## vaulting, when _human_move does not run and presses used to vanish
## (touch_jump also used to latch forever until landing: an unbounded
## accidental buffer; now every jump press expires after 0.25 s).
func _poll_buffered_presses(now: float) -> void:
    if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
        _mouse_fire = false
        _mouse_ads = false
    if Input.is_action_just_pressed("reload"):
        start_reload()
    if Input.is_action_just_pressed("jump") or touch_jump:
        touch_jump = false
        press_jump()  # slide/vault-aware buffer length
    # v3.5 vault-window presses: _human_move does not run mid-vault,
    # so crouch/prone/weapon/grenade just-pressed edges used to expire
    # there. Capture them; execute on the first grounded frame.
    if is_vaulting():
        if Input.is_action_just_pressed("crouch"):
            _buf_vault_action = "crouch"
        elif Input.is_action_just_pressed("prone"):
            _buf_vault_action = "prone"
        elif Input.is_action_just_pressed("grenade"):
            _buf_vault_action = "grenade"
        else:
            for i in range(3):
                if Input.is_action_just_pressed("weapon_%d" % (i + 1)):
                    _buf_vault_action = "weapon_%d" % i
                    break
    elif _buf_vault_action != "":
        var act := _buf_vault_action
        _buf_vault_action = ""
        if act == "crouch":
            press_crouch()
        elif act == "prone":
            press_prone()
        elif act == "grenade":
            start_cook()
        elif act.begins_with("weapon_"):
            var wi := int(act.trim_prefix("weapon_"))
            switch_weapon(melee_id if wi == 2 else String(carried[wi]))
    # queued slide executes the frame it becomes legal
    if _buf_slide_until > 0.0:
        if now > _buf_slide_until or sliding:
            _buf_slide_until = 0.0
        elif is_on_floor() and not is_vaulting() and stance != "prone":
            if try_slide():
                _buf_slide_until = 0.0
    var fire_raw := mouse_fire_held() \
        or touch_fire
    if fire_raw and not _fire_input_was:
        press_fire()
    _fire_input_was = fire_raw
    var ads_raw := mouse_ads_held() \
        or touch_ads
    if ads_raw and not _ads_input_was:
        press_ads()
    _ads_input_was = ads_raw
    # queued reload executes as soon as the raise/reload window opens
    if _buf_reload_until > 0.0:
        if now > _buf_reload_until:
            _buf_reload_until = 0.0  # stale press: drop quietly
        elif now >= _switch_until and now >= _reload_until \
                and not is_vaulting() and not sliding:
            _buf_reload_until = 0.0
            if int(ammo[weapon_id]) < mag_size(weapon_id):
                start_reload()

var _gravity := 14.0
var _shoot_cooldown := 0.0
var _reload_until := 0.0
var _reload_started := 0.0
var _reload_ammo_left := -1  # rounds in gun when reload began
var _reload_weapon_id := ""  # gun being reloaded (v5.2 LAN sync)
var _reload_capacity := 0    # rounds after (mag + chamber bonus)
var _reload_prop: MeshInstance3D = null  # visible mag/shell in hand
var _reload_prop_kind := ""
var _burst_index := 0
var _last_shot_at := -99.0  # AUDIBLE shot stamp: minimap/compass gunfire
                            # dots poll this; suppressed shots never set it
var _last_trigger_at := -99.0  # every trigger pull (burst/anim logic)
var _attach_fx := {}  # cached Weapons.attachment_effects for weapon_id
var _match_attach := {}  # wid -> selection override (LMG pickup fitted set)
# LAN sync (v0.9.0): a guest's own choices, host-validated by match.gd.
# net_attach = wid -> {slot: option}; net_look_items = category -> item
# id (CharacterLook); net_token = hashed device/profile id (reconnect).
var net_attach := {}
var net_look_items := {}
var net_token := ""
var _model_inst: Node3D = null
var _look_variant := "woodland"
var _look_accent := Color(0.35, 0.4, 0.3)
var _bloom := 0.0
var _trigger_was_down := false
var _kick_visual := 0.0
var _bob_phase := 0.0
var _step_accum := 0.0
var _step_side := 1
var _ads_blend := 0.0
# v2.3 scoped sway + breath hold (human camera only; see _update_camera)
var _sway_t := 0.0
var _sway_pitch := 0.0
var _sway_yaw := 0.0
var _breath_left := Weapons.BREATH_HOLD_MAX
var _exhale_t := 0.0
var breath_frac := 1.0  # HUD scope overlay reads this
var holding_breath := false
var _peek_smooth := 0.0
var _kb_peek_active := false
var _equip_t := 0.0
# v1.0.0 merged held-gun LOD meshes, cached per weapon+attachment
# selection (merge is per-vertex GDScript; AK LOD0 alone is 82k tris,
# so it must happen once per selection, not per equip/switch).
static var _gun_mesh_cache := {}
static var _prewarmed_keys := {}  # cache keys built during loading (never evicted first)
# v1.1.0 LOD pop mitigation: manual state machine over body+gun LODs
# (visibility_range was a hard switch at exactly 7/16 m for every
# player). Hysteresis bands stop boundary flicker, a per-player
# jitter spreads squad switches over ~1.6 m, and switches crossfade
# via GeometryInstance transparency over LOD_FADE_TIME.
var _lod_state := -1  # body 0/1/2, -1 = not yet resolved
var _lod_from := -1
# v2.1.0: gun LOD bands split from body (4.8/13 m vs 7/16 m). The
# bear/AK LOD0 is ~80k tris - 10x every other gun - so a bot gun at
# 5 m must not pay LOD0; own TPP gun (~3.9 m cam distance, no jitter
# for the human) stays LOD0.
var _lod_gun_state := -1
var _lod_gun_from := -1
var _lod_gear_shadow: Array = []  # vest+pack merged gear (shadow toggle)
var _lod_fade_t := 1.0
var _lod_jitter := 0.0
var _lod_body: Array = []  # [LOD0, LOD1, LOD2] MeshInstance3D or null
var _lod_gun: Array = [[], [], []]  # per level: [MeshInstance3D]
var _lod_check_t := 0.0
var _flinch := 0.0
var _flash_until := 0.0
var _spotted_until := 0.0
var _land_dip := 0.0
var _land_dip_target := 0.0  # v1.7: dip attacks over ~60ms, no onset pop
# v1.7 death presentation: directional tip-over + gun drop + fade-out
# (match hides the body at 2.2s, respawn 2.5s, so the fade completes
# just before the hide instead of a pop)
var _death_t := -1.0  # >=0: seconds since death
var _death_tip := Vector3.ZERO  # model rotation target (x pitch, y twist, z roll)
var _gun_drop_from := Transform3D.IDENTITY
var _gun_drop_to := Transform3D.IDENTITY
var _death_fade_nodes: Array = []
# v1.7 stance transition: smoothed eye height (camera + FPP gun) so
# crouch/prone height changes glide instead of stepping with the capsule.
# v4.9: the capsule now glides on the same timing (see _apply_stance);
# _eye_virtual_h is the mode-independent eye (bots/remote have no camera)
# that eye_pos() reports, stepped at the same rates as the camera eye.
const EYE_RATE_DOWN := 2.4  # m/s, eye travel going down (crouch/prone)
const EYE_RATE_UP := 1.9    # m/s, rising is a touch slower
var _eye_h_smooth := 1.58
var _eye_virtual_h := 1.58
var _capsule_target_eye := 1.58
var _shake := 0.0
var _prev_vy := 0.0
var _was_on_floor := true
var _look_vel := Vector2.ZERO
var _prev_yaw := 0.0
var _cam_lag := Vector2.ZERO  # v2.5 flick-weight lens lag (rad)
# v3.1 PUBG-halves: left-half drag orbits the CAMERA only (free-look,
# body/aim yaw+pitch untouched); springs back on release, snaps back
# fast on fire/ADS so shots always leave along the aim.
var cam_orbit := Vector2.ZERO  # (yaw, pitch) rad, lens-only offset
var cam_orbit_held := false
var _prev_stance_anim := "stand"
var _prev_sliding_anim := false  # v5.0 slide-entry/exit anim blend
var _prev_yaw_lag := 0.0
var _prev_pitch_lag := 0.0
var _prev_pitch := 0.0
var _label_t := 0.0
var _label_alpha := -1.0  # Child BC nameplate modulate cache
var _label_team := -1
var _remote_prev_pos := Vector3.ZERO
var _remote_prev_valid := false  # v5.1: spawn/respawn teleport != speed
var _remote_speed := 0.0
var _skel: Skeleton3D
var _bone_rh := -1
var _bone_lh := -1
var _ik: SkeletonIK3D  # legacy, always null (v1.5 analytic IK instead)
var _ik_target: Node3D
var _ik_amount := 0.0
var _fore_dist := 0.25
# v5.7 PUBG carry pose (stand low-ready / run chest-carry / sprint
# lowered): mocap hand line alone pointed the muzzle -36 deg down-
# left standing, -29 deg running (measured dev_v57). Carry dir/grip
# targets below blend in while standing with a two-hand gun and not
# ADS/fire/reload/throw; right hand IK-plants on the grip point.
var _carry_w := 0.0        # smoothed carry-pose weight
var _carry_hand_w := 0.0   # right-hand IK weight for this frame
var _carry_hand_local := Vector3(0.20, 1.33, -0.17)
var _wrist_r_w := 0.0  # v5.7 child H wrist-wrap weights (frame_pre_draw)
var _wrist_l_w := 0.0
var _throw_until := 0.0
var _hit_until := 0.0
var _land_until := 0.0
var _land_recover_until := 0.0  # v1.3 landing recovery: brief speed cap
# v1.4 vault/climb: scripted arc over <=1.25 m cover (vault) or onto
# <=1.45 m steps/crates (climb, e.g. 1.3 m crate -> 2.6 m container roof).
# No vault mocap clip exists: Jump/Land clips blend with a procedural
# forward pitch + gun-lower (see _animate). Position replicates over LAN
# like any movement, so remote puppets vault for free.
var _vault_t := -1.0  # >=0 while vaulting, 0..1 progress
var _vault_dur := 0.5
var _vault_from := Vector3.ZERO
var _vault_to := Vector3.ZERO
var _vault_edge_t := 0.5  # AW: ledge crossing fraction of arc
var _vault_top_y := 0.0
var _vault_kind := ""  # vault | climb
var vault_count := 0  # QA/debug counters
var climb_count := 0
var _bot_vault_probe_t := 0.0
# v1.5 hand-plant IK + auto/sideways vault: ledge point + travel dir are
# captured at vault start so both palms can plant on the top edge while
# the body passes over it (CharacterLook.vault_plant_points/weight).
var _vault_ledge := Vector3.ZERO
var _vault_dir := Vector3(0, 0, -1)
var _vault_sideways := false  # strafe vault: facing kept, one-hand plant
var _vault_side_sign := 1.0   # +1 obstacle on the right, -1 on the left
var _plant_l := Vector3.INF    # world palm targets (INF = no plant)
var _plant_r := Vector3.INF
var _plant_weight := 0.0       # envelope, applied in frame_pre_draw
var auto_vault_count := 0
var sideways_vault_count := 0
var _auto_vault_probe_t := 0.0
var _bot_hold_until := 0.0     # v1.5 roof sniper-spot dwell
# v1.4 grenade throw mode captured at release (aim may move in wind-up)
var _throw_underhand := false
var _pending_throw_dir := Vector3.ZERO
var _pending_throw_origin := Vector3.ZERO
var _sprint_lower := 0.0  # 0..1 sprint gun-lowered blend
var _equip_total := 0.30  # weapon-switch raise duration (Weapons.switch_time)
var _switch_until := 0.0  # cannot fire/ADS until the raise mostly finishes
var _loco := "idle"  # hysteresis state: idle|walk|run|sprint (no clip flicker)
# v3.4 body language: turn lean, stance-transition dip, slide leg pose
var _turn_lean := 0.0
var _prev_yaw_anim := 0.0
var _stance_trans_t := 9.0
var _slide_pose_w := 0.0
var _speed_scale_smooth := 1.0
var _life_rig: Node = null  # CharacterLook.LifeRig (idle life + cloth sway)
var _upper: Node = null  # CharacterLook.UpperBodyLayer (v0.7.0 reload/throw)
var foot_ik_enabled := true  # guarded foot IK toggle (also GS "foot_ik")
var _foot_ik := {}  # side -> {ik, target, bone, amount}
var _foot_ik_frame := 0  # Child Y: raycast alternate frames
var _grenade_held := false
var _crawl_accum := 0.0

var _model: Node3D
var _anim: AnimationPlayer
var _clips := {}
var _gun_mount: Node3D
var _gun_kick: Node3D
# v4.1 stow hang: non-equipped carried gun hangs on the back (primary)
# or belt slot (pistol), swaying with stride; swing envelope on switch.
var _stow_mount: Node3D
var _stow_id := ""
var _stow_swing := 0.0
var _muzzle: Node3D
var _muzzle_flash: MeshInstance3D
var _flash_t := 0.0
var _cam_rig: Node3D
var _spring: SpringArm3D
var _cam_offset: Node3D  # AY: shoulder offset holder (spring child)
var _camera: Camera3D
var _col_shape: CollisionShape3D
var _capsule: CapsuleShape3D
var _label: Label3D
var _disc: MeshInstance3D
var _shield: MeshInstance3D
var _flash_mats: Array[StandardMaterial3D] = []

# bot state
var _bot_route: Array = []
var _bot_route_idx := 0
var _bot_target: Player = null
var _bot_seen_at := -99.0
var _bot_target_lost_at := -99.0  # Child AG: reaction-grace clock
var _bot_first_shot_pending := false  # v1.9 reaction-time sample armed
var _bot_perceive_t := 0.0
var _bot_strafe := 1.0
var _bot_strafe_t := 0.0
var _bot_burst_left := 0
var _bot_pause_until := 0.0
var _bot_skill := 1.0
var _bot_stuck_t := 0.0
var _bot_cover_until := 0.0
var _bot_grenade_cd := 0.0
var _bot_grenade_poll_t := 0.0  # Child AS: grouped-check throttle
var _bot_heal_cd := 0.0       # v1.9 next med attempt time
var _bot_retreat_until := 0.0  # v1.9 low-HP fall-back window
var _bot_retreat_cd_until := 0.0  # v4.4 no re-retreat if heal impossible
var _bot_stuck_jumped := false  # v4.4 one jump per stuck episode
# Child AO stuck investigation (seed58 target10: 6 stuck, sab warehouse
# door par): per-frame moved-check body-deadlock oscillation ko miss
# karta tha (separation push = "movement", net zero). Anchor progress
# check + yield-backoff + escalation ab asal recovery hai.
var _bot_anchor_pos := Vector3.INF  # progress anchor (net displacement)
var _bot_anchor_t := 0.0
var _bot_anchor_goal_d := -1.0  # AW: goal dist at anchor (progress)
var _bot_stuck_eps := 0              # episodes in the current cluster
var _bot_stuck_ep_at := -99.0
var _bot_yield_until := 0.0          # backing out of a doorway/blocker
var _bot_yield_dir := Vector3.ZERO
var _bot_at_cover := false           # set per-frame in _bot_move
var bot_lane := 1  # 0 top / 1 mid / 2 bottom; match balances lanes per team
var bot_role := "rusher"  # rusher | support | anchor | sniper
var _bot_cover_pos := Vector3.INF  # chosen cover point (INF = none)
var _bot_peek_until := 0.0  # peek-out shooting window while at cover
var _bot_hide_until := 0.0  # tucked-in window between peeks
var _bot_last_known := Vector3.INF  # last seen enemy position (grenades)
var _bot_last_known_at := -99.0
var _bot_shots_at_spot := 0  # sniper relocates after a few shots
# v1.2 bot feel: per-bot personality + trick moves (juke / jump-peek /
# crouch-drop / wide swing / back-step) so gunfights stop reading as
# metronome strafing. Seeded once in bot_init_route from the name.
var _bot_tempo := 1.0       # strafe flip rate multiplier
var _bot_jumpiness := 0.14  # jump chance on a strafe flip
var _bot_peek_side := 1.0   # preferred peek side at cover
var _bot_trick := ""        # active trick move, "" = plain strafe
var _bot_trick_until := 0.0
var _bot_trick_cd := 0.0
var _bot_slide_held := true   # v3.5 per-slide hold variety (min/max length)
var _bot_slide_cd_until := 0.0
var _bot_want_cover_now := false  # set per-frame for the slide trigger
var _bot_cover_dist := 999.0
var trick_count := 0        # QA/debug: tricks performed this match
var _cook_started_at := -1.0  # >=0 while a frag is cooking in hand

const MODEL_YAW := PI  # glb faces +Z; rotate to face -Z (verified by screenshot)
const TEAM_COLORS := [Color(0.35, 0.55, 0.85), Color(0.85, 0.42, 0.32)]
const TEAM_NAMES := ["BLUE", "RED"]
# Built-in weapon props baked into soldier.glb — hidden; we mount our own gun.
const BAKED_WEAPONS := ["AK", "GrenadeLauncher", "Knife_1", "Knife_2", "Pistol",
    "Revolver", "Revolver_Small", "RocketLauncher", "ShortCannon", "Shotgun",
    "Shovel", "SMG", "Sniper", "Sniper_2"]

func setup(p_team: int, p_name: String, p_mode: String, p_peer: int, p_match: Node) -> void:
    team = p_team
    pname = p_name
    mode = p_mode
    peer_id = p_peer
    match_ref = p_match
    if mode == "human":
        var gitem := GS.grenade_equipped()
        grenade_type = String(gitem.get("gtype", "frag"))
        grenade_finish = String(gitem.get("finish", "factory"))
    for id in Weapons.DATA:
        # ext-mag attachment included; LMG starts empty until picked up
        # at centre (full spawn ammo also tripped hud auto-equip)
        ammo[id] = 0 if id == "buzzsaw" else mag_size(id)

func _ready() -> void:
    collision_layer = 2
    collision_mask = 1 | 2  # world (1) + other players (2): bodies are solid
    # Collision solidity (v0.5.0): tight margin so walls stop the capsule
    # before the model visibly sinks in, generous snap so sprinting down
    # crate/container steps stays grounded instead of launching/floating,
    # enough slides to glide along corners instead of sticking in them.
    safe_margin = 0.04
    floor_snap_length = 0.35
    floor_max_angle = deg_to_rad(50.0)
    floor_block_on_wall = true
    slide_on_ceiling = true
    max_slides = 6
    _capsule = CapsuleShape3D.new()
    _capsule.radius = 0.35
    _capsule.height = 1.8
    _col_shape = CollisionShape3D.new()
    _col_shape.shape = _capsule
    _col_shape.position.y = 0.9
    add_child(_col_shape)

    _model = Node3D.new()
    add_child(_model)
    _char_id = CharacterLook.spawn_character(self)
    var packed = load(CharacterLook.model_path(_char_id))
    if packed:
        var inst: Node3D = packed.instantiate()
        inst.rotation.y = MODEL_YAW
        inst.scale = Vector3.ONE * CharacterLook.model_scale(_char_id)  # child AU sab chars 1.80m barabar
        _model.add_child(inst)
        _prepare_model(inst)
    else:
        var mi := MeshInstance3D.new()
        var cap := CapsuleMesh.new()
        cap.radius = 0.35
        cap.height = 1.8
        cap.material = MapBuilder._mat(TEAM_COLORS[team])
        mi.mesh = cap
        mi.position.y = 0.9
        _model.add_child(mi)

    # team disc + spawn shield + nameplate
    _disc = MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = 0.45
    cyl.bottom_radius = 0.45
    cyl.height = 0.04
    var disc_mat := StandardMaterial3D.new()
    disc_mat.albedo_color = Color(TEAM_COLORS[team], 0.85)
    disc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    disc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    cyl.material = disc_mat
    _disc.mesh = cyl
    _disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _disc.position.y = 0.03
    add_child(_disc)

    _shield = MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.85
    sphere.height = 1.9
    sphere.radial_segments = 14  # v2.1: translucent bubble, 768->~340 tris
    sphere.rings = 9
    var shield_mat := StandardMaterial3D.new()
    shield_mat.albedo_color = Color(TEAM_COLORS[team].lightened(0.35), 0.16)
    shield_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    shield_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    shield_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    sphere.material = shield_mat
    _shield.mesh = sphere
    _shield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _shield.position.y = 0.95
    _shield.visible = false
    add_child(_shield)

    _label = Label3D.new()
    _label.text = pname
    # v4.7: PUBG-small teammate marker (was 56x0.0038 two-line, ~55px
    # tall at spawn distance and wider than the soldier). One line,
    # ~0.10 m glyph height; team list already carries exact HP bars.
    _label.font_size = 42
    _label.pixel_size = 0.0024
    _label.modulate = TEAM_COLORS[team].lightened(0.45)
    _label.outline_size = 8
    _label.outline_modulate = Color(0, 0, 0, 0.85)
    _label.position.y = 2.04
    _label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    _label.no_depth_test = true
    add_child(_label)
    if mode == "human":
        _label.visible = false
        _disc.visible = false

    _gun_mount = Node3D.new()
    _gun_mount.position = Vector3(0.28, 1.30, -0.22)
    add_child(_gun_mount)
    _gun_kick = Node3D.new()
    _gun_mount.add_child(_gun_kick)
    _stow_mount = Node3D.new()
    _stow_mount.name = "StowHang"
    add_child(_stow_mount)
    _muzzle = Node3D.new()
    _gun_kick.add_child(_muzzle)
    _muzzle_flash = MeshInstance3D.new()
    var flash_mesh := SphereMesh.new()
    flash_mesh.radius = 0.09
    flash_mesh.height = 0.18
    var flash_mat := StandardMaterial3D.new()
    flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    flash_mat.albedo_color = Color(1.0, 0.72, 0.25, 0.9)
    flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    flash_mesh.material = flash_mat
    _muzzle_flash.mesh = flash_mesh
    _muzzle_flash.scale = Vector3(1.0, 1.0, 2.2)
    _muzzle_flash.visible = false
    _muzzle.add_child(_muzzle_flash)
    _equip_model()
    _build_slide_dust()
    _build_reload_prop()

    if mode == "human":
        _cam_rig = Node3D.new()
        _cam_rig.position.y = 1.58  # v2.5 PUBG TPP: lens at head height
        add_child(_cam_rig)
        _spring = SpringArm3D.new()
        _spring.spring_length = 2.85  # v2.5 was 3.6 (character too small)
        _spring.margin = 0.38  # v1.1: was 0.25, camera grazed walls/body
        _spring.collision_mask = 1
        _cam_rig.add_child(_spring)
        # AY (Omer 12 Dec point 5): crosshair apnay character par tha.
        # Root cause (dev harness se measured, lateral=0.000):
        # SpringArm3D har physics frame apnay DIRECT child ki poori
        # local position (0,0,hit_len) se overwrite karta hai, is liye
        # camera par rakha x=0.62 shoulder offset (aur y bob/shake)
        # kabhi apply hi nahi hota tha -- character screen centre
        # par, crosshair usi par. Fix: spring -> anchor (spring sirf
        # isay move karta hai) -> offset node (x shoulder, spring ki
        # direct child NAHI is liye mehfooz) -> camera. Character ab
        # centre se left, crosshair (screen centre) shot ray par --
        # try_shoot origin/dir camera se hi leta hai, is liye jahan
        # nishana hai goliyan wahi lagti hain (hip + ADS dono).
        var cam_anchor := Node3D.new()
        _spring.add_child(cam_anchor)
        _cam_offset = Node3D.new()
        _cam_offset.position.x = 0.62  # right-shoulder offset
        cam_anchor.add_child(_cam_offset)
        _camera = Camera3D.new()
        _camera.near = 0.10  # v1.1: default 0.05 sliced into the backpack
        _camera.fov = 72.0
        _cam_offset.add_child(_camera)
        _camera.current = true

func _prepare_model(inst: Node3D) -> void:
    CharacterLook.ensure_shared_anims(inst)  # v4.2 char6-9 shared clips
    _anim = _find_anim(inst)
    if _anim:
        for clip in _anim.get_animation_list():
            _clips[clip] = clip
            var a := _anim.get_animation(clip)
            if clip in ["Death", "HitReact", "Jump", "Jump_Land",
                    "death", "hit", "jump_start", "jump_land", "reload", "throw"]:
                a.loop_mode = Animation.LOOP_NONE
            else:
                a.loop_mode = Animation.LOOP_LINEAR
        # realistic soldier clip aliases (50-clip Mixamo set)
        var alias := {"Idle": "ready_idle", "Idle_Shoot": "aim_idle",
            "Walk": "ready_walk", "Walk_Shoot": "aim_walk",
            "Run_Gun": "ready_run", "Run_Shoot": "aim_run",
            "Death": "death", "Duck": "crouch_idle", "Jump": "jump_start",
            "Jump_Idle": "jump_loop", "Jump_Land": "jump_land",
            "HitReact": "hit", "CrouchIdle": "ready_crouch_idle",
            "CrouchWalk": "ready_crouch_walk", "CrouchAimIdle": "aim_crouch_idle",
            "CrouchAimWalk": "aim_crouch_walk", "ProneIdle": "prone_idle",
            "ProneCrawl": "prone_crawl", "Reload": "reload", "Throw": "throw",
            "Sprint": "ready_sprint", "AimSprint": "aim_sprint",
            "Land": "jump_land",
            # v3.1 directional mocap (was in the GLB, never wired):
            # strafe/backpedal legs must travel the way the body moves
            "StrafeL": "mocap_walk_L_0_7455", "StrafeR": "mocap_walk_R_0_7148",
            "BackWalk": "mocap_walk_B_0_7285", "BackJog": "mocap_jog_B_1_3664",
            "CrouchStrafeL": "mocap_crouch_L_0_6225",
            "CrouchStrafeR": "mocap_crouch_R_0_6382",
            "CrouchBack": "mocap_crouch_B_0_5448"}
        for k in alias:
            if _anim.has_animation(alias[k]):
                _clips[k] = alias[k]
    # hide baked-in weapons; realistic camo uniform (team colour only as
    # a muted accent on pads/band so soldiers read military, not cartoon)
    var variant: String = CharacterLook.TEAM_VARIANT[team]
    var accent: Color = CharacterLook.TEAM_ACCENT[team]
    _model_inst = inst
    _look_variant = variant
    _look_accent = accent
    _flash_mats.clear()
    _flash_applied = -1.0  # Child BC: naye mats par energy dobara lage
    for m in CharacterLook.apply(inst, variant, accent):
        _flash_mats.append(m)
    _life_rig = inst.get_meta("life_rig", null)
    var stack: Array = [inst]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is BoneAttachment3D and String(n.name) in BAKED_WEAPONS:
            (n as Node3D).visible = false
            continue
        if n is Skeleton3D:
            _skel = n
        for c in n.get_children():
            stack.append(c)
    if _skel:
        _bone_rh = _skel.find_bone("mixamorig_RightHand")
        _bone_lh = _skel.find_bone("mixamorig_LeftHand")
        if _skel.find_bone("mixamorig_LeftArm") >= 0 and _bone_lh >= 0:
            _ik_target = Node3D.new()
            _ik_target.name = "ForeGripTarget"
            add_child(_ik_target)
            # v1.5: analytic two-bone IK (CharacterLook.solve_arm_ik)
            # applied in frame_pre_draw, after the clip poses the frame;
            # SkeletonIK3D never applied on this scaled rig (probe-verified)
            if not RenderingServer.frame_pre_draw.is_connected(_apply_hand_ik):
                RenderingServer.frame_pre_draw.connect(_apply_hand_ik)
        _lod_collect_body()
        # v0.7.0 upper-body layer: reload/throw over crouch/prone/move
        if _anim:
            _upper = CharacterLook.UpperBodyLayer.new()
            _upper.name = "UpperBodyLayer"
            add_child(_upper)
            _upper.setup(_skel, _anim)
        _setup_foot_ik()

func _find_anim(n: Node) -> AnimationPlayer:
    if n is AnimationPlayer:
        return n
    for c in n.get_children():
        var r := _find_anim(c)
        if r:
            return r
    return null

# ---------------- attachments (v0.8.0 in-match) ----------------
## Equipped selection for a gun: match override (picked-up LMG fitted
## set) wins; the local human reads its own armory profile; a LAN
## remote uses the selection its owner synced (net_attach, validated
## by the host) so host damage/range/sound use the GUEST's choices —
## never the host's profile. Bots run the fitted-optic default.
func attach_selection(wid: String) -> Dictionary:
    if _match_attach.has(wid):
        return Weapons.sanitize_selection(wid,
            _match_attach[wid] as Dictionary)
    if mode == "human":
        var sel := {}
        for slot in ["scope", "grip", "mag", "muzzle", "stock", "laser"]:
            sel[slot] = GS.get_attachment(wid, slot)
        return sel
    if net_attach.has(wid):
        return Weapons.sanitize_selection(wid,
            net_attach[wid] as Dictionary)
    return {}

## Apply a LAN guest's synced attachment selections (already sanitized
## by match.gd) and rebuild the held gun so meshes match too.
func set_net_attachments(attach: Dictionary) -> void:
    net_attach = attach.duplicate(true)
    refresh_attachments()

## Apply a LAN guest's synced look items; re-runs CharacterLook.apply
## on the existing model (gear holders/LifeRig are replaced cleanly).
func set_net_look(items: Dictionary) -> void:
    net_look_items = CharacterLook.sanitize_look_items(items)
    if _model_inst and is_inside_tree():
        _flash_mats.clear()
        _flash_applied = -1.0  # Child BC: naye mats par energy dobara
        for m in CharacterLook.apply(_model_inst, _look_variant,
                _look_accent, Color(0, 0, 0, 0), false,
                CharacterLook.look_from_items(net_look_items)):
            _flash_mats.append(m)
        _life_rig = _model_inst.get_meta("life_rig", null)
        _lod_collect_body()

func set_pname(p_name: String) -> void:
    pname = p_name
    if _label:
        _label.text = pname

func attach_fx(wid := "") -> Dictionary:
    if wid == "" or wid == weapon_id:
        if _attach_fx.is_empty():
            _attach_fx = Weapons.attachment_effects(weapon_id,
                attach_selection(weapon_id))
        return _attach_fx
    return Weapons.attachment_effects(wid, attach_selection(wid))

func mag_size(wid: String) -> int:
    return Weapons.mag_size(wid, attach_selection(wid))

## Match-local attachment override (e.g. LMG pickup with
## auto_equip_attachments on). Does not rewrite the armory profile.
func set_match_attachments(wid: String, sel: Dictionary) -> void:
    _match_attach[wid] = sel.duplicate()
    if wid == weapon_id:
        refresh_attachments()

## Scope lagana/hatana (v2.5.0): equip an optic option on the CURRENT
## gun from the in-match bag. Persists to the armory profile (GS) so
## lobby and match agree; a match-local override (centre LMG) is
## updated in place instead. Zoom/sens/mesh all follow via
## Weapons.attachment_effects + refresh_attachments.
func set_scope_option(option: String) -> void:
    if option not in Weapons.scope_options(weapon_id):
        return
    if _match_attach.has(weapon_id):
        var sel: Dictionary = (_match_attach[weapon_id] as Dictionary).duplicate()
        sel["scope"] = option
        _match_attach[weapon_id] = sel
    elif mode == "human":
        GS.set_attachment(weapon_id, "scope", option)
    else:
        var sel2 := attach_selection(weapon_id)
        sel2["scope"] = option
        _match_attach[weapon_id] = sel2
    refresh_attachments()
    if mode == "human" and match_ref and match_ref.has_method("on_hud_weapon"):
        match_ref.on_hud_weapon()

func current_scope_option() -> String:
    return String(attach_selection(weapon_id).get("scope", "none"))

## Re-read the profile selection and rebuild the gun (meshes + fx).
func refresh_attachments() -> void:
    _attach_fx = Weapons.attachment_effects(weapon_id,
        attach_selection(weapon_id))
    if _gun_kick:
        _equip_model()

## Toggle the fitted attach_* meshes to match the selection; a swapped
## optic that is not fitted spawns its standalone GLB at the fitted
## optic's mount (metre-scale model, scaled into gun-model units).
static func _apply_attachment_meshes(inst: Node3D, data: Dictionary,
        wid: String, sel: Dictionary) -> void:
    var fx := Weapons.attachment_effects(wid, sel)
    var fitted_optic := ""
    var fitted_optic_node: Node3D = null
    for a in Weapons.attachments(wid):
        if String(a.get("slot", "")) == "optic":
            fitted_optic = String(a.get("type", ""))
            if String(a.get("mesh", "")) != "":
                fitted_optic_node = inst.find_child(
                    String(a["mesh"]), true, false) as Node3D
    var desired_optic := String(fx.get("optic_type", ""))
    if desired_optic == "":
        desired_optic = fitted_optic
    for a in Weapons.attachments(wid):
        var mesh_name := String(a.get("mesh", ""))
        if mesh_name == "":
            continue  # fitted_in_body (longshot 8x): cannot toggle
        var node := inst.find_child(mesh_name, true, false) as Node3D
        if node == null:
            continue
        var show := false
        match String(a.get("slot", "")):
            "optic":
                show = String(a.get("type", "")) == desired_optic \
                    and String(sel.get("scope", "")) != "holo"
            "muzzle":
                # child AJ: compensator/brake/flash-hider ka apna mesh
                # hai (neeche overlay) -- suppressor mesh sirf asal
                # suppressor / choke par dikhe, har muzzle par nahi
                show = String(sel.get("muzzle", "none")) in ["suppressor",
                    "choke"]
            "mag":
                show = String(sel.get("mag", "standard")) in ["extended",
                    "ext_mag", "ext_quickdraw"] \
                    or String(sel.get("stock", "none")) == "bullet_loops"
            "grip":
                show = String(sel.get("grip", "none")) in ["vertical",
                    "foregrip"]
            "laser":
                show = bool(fx.get("laser", false))
        node.visible = show
    _aj_attachment_detail(inst, data, wid, sel)
    if desired_optic != "" and desired_optic != "none" and desired_optic != fitted_optic \
            and String(sel.get("scope", "")) != "holo":
        var packed = load("res://assets/models_v07/attach_"
            + desired_optic + ".glb")
        if packed:
            var scope_inst: Node3D = packed.instantiate()
            scope_inst.name = "attach_" + desired_optic + "_swap"
            var view_scale := float(data["view_scale"])
            scope_inst.scale = Vector3.ONE / view_scale
            if fitted_optic_node:
                # mount origin (rail) sits a little below the fitted
                # optic's mesh centre
                var rel: Transform3D = inst.global_transform.affine_inverse() \
                    * fitted_optic_node.global_transform
                scope_inst.position = rel.origin \
                    - Vector3(0.0, 0.035 / view_scale, 0.0)
            else:
                var ab := _model_aabb(inst)
                scope_inst.position = ab.position + Vector3(
                    ab.size.x * 0.45, ab.size.y * 0.88, ab.size.z * 0.5)
            inst.add_child(scope_inst)


## Child AJ distinct attachment detail: har type ka apna pehchan-wala
## mesh (pehle compensator bhi suppressor dikhta tha, angled grip bhi
## vertical, stock ka koi mesh hi nahi tha). Overlay parts fitted
## attach_* node ke AABB se anchor hote hain (gun local: +x muzzle,
## +y up), naam attach_aj_* taake LOD merge/LOD2-drop rules lagein,
## material naam Gun* taake weapon skin roles sahi map hon.
static func _aj_mat(mat_name: String, color: Color, rough := 0.55,
        metal := 0.55) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.resource_name = mat_name
    m.albedo_color = color
    m.roughness = rough
    m.metallic = metal
    return m

static func _aj_part(inst: Node3D, part_name: String, mesh: Mesh,
        pos: Vector3, mat: Material, rot := Vector3.ZERO) -> void:
    var mi := MeshInstance3D.new()
    mi.name = part_name
    mi.mesh = mesh
    mi.position = pos
    mi.rotation = rot
    mi.material_override = mat
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    inst.add_child(mi)

static func _aj_box(size: Vector3) -> BoxMesh:
    var m := BoxMesh.new()
    m.size = size
    return m

static func _aj_cyl_x(r: float, length: float, seg := 18) -> CylinderMesh:
    var m := CylinderMesh.new()
    m.top_radius = r
    m.bottom_radius = r
    m.height = length
    m.radial_segments = seg
    return m

## CI attachment detail helpers: side torx screw (axis Z) + knurl
## ticks X-axis ring par. Sab parts attach_aj_* naam (LOD rules same),
## anchor/extents puranay — fit retain, sirf detailing barhti hai.
static func _aj_screw(inst: Node3D, pos: Vector3, mat: Material,
        r := 0.0032) -> void:
    _aj_part(inst, "attach_aj_screw", _aj_cyl_x(r, 0.003, 12), pos, mat,
        Vector3(PI / 2.0, 0, 0))
    _aj_part(inst, "attach_aj_screw_slot",
        _aj_box(Vector3(r * 1.5, 0.0012, 0.004)), pos, mat)

static func _aj_knurl_x(inst: Node3D, cx: float, cy: float, cz: float,
        r: float, mat: Material, n := 12, w := 0.006) -> void:
    for i in range(n):
        var a := float(i) * TAU / float(n)
        _aj_part(inst, "attach_aj_knurl",
            _aj_box(Vector3(w, 0.0028, 0.0028)),
            Vector3(cx, cy + sin(a) * r, cz + cos(a) * r), mat,
            Vector3(a, 0, 0))

## Fitted attach node ka AABB gun-instance local space mein.
static func _aj_anchor(inst: Node3D, mesh_name: String) -> AABB:
    var node := inst.find_child(mesh_name, true, false) as Node3D
    if node == null:
        return AABB()
    var xf := Transform3D.IDENTITY
    var chain: Array = []
    var n: Node = node
    while n != null and n != inst:
        chain.append(n)
        n = n.get_parent()
    chain.reverse()
    for c in chain:
        if c is Node3D:
            xf = xf * (c as Node3D).transform
    if node is MeshInstance3D and (node as MeshInstance3D).mesh:
        return xf * (node as MeshInstance3D).get_aabb()
    return AABB(xf.origin, Vector3.ZERO)

static func _aj_attachment_detail(inst: Node3D, data: Dictionary,
        wid: String, sel: Dictionary) -> void:
    var dark := _aj_mat("GunMetalDark", Color(0.10, 0.105, 0.11), 0.48, 0.72)
    var mid := _aj_mat("GunMetalMid", Color(0.24, 0.25, 0.26), 0.42, 0.78)
    var poly := _aj_mat("GunPolymer", Color(0.13, 0.13, 0.135), 0.78, 0.08)
    var rubber := _aj_mat("GunRubber", Color(0.05, 0.05, 0.055), 0.92, 0.0)
    var brass := _aj_mat("GunBrass", Color(0.72, 0.52, 0.20), 0.35, 0.85)
    var shell_red := _aj_mat("GunShellRed", Color(0.62, 0.10, 0.08), 0.55, 0.1)
    var lens := _aj_mat("GunLensDark", Color(0.10, 0.28, 0.34), 0.12, 0.4)
    var gun_ab := _model_aabb(inst)
    var cz := gun_ab.get_center().z
    var kind := String(data.get("kind", "AR"))
    # child AN: baqi guns verify -- purana generic anchor pistol/wasp par
    # oversize, sniper/shotgun par stock riser hawa mein, angled grip
    # handguard se alag float, curved mag par plate slab banta tha.
    # Ab size gun lambai se scale, anchor fore/grip fractions se (data
    # mein pehle se measured hain), fitted node ho to wahi jeet-ta hai.
    var s := clampf(gun_ab.size.x / 0.95, 0.68, 1.05)
    var fore_frac := float(data.get("fore_frac", 0.62))
    var grip_frac := float(data.get("grip_frac", 0.30))
    var grip_y := float(data.get("grip_y_frac", 0.50))
    var fore_x := gun_ab.position.x + gun_ab.size.x * fore_frac
    var fore_top := gun_ab.position.y + gun_ab.size.y \
        * clampf(grip_y + 0.07, 0.42, 0.62)
    # ---- muzzle types (anchor = fitted suppressor/choke AABB) ----
    var muzzle := String(sel.get("muzzle", "none"))
    if muzzle in ["compensator", "muzzle_brake", "flash_hider", "choke"]:
        var ab := _aj_anchor(inst, "attach_suppressor")
        if ab.size.x <= 0.0:
            ab = _aj_anchor(inst, "attach_choke")
        var tip_x := ab.position.x if ab.size.x > 0.0 \
            else gun_ab.position.x + gun_ab.size.x - 0.02
        var cy := ab.get_center().y if ab.size.x > 0.0 \
            else gun_ab.position.y + gun_ab.size.y * 0.62
        if muzzle == "compensator":
            _aj_part(inst, "attach_aj_comp", _aj_cyl_x(0.019 * s, 0.052 * s),
                Vector3(tip_x + 0.018 * s, cy, cz), dark,
                Vector3(0, 0, PI / 2.0))
            _aj_part(inst, "attach_aj_comp_ring", _aj_cyl_x(0.021 * s, 0.009),
                Vector3(tip_x - 0.003, cy, cz), mid,
                Vector3(0, 0, PI / 2.0))
            for i in range(3):
                _aj_part(inst, "attach_aj_comp_slot",
                    _aj_box(Vector3(0.008, 0.010, 0.026 * s)),
                    Vector3(tip_x + 0.005 + i * 0.013 * s,
                        cy + 0.016 * s, cz), rubber)
            _aj_part(inst, "attach_aj_comp_bore", _aj_cyl_x(0.006, 0.004),
                Vector3(tip_x + 0.045 * s, cy, cz), rubber,
                Vector3(0, 0, PI / 2.0))
            _aj_knurl_x(inst, tip_x - 0.003, cy, cz, 0.0215 * s, dark, 14, 0.007)
            for i in range(3):
                for side in [-1.0, 1.0]:
                    _aj_part(inst, "attach_aj_comp_sideport",
                        _aj_box(Vector3(0.008, 0.014 * s, 0.004)),
                        Vector3(tip_x + 0.005 + i * 0.013 * s, cy,
                            cz + side * 0.0185 * s), rubber)
            _aj_part(inst, "attach_aj_comp_frontring",
                _aj_cyl_x(0.020 * s, 0.005), Vector3(tip_x + 0.042 * s, cy, cz),
                mid, Vector3(0, 0, PI / 2.0))
        elif muzzle == "muzzle_brake":
            _aj_part(inst, "attach_aj_brake",
                _aj_box(Vector3(0.060 * s, 0.038 * s, 0.038 * s)),
                Vector3(tip_x + 0.023 * s, cy, cz), dark)
            for i in range(2):
                for side in [-1.0, 1.0]:
                    _aj_part(inst, "attach_aj_brake_port",
                        _aj_box(Vector3(0.014, 0.022 * s, 0.006)),
                        Vector3(tip_x + 0.010 + i * 0.025 * s, cy,
                            cz + side * 0.019 * s), rubber)
            _aj_part(inst, "attach_aj_brake_bore", _aj_cyl_x(0.007, 0.004),
                Vector3(tip_x + 0.054 * s, cy, cz), rubber,
                Vector3(0, 0, PI / 2.0))
            for i in range(3):
                _aj_part(inst, "attach_aj_brake_topport",
                    _aj_box(Vector3(0.010, 0.005, 0.020 * s)),
                    Vector3(tip_x + 0.008 + i * 0.018 * s,
                        cy + 0.019 * s, cz), rubber)
            _aj_knurl_x(inst, tip_x - 0.002, cy, cz, 0.020 * s, mid, 12, 0.006)
            _aj_screw(inst, Vector3(tip_x + 0.023 * s, cy - 0.010 * s,
                cz + 0.0195 * s), mid)
        elif muzzle == "choke":
            # fitted choke mesh ke tip par knurled ring (shotgun pehchan)
            var choke_tip := ab.position.x + ab.size.x if ab.size.x > 0.0 \
                else tip_x
            _aj_part(inst, "attach_aj_choke_ring",
                _aj_cyl_x(0.021 * s, 0.020),
                Vector3(choke_tip - 0.008, cy, cz), mid,
                Vector3(0, 0, PI / 2.0))
            for i in range(4):
                var ang := float(i) * PI / 2.0 + PI / 4.0
                _aj_part(inst, "attach_aj_choke_slot",
                    _aj_box(Vector3(0.012, 0.005, 0.005)),
                    Vector3(choke_tip - 0.008, cy + sin(ang) * 0.020 * s,
                        cz + cos(ang) * 0.020 * s), rubber)
            _aj_knurl_x(inst, choke_tip - 0.016, cy, cz, 0.0215 * s, dark, 14, 0.005)
        else:  # flash_hider: patla body + 4 prongs
            _aj_part(inst, "attach_aj_flash", _aj_cyl_x(0.014 * s, 0.036 * s),
                Vector3(tip_x + 0.012 * s, cy, cz), dark,
                Vector3(0, 0, PI / 2.0))
            for i in range(4):
                var ang := float(i) * PI / 2.0 + PI / 4.0
                _aj_part(inst, "attach_aj_flash_prong",
                    _aj_box(Vector3(0.026 * s, 0.005, 0.005)),
                    Vector3(tip_x + 0.042 * s, cy + sin(ang) * 0.011 * s,
                        cz + cos(ang) * 0.011 * s), dark)
            _aj_knurl_x(inst, tip_x - 0.002, cy, cz, 0.0155 * s, mid, 12, 0.006)
            _aj_part(inst, "attach_aj_flash_ring",
                _aj_cyl_x(0.0135 * s, 0.005),
                Vector3(tip_x + 0.028 * s, cy, cz), mid,
                Vector3(0, 0, PI / 2.0))
    # ---- grip types: mount block handguard se jodta hai (float band) --
    var grip := String(sel.get("grip", "none"))
    if grip in ["angled", "thumb", "half", "light"]:
        var gab := _aj_anchor(inst, "attach_foregrip")
        var gx := gab.get_center().x if gab.size.x > 0.0 else fore_x
        var gtop := gab.position.y + gab.size.y + 0.010 \
            if gab.size.y > 0.0 else fore_top
        _aj_part(inst, "attach_aj_grip_mount",
            _aj_box(Vector3(0.068 * s, 0.018, 0.034 * s)),
            Vector3(gx, gtop - 0.005, cz), dark)
        _aj_screw(inst, Vector3(gx - 0.020 * s, gtop - 0.005,
            cz + 0.0175 * s), mid)
        _aj_screw(inst, Vector3(gx + 0.020 * s, gtop - 0.005,
            cz + 0.0175 * s), mid)
        match grip:
            "angled":
                # slim wedge + front lip + 2 ribs (chunky boot khatam)
                _aj_part(inst, "attach_aj_grip_angled",
                    _aj_box(Vector3(0.070 * s, 0.023, 0.029 * s)),
                    Vector3(gx + 0.003, gtop - 0.024 * s, cz), poly,
                    Vector3(0, 0, -0.46))
                _aj_part(inst, "attach_aj_grip_angled_lip",
                    _aj_box(Vector3(0.013, 0.038 * s, 0.031 * s)),
                    Vector3(gx + 0.029 * s, gtop - 0.034 * s, cz), rubber,
                    Vector3(0, 0, -0.46))
                for i in range(4):
                    _aj_part(inst, "attach_aj_grip_angled_stipple",
                        _aj_box(Vector3(0.005, 0.004, 0.030 * s)),
                        Vector3(gx - 0.020 * s + i * 0.013 * s,
                            gtop - 0.016 - i * 0.006, cz), rubber,
                        Vector3(0, 0, -0.46))
                for i in range(2):
                    _aj_part(inst, "attach_aj_grip_angled_rib",
                        _aj_box(Vector3(0.008, 0.026, 0.031 * s)),
                        Vector3(gx - 0.012 * s + i * 0.016 * s,
                            gtop - 0.020 * s - i * 0.007, cz), rubber,
                        Vector3(0, 0, -0.46))
            "thumb":
                _aj_part(inst, "attach_aj_grip_thumb",
                    _aj_box(Vector3(0.029 * s, 0.047 * s, 0.029 * s)),
                    Vector3(gx, gtop - 0.033 * s, cz), poly,
                    Vector3(0, 0, 0.16))
                for i in range(3):
                    _aj_part(inst, "attach_aj_grip_thumb_rib",
                        _aj_box(Vector3(0.031 * s, 0.005, 0.031 * s)),
                        Vector3(gx - i * 0.002, gtop - 0.024 - i * 0.011 * s,
                            cz), rubber, Vector3(0, 0, 0.16))
                for side in [-1.0, 1.0]:
                    _aj_part(inst, "attach_aj_grip_thumb_rest",
                        _aj_box(Vector3(0.058 * s, 0.011, 0.007)),
                        Vector3(gx - 0.004, gtop - 0.016,
                            cz + side * 0.021 * s), rubber,
                        Vector3(0, 0, 0.20))
            "half":
                _aj_part(inst, "attach_aj_grip_half",
                    _aj_box(Vector3(0.035 * s, 0.045 * s, 0.031 * s)),
                    Vector3(gx, gtop - 0.031 * s, cz), poly,
                    Vector3(0, 0, 0.10))
                _aj_part(inst, "attach_aj_grip_half_cap",
                    _aj_box(Vector3(0.038 * s, 0.007, 0.033 * s)),
                    Vector3(gx - 0.003, gtop - 0.055 * s, cz), rubber,
                    Vector3(0, 0, 0.10))
                for i in range(3):
                    _aj_part(inst, "attach_aj_grip_half_rib",
                        _aj_box(Vector3(0.038 * s, 0.006, 0.033 * s)),
                        Vector3(gx + 0.001 - i * 0.002,
                            gtop - 0.018 - i * 0.013 * s, cz), rubber)
            "light":
                _aj_part(inst, "attach_aj_grip_light",
                    _aj_box(Vector3(0.054 * s, 0.019, 0.025 * s)),
                    Vector3(gx, gtop - 0.021 * s, cz), poly,
                    Vector3(0, 0, -0.70))
                for i in range(3):
                    _aj_part(inst, "attach_aj_grip_light_rib",
                        _aj_box(Vector3(0.006, 0.021, 0.027 * s)),
                        Vector3(gx - 0.014 * s + i * 0.014 * s,
                            gtop - 0.014 - i * 0.009, cz), rubber,
                        Vector3(0, 0, -0.70))
                _aj_part(inst, "attach_aj_grip_light_cap",
                    _aj_box(Vector3(0.013, 0.033 * s, 0.027 * s)),
                    Vector3(gx + 0.021 * s, gtop - 0.033 * s, cz), rubber,
                    Vector3(0, 0, -0.70))
    # ---- mag: quickdraw tape + ranger plate + pull loop ----
    var mag := String(sel.get("mag", "standard"))
    if mag in ["quickdraw", "ext_quickdraw"]:
        var mab := _aj_anchor(inst, "attach_ext_mag")
        if mab.size.y > 0.0 and kind == "LMG":
            # ammo box par slab nahi: front tape band + pull handle
            _aj_part(inst, "attach_aj_mag_tape",
                _aj_box(Vector3(mab.size.x * 0.72, 0.024, mab.size.z + 0.010)),
                Vector3(mab.get_center().x, mab.position.y + 0.052,
                    mab.get_center().z), rubber)
            var handle := TorusMesh.new()
            handle.inner_radius = 0.020
            handle.outer_radius = 0.026
            handle.rings = 14
            handle.ring_segments = 6
            _aj_part(inst, "attach_aj_mag_loop", handle,
                Vector3(mab.get_center().x, mab.position.y + 0.018,
                    mab.get_center().z), poly, Vector3(0, PI / 2.0, 0))
        elif mab.size.y > 0.0:
            var base_y := mab.position.y + (0.010 if mag == "ext_quickdraw"
                else mab.size.y * 0.28)
            var curved := mab.size.x > 0.115
            var mx := mab.position.x + mab.size.x - 0.038 if curved \
                else mab.get_center().x + mab.size.x * 0.06
            var mrot := -0.52 if curved else -0.10
            var mwid := minf(mab.size.x * 0.92, 0.074)
            _aj_part(inst, "attach_aj_mag_tape",
                _aj_box(Vector3(mwid, 0.022, mab.size.z + 0.008)),
                Vector3(mx - (0.016 if curved else 0.0), base_y + 0.034, cz),
                rubber, Vector3(0, 0, mrot))
            _aj_part(inst, "attach_aj_mag_plate",
                _aj_box(Vector3(mwid + 0.004, 0.011, mab.size.z + 0.012)),
                Vector3(mx, base_y, cz), poly, Vector3(0, 0, mrot))
            for i in range(4):
                _aj_part(inst, "attach_aj_mag_tape_seam",
                    _aj_box(Vector3(0.004, 0.024, mab.size.z + 0.010)),
                    Vector3(mx - (0.016 if curved else 0.0) - mwid * 0.36
                        + i * mwid * 0.24, base_y + 0.034, cz), poly,
                    Vector3(0, 0, mrot))
            _aj_screw(inst, Vector3(mx, base_y, cz + mab.size.z / 2 + 0.007),
                mid, 0.0028)
            var loop := TorusMesh.new()
            loop.inner_radius = 0.013
            loop.outer_radius = 0.017
            loop.rings = 14
            loop.ring_segments = 6
            _aj_part(inst, "attach_aj_mag_loop", loop,
                Vector3(mx + (0.010 if curved else 0.004), base_y - 0.016, cz),
                rubber, Vector3(PI / 2.0, 0, 0))
        elif wid == "crossbow":
            var qab := _aj_anchor(inst, "attach_quiver")
            if qab.size.x > 0.0:
                _aj_part(inst, "attach_aj_mag_tape",
                    _aj_box(Vector3(minf(qab.size.x * 0.8, 0.09), 0.022,
                        qab.size.z + 0.010)),
                    Vector3(qab.get_center().x, qab.get_center().y,
                        qab.get_center().z), rubber)
        elif kind in ["Sniper", "DMR"]:
            # fitted ext_mag nahi (marksman): chhota mag + tape receiver
            # ke neeche, grip_frac se aage wali jagah par
            var mx2 := gun_ab.position.x + gun_ab.size.x * (grip_frac + 0.14)
            var my2 := gun_ab.position.y + gun_ab.size.y * 0.30
            _aj_part(inst, "attach_aj_mag_body",
                _aj_box(Vector3(0.052, 0.068, 0.032)),
                Vector3(mx2, my2, cz), dark, Vector3(0, 0, -0.12))
            _aj_part(inst, "attach_aj_mag_tape",
                _aj_box(Vector3(0.056, 0.020, 0.038)),
                Vector3(mx2 + 0.004, my2 - 0.020, cz), rubber,
                Vector3(0, 0, -0.12))
            _aj_part(inst, "attach_aj_mag_plate",
                _aj_box(Vector3(0.058, 0.010, 0.040)),
                Vector3(mx2 + 0.008, my2 - 0.038, cz), poly,
                Vector3(0, 0, -0.12))
    # ---- stock: top line grip_y se (sniper/shotgun par hawa band) ----
    var stock := String(sel.get("stock", "none"))
    if stock in ["tactical", "cheek_pad", "bullet_loops"]:
        var sx := gun_ab.position.x
        var sy := gun_ab.position.y + gun_ab.size.y \
            * (0.62 if kind == "Pistol"
            else clampf(grip_y + 0.17, 0.55, 0.74))
        var slen := minf(0.145, gun_ab.size.x * 0.20)
        if stock == "tactical":
            _aj_part(inst, "attach_aj_stock_riser",
                _aj_box(Vector3(slen, 0.019, 0.042 * s)),
                Vector3(sx + slen * 0.5 + 0.010, sy + 0.006, cz), poly,
                Vector3(0, 0, 0.04))
            for i in range(5):
                _aj_part(inst, "attach_aj_stock_riser_rib",
                    _aj_box(Vector3(0.006, 0.021, 0.044 * s)),
                    Vector3(sx + 0.025 + i * slen * 0.18, sy + 0.006, cz),
                    rubber, Vector3(0, 0, 0.04))
            _aj_part(inst, "attach_aj_stock_pad",
                _aj_box(Vector3(0.016, minf(0.105, gun_ab.size.y * 0.34),
                    0.048 * s)),
                Vector3(sx + 0.004, sy - 0.036, cz), rubber)
            for i in range(4):
                _aj_part(inst, "attach_aj_stock_pad_rib",
                    _aj_box(Vector3(0.018, 0.006, 0.050 * s)),
                    Vector3(sx + 0.004, sy - 0.008 - i * 0.020, cz), poly)
            if slen > 0.11:
                _aj_part(inst, "attach_aj_stock_qd",
                    _aj_cyl_x(0.008, 0.050 * s),
                    Vector3(sx + slen * 0.42, sy - 0.046, cz), mid,
                    Vector3(PI / 2.0, 0, 0))
        elif stock == "cheek_pad":
            _aj_part(inst, "attach_aj_stock_cheek",
                _aj_box(Vector3(slen * 1.08, 0.025, 0.052 * s)),
                Vector3(sx + slen * 0.54 + 0.008, sy + 0.004, cz), rubber,
                Vector3(0, 0, 0.03))
            for i in range(6):
                _aj_part(inst, "attach_aj_stock_cheek_stitch",
                    _aj_box(Vector3(0.004, 0.004, 0.054 * s)),
                    Vector3(sx + 0.020 + i * slen * 0.17, sy + 0.014, cz),
                    mid)
            for i in range(3):
                _aj_part(inst, "attach_aj_stock_cheek_strap",
                    _aj_box(Vector3(0.014, 0.058, 0.056 * s)),
                    Vector3(sx + 0.030 + i * slen * 0.38, sy - 0.024, cz),
                    poly)
        else:  # bullet_loops
            var lab2 := _aj_anchor(inst, "attach_bullet_loops")
            if lab2.size.x > 0.0:
                # fitted shells pehle se hain: doosri row nahi, sirf
                # elastic band + divider ticks un ke upar
                _aj_part(inst, "attach_aj_loop_band",
                    _aj_box(Vector3(lab2.size.x * 0.94, 0.019, 0.008)),
                    Vector3(lab2.get_center().x, lab2.get_center().y,
                        lab2.position.z + lab2.size.z + 0.002), poly)
                for i in range(6):
                    _aj_part(inst, "attach_aj_loop_stitch",
                        _aj_box(Vector3(0.003, 0.021, 0.009)),
                        Vector3(lab2.position.x + lab2.size.x
                            * (0.10 + i * 0.16), lab2.get_center().y,
                            lab2.position.z + lab2.size.z + 0.002), mid)
                for i in range(4):
                    _aj_part(inst, "attach_aj_loop_divider",
                        _aj_box(Vector3(0.007, 0.030, 0.009)),
                        Vector3(lab2.position.x + lab2.size.x
                            * (0.18 + i * 0.21), lab2.get_center().y,
                            lab2.position.z + lab2.size.z + 0.002), rubber)
            else:
                for i in range(5):
                    var shx := sx + 0.040 + i * 0.032
                    _aj_part(inst, "attach_aj_loop_band",
                        _aj_box(Vector3(0.019, 0.048, 0.006)),
                        Vector3(shx, sy - 0.042, cz + 0.026 * s), poly)
                    _aj_part(inst, "attach_aj_loop_shell",
                        _aj_cyl_x(0.009, 0.042, 12),
                        Vector3(shx, sy - 0.040, cz + 0.033 * s), shell_red)
                    _aj_part(inst, "attach_aj_loop_brass",
                        _aj_cyl_x(0.009, 0.013, 12),
                        Vector3(shx, sy - 0.066, cz + 0.033 * s), brass)
    # ---- holo: slim window housing, rail = fitted optic ka bottom ----
    if String(sel.get("scope", "")) == "holo":
        var oab := _aj_anchor(inst, "attach_red_dot")
        for nm in ["attach_scope_2x", "attach_scope_4x", "attach_scope_8x"]:
            if oab.size.x <= 0.0:
                oab = _aj_anchor(inst, nm)
        var ox := oab.get_center().x if oab.size.x > 0.0 \
            else gun_ab.position.x + gun_ab.size.x * 0.42
        var rail := minf(oab.position.y,
            gun_ab.position.y + gun_ab.size.y * 0.83) \
            if oab.size.y > 0.0 \
            else gun_ab.position.y + gun_ab.size.y * 0.80
        _aj_part(inst, "attach_aj_holo_base",
            _aj_box(Vector3(0.066 * s, 0.012, 0.036 * s)),
            Vector3(ox, rail + 0.006, cz), dark)
        _aj_part(inst, "attach_aj_holo_housing",
            _aj_box(Vector3(0.062 * s, 0.018, 0.034 * s)),
            Vector3(ox, rail + 0.020, cz), dark)
        for side in [-1.0, 1.0]:
            _aj_part(inst, "attach_aj_holo_wall",
                _aj_box(Vector3(0.056 * s, 0.026, 0.005)),
                Vector3(ox, rail + 0.041, cz + side * 0.016 * s), dark)
        _aj_part(inst, "attach_aj_holo_top",
            _aj_box(Vector3(0.056 * s, 0.006, 0.037 * s)),
            Vector3(ox, rail + 0.056, cz), dark)
        _aj_part(inst, "attach_aj_holo_chamfer",
            _aj_box(Vector3(0.012 * s, 0.005, 0.037 * s)),
            Vector3(ox + 0.030 * s, rail + 0.052, cz), dark,
            Vector3(0, 0, -0.45))
        _aj_part(inst, "attach_aj_holo_glass",
            _aj_box(Vector3(0.003, 0.023, 0.027 * s)),
            Vector3(ox + 0.013 * s, rail + 0.041, cz), lens)
        _aj_part(inst, "attach_aj_holo_glass_rear",
            _aj_box(Vector3(0.003, 0.023, 0.027 * s)),
            Vector3(ox - 0.016 * s, rail + 0.041, cz), lens)
        _aj_part(inst, "attach_aj_holo_plate",
            _aj_box(Vector3(0.032 * s, 0.009, 0.002)),
            Vector3(ox - 0.004, rail + 0.020, cz + 0.018 * s), mid)
        _aj_part(inst, "attach_aj_holo_knob", _aj_cyl_x(0.008, 0.010),
            Vector3(ox - 0.024 * s, rail + 0.018, cz + 0.020 * s), mid,
            Vector3(PI / 2.0, 0, 0))
        _aj_screw(inst, Vector3(ox - 0.024 * s, rail + 0.006,
            cz + 0.0185 * s), mid, 0.0028)
        _aj_screw(inst, Vector3(ox + 0.024 * s, rail + 0.006,
            cz + 0.0185 * s), mid, 0.0028)
        _aj_part(inst, "attach_aj_holo_seam",
            _aj_box(Vector3(0.064 * s, 0.003, 0.036 * s)),
            Vector3(ox, rail + 0.030, cz), rubber)
        _aj_part(inst, "attach_aj_holo_battery", _aj_cyl_x(0.009, 0.010),
            Vector3(ox + 0.026 * s, rail + 0.020, cz + 0.019 * s), mid,
            Vector3(PI / 2.0, 0, 0))
    # ---- 3x/6x: magnification ring (tube par, mount jitna bara nahi) --
    if String(sel.get("scope", "")) in ["scope3", "scope6"]:
        var sab := _aj_anchor(inst, "attach_scope_2x")
        if sab.size.x <= 0.0:
            sab = _aj_anchor(inst, "attach_scope_4x")
        if sab.size.x <= 0.0:
            sab = _aj_anchor(inst, "attach_scope_8x")
        if sab.size.x > 0.0:
            var ring_r := minf(sab.size.y * 0.30, 0.027)
            var ring_y := sab.get_center().y + sab.size.y * 0.16
            _aj_part(inst, "attach_aj_scope_magring",
                _aj_cyl_x(ring_r, 0.018, 20),
                Vector3(sab.get_center().x - sab.size.x * 0.18, ring_y, cz),
                rubber, Vector3(0, 0, PI / 2.0))
            _aj_knurl_x(inst, sab.get_center().x - sab.size.x * 0.18,
                ring_y, cz, ring_r + 0.001, dark, 14, 0.014)
            _aj_part(inst, "attach_aj_scope_magring_tick",
                _aj_box(Vector3(0.010, 0.012, 0.008)),
                Vector3(sab.get_center().x - sab.size.x * 0.18,
                    ring_y + ring_r + 0.004, cz), mid)
    # ---- laser: fitted lens, warna fore-end ke neeche emitter ----
    if String(sel.get("laser", "none")) in ["laser", "on", "equipped"]:
        var lab := _aj_anchor(inst, "attach_laser")
        var emit := _aj_mat("GunLensDark", Color(0.85, 0.12, 0.08), 0.2, 0.2)
        emit.emission_enabled = true
        emit.emission = Color(1.0, 0.10, 0.06)
        emit.emission_energy_multiplier = 1.6
        if lab.size.x > 0.0:
            _aj_part(inst, "attach_aj_laser_lens",
                _aj_cyl_x(0.007, 0.005, 12),
                Vector3(lab.position.x + lab.size.x + 0.001,
                    lab.get_center().y, lab.get_center().z), emit,
                Vector3(0, 0, PI / 2.0))
        else:
            var lx := fore_x + 0.055 * s
            var ly := fore_top - 0.022
            _aj_part(inst, "attach_aj_laser_body",
                _aj_box(Vector3(0.046 * s, 0.025, 0.027 * s)),
                Vector3(lx, ly, cz), dark)
            _aj_part(inst, "attach_aj_laser_lens",
                _aj_cyl_x(0.006, 0.005, 12),
                Vector3(lx + 0.025 * s, ly, cz), emit,
                Vector3(0, 0, PI / 2.0))
            _aj_part(inst, "attach_aj_laser_ring",
                _aj_cyl_x(0.009, 0.006, 14),
                Vector3(lx + 0.021 * s, ly, cz), mid,
                Vector3(0, 0, PI / 2.0))
            _aj_part(inst, "attach_aj_laser_switch",
                _aj_box(Vector3(0.016 * s, 0.006, 0.014 * s)),
                Vector3(lx - 0.010 * s, ly + 0.015, cz), rubber)
            _aj_screw(inst, Vector3(lx - 0.014 * s, ly + 0.006,
                cz + 0.014 * s), mid, 0.0026)
            _aj_screw(inst, Vector3(lx + 0.012 * s, ly - 0.006,
                cz + 0.014 * s), mid, 0.0026)

func _equip_model() -> void:
    for c in _gun_kick.get_children():
        if c != _muzzle:
            c.queue_free()
    var data := Weapons.get_data(weapon_id)
    _attach_fx = Weapons.attachment_effects(weapon_id,
        attach_selection(weapon_id))
    var scale := float(data["view_scale"])
    # v1.0.0: three LOD copies of the held gun, each surface-merged
    # (body group + one group per visible attachment, so attachment
    # toggles survive as rebuilds), switched by visibility range at
    # the same distances as the body LODs. LOD0 < 7 m covers TPP/ADS.
    var sel := attach_selection(weapon_id)
    # weapon skin: local player's equipped finish for this gun (bots and
    # remote puppets stay factory until skins sync over LAN)
    var skin := GS.weapon_skin_equipped(weapon_id) if mode == "human" \
        else "factory"
    var cached := _gun_cache_entry(_gun_kick, weapon_id, sel, skin)
    var aabb: AABB = cached.get("aabb", AABB())
    var lod_groups: Array = cached.get("lods", [])
    var grip := aabb.position + Vector3(
        aabb.size.x * float(data["grip_frac"]), aabb.size.y * float(data.get("grip_y_frac", 0.45)), aabb.size.z * 0.5)
    for level in range(lod_groups.size()):
        var groups: Array = lod_groups[level]
        if groups.is_empty():
            continue
        var inst := Node3D.new()
        inst.name = "GunLOD" + str(level)
        for g in groups:
            var mi := MeshInstance3D.new()
            mi.name = String(g[0])
            mi.mesh = g[1]
            mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            # v1.1.0: no visibility_range - _lod_update drives these
            # (hysteresis + jitter + crossfade, same bands as body)
            inst.add_child(mi)
        var offset := Node3D.new()
        offset.position = -grip
        offset.add_child(inst)
        var orient := Node3D.new()
        orient.rotation.y = float(data["view_rot_y"])
        orient.scale = Vector3.ONE * scale
        orient.add_child(offset)
        _gun_kick.add_child(orient)
    var barrel := maxf(aabb.size.x, aabb.size.z) * (1.0 - float(data["grip_frac"])) * scale
    _muzzle.position = Vector3(0.0, 0.03, -barrel)
    var gun_len := maxf(aabb.size.x, aabb.size.z) * scale
    # v3.9 grip recheck: measured raw fore distances run 0.130 (Wasp)
    # to 0.391 (Buzzsaw); the old [0.16, 0.34] clamp left the support
    # hand 3 cm ahead of the Wasp fore panel and ~5 cm behind the
    # Longshot/Buzzsaw fore point. Bounds now only guard bad data.
    _fore_dist = clampf(gun_len * (float(data.get("fore_frac", 0.58))
        - float(data["grip_frac"])), 0.12, 0.40)
    _lod_collect_gun()
    _refresh_stow()

## v4.1: build the stowed gun (the carried one not in hands). Pistol
## hangs in the rear belt slot, a primary diagonally across the back.
## Reuses the merged-gun cache (LOD1 if present, else LOD0), capped at
## 30 m so far players pay nothing for it.
func _refresh_stow() -> void:
    if _stow_mount == null or not is_inside_tree():
        return
    var want := ""
    for id in carried:
        if String(id) != weapon_id and Weapons.DATA.has(String(id)):
            want = String(id)
            if want == "pistol":
                break
    if want == _stow_id and _stow_mount.get_child_count() > 0:
        return
    _stow_id = want
    for c in _stow_mount.get_children():
        c.queue_free()
    if want == "":
        return
    _stow_swing = 1.0
    var data := Weapons.get_data(want)
    var skin := GS.weapon_skin_equipped(want) if mode == "human" \
        else "factory"
    var cached := _gun_cache_entry(_stow_mount, want,
        attach_selection(want), skin)
    var aabb: AABB = cached.get("aabb", AABB())
    var lod_groups: Array = cached.get("lods", [])
    var groups: Array = []
    if lod_groups.size() > 1 and not (lod_groups[1] as Array).is_empty():
        groups = lod_groups[1]
    elif not lod_groups.is_empty():
        groups = lod_groups[0]
    var grip := aabb.position + Vector3(
        aabb.size.x * float(data["grip_frac"]),
        aabb.size.y * float(data.get("grip_y_frac", 0.45)),
        aabb.size.z * 0.5)
    var inst := Node3D.new()
    inst.name = "StowGun"
    for g in groups:
        var mi := MeshInstance3D.new()
        mi.name = String(g[0])
        mi.mesh = g[1]
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mi.visibility_range_end = 30.0
        inst.add_child(mi)
    var offset := Node3D.new()
    offset.position = -grip
    offset.add_child(inst)
    var orient := Node3D.new()
    orient.rotation.y = float(data["view_rot_y"])
    orient.scale = Vector3.ONE * float(data["view_scale"])
    orient.add_child(offset)
    _stow_mount.add_child(orient)

## v4.1 hang animation: slot pose + stride sway + switch swing.
## Player space: facing -Z, back +Z. Gun local: muzzle -Z, top +Y,
## butt +Z (same basis convention as the held mount).
func _update_stow(delta: float, speed: float) -> void:
    if _stow_mount == null:
        return
    var fpp := bool(GS.settings.get("fpp", false)) and mode == "human"
    _stow_mount.visible = alive and _stow_id != "" and not fpp
    if not _stow_mount.visible:
        return
    _stow_swing = maxf(0.0, _stow_swing - delta * 2.2)
    var sway := sin(_bob_phase) * clampf(speed / 6.0, 0.0, 1.0)
    var swing := sin(_stow_swing * PI) * 0.45
    var pos: Vector3
    var butt_dir: Vector3  # gun +Z (toward butt) in player space
    if _stow_id == "pistol":
        # rear belt slot: grip at belt line, muzzle down along the hip
        pos = Vector3(0.23, 1.00, 0.17)
        butt_dir = Vector3(0.10, 1.0, 0.22).normalized()
    else:
        # back slot: diagonal hang, muzzle up over the right shoulder
        pos = Vector3(-0.05, 1.18, 0.25)
        butt_dir = Vector3(-0.44, -0.90, 0.06).normalized()
    if stance == "crouch":
        pos.y -= 0.16
    elif stance == "prone":
        pos.y -= 0.55
        pos.z += 0.10
    var top := Vector3(0.0, 0.12, 1.0).normalized()  # gun top faces out
    var x_axis := top.cross(butt_dir).normalized()
    var y_axis := butt_dir.cross(x_axis).normalized()
    var basis := Basis(x_axis, y_axis, butt_dir)
    # pendulum sway around the slot pivot + switch swing arc
    basis = Basis(Vector3(0, 0, 1), sway * 0.07 + swing * 0.5) * basis
    basis = Basis(Vector3(1, 0, 0), absf(sway) * 0.03 + swing * 0.35) \
        * basis
    pos.y += absf(cos(_bob_phase)) * 0.012 * clampf(speed / 6.0, 0.0, 1.0)
    _stow_mount.transform = Transform3D(basis, pos)

## Material name -> material for every gun surface (LOD0 reference).
static func _gun_material_map(inst: Node) -> Dictionary:
    var map := {}
    var stack: Array = [inst]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is MeshInstance3D and (n as MeshInstance3D).mesh:
            var mi := n as MeshInstance3D
            for s in range(mi.mesh.get_surface_count()):
                var mat := mi.mesh.surface_get_material(s)
                if mat is StandardMaterial3D and mat.resource_name != "" \
                        and not map.has(mat.resource_name):
                    map[mat.resource_name] = mat
        for c in n.get_children():
            stack.append(c)
    return map

## Point LOD1/2 surfaces at the LOD0 materials (same names) so the
## decimated GLBs' embedded texture copies are never kept in VRAM.
static func _remap_gun_materials(inst: Node, lod0_mats: Dictionary) -> void:
    if lod0_mats.is_empty():
        return
    var stack: Array = [inst]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        if n is MeshInstance3D and (n as MeshInstance3D).mesh:
            var mi := n as MeshInstance3D
            for s in range(mi.mesh.get_surface_count()):
                var mat := mi.mesh.surface_get_material(s)
                if mat is StandardMaterial3D \
                        and lod0_mats.has(mat.resource_name):
                    mi.set_surface_override_material(s,
                        lod0_mats[mat.resource_name])
        for c in n.get_children():
            stack.append(c)

## Merge a held gun instance into [[group_name, ArrayMesh], ...]:
## LOD0: one group for the gun body, one per visible attach_* node
## (name preserved). v2.1.0: LOD1+ folds attachments into the body
## group (selection is baked per cache entry, toggles rebuild) and
## LOD2 drops small attachments outright (red dot/laser/grip/mag are
## sub-pixel past 13 m; scope + suppressor keep the silhouette).
## Invisible attachments are dropped. Transforms are baked relative
## to the gun instance root.
static func _merge_held_gun(inst: Node3D, level := 0) -> Array:
    var groups := {}
    var order: Array = []
    var stack: Array = [[inst, Transform3D.IDENTITY, "GunBody"]]
    while not stack.is_empty():
        var item: Array = stack.pop_back()
        var n: Node = item[0]
        var xf: Transform3D = item[1]
        var group := String(item[2])
        if n != inst and n is Node3D:
            xf = xf * (n as Node3D).transform
            if not (n as Node3D).visible:
                continue  # toggled-off attachment / hidden part
            if String(n.name).begins_with("attach_"):
                # child AR: swapped scope (attach_scope_*_swap) aur
                # holo overlay bhi LOD2 par rahen -- pehle fitted
                # optic chhupa kar ye lagte thay aur 13 m par optic
                # poora ghayab ho jata tha (silhouette toot-ti thi)
                if level >= 2 and not String(n.name) in ["attach_scope_2x",
                        "attach_scope_4x", "attach_scope_8x",
                        "attach_suppressor"] \
                        and not String(n.name).begins_with(
                            "attach_scope_") \
                        and not String(n.name).begins_with(
                            "attach_aj_holo"):
                    continue
                group = String(n.name) if level == 0 else "GunBody"
        if n is MeshInstance3D and n != inst:
            if not groups.has(group):
                groups[group] = []
                order.append(group)
            groups[group].append([n, xf])
            continue
        for c in n.get_children():
            stack.append([c, xf, group])
    var out: Array = []
    for group in order:
        var merged := CharacterLook.merge_parts(groups[group], 0.35)
        if merged != null and merged.mesh != null:
            out.append([group, merged.mesh])
            merged.free()
    return out

static func _model_aabb(root: Node3D) -> AABB:
    var result := AABB()
    var first := true
    var stack: Array = [[root, Transform3D.IDENTITY]]
    while not stack.is_empty():
        var item: Array = stack.pop_back()
        var n: Node = item[0]
        var xf: Transform3D = item[1]
        if n is Node3D and n != root:
            xf = xf * (n as Node3D).transform
        if n is MeshInstance3D:
            var ab: AABB = xf * (n as MeshInstance3D).get_aabb()
            if first:
                result = ab
                first = false
            else:
                result = result.merge(ab)
        for c in n.get_children():
            stack.append([c, xf])
    return result

## Merged LOD meshes for one weapon+selection, built once and cached
## (per-vertex GDScript merge: 50-350 ms per gun measured v1.1.0 -
## that was the first-equip / first-spawn hitch). host must be inside
## the tree: attachment-swap positioning reads global transforms.
static func _gun_cache_entry(host: Node3D, wid: String,
        sel: Dictionary, skin := "factory") -> Dictionary:
    var cache_key := wid + "|" + str(sel) + "|" + skin
    if _gun_mesh_cache.has(cache_key):
        return _gun_mesh_cache[cache_key]
    var data := Weapons.get_data(wid)
    var scale := float(data["view_scale"])
    var aabb := AABB()
    var lod_groups: Array = []
    var lod0_mats := {}
    for level in range(3):
        var packed = load(Weapons.model_path(wid, level))
        if not packed:
            lod_groups.append([])
            continue
        var inst: Node3D = packed.instantiate()
        if level == 0:
            aabb = _model_aabb(inst)
        var grip0 := aabb.position + Vector3(
            aabb.size.x * float(data["grip_frac"]),
            aabb.size.y * float(data.get("grip_y_frac", 0.45)),
            aabb.size.z * 0.5)
        var offset0 := Node3D.new()
        offset0.position = -grip0
        offset0.add_child(inst)
        var orient0 := Node3D.new()
        orient0.rotation.y = float(data["view_rot_y"])
        orient0.scale = Vector3.ONE * scale
        orient0.add_child(offset0)
        host.add_child(orient0)
        _apply_attachment_meshes(inst, data, wid, sel)
        WeaponSkins.apply(inst, skin)  # before merge + LOD mat remap
        if level == 0:
            lod0_mats = _gun_material_map(inst)
        else:
            _remap_gun_materials(inst, lod0_mats)
        lod_groups.append(_merge_held_gun(inst, level))
        host.remove_child(orient0)
        orient0.free()
    var entry := {"aabb": aabb, "lods": lod_groups}
    # v1.1.0: FIFO eviction, prewarmed entries go last (the old
    # clear()-at-17 would have wiped the whole loading prewarm)
    while _gun_mesh_cache.size() >= 40:
        var evicted := false
        for k in _gun_mesh_cache:
            if not _prewarmed_keys.has(k):
                _gun_mesh_cache.erase(k)
                evicted = true
                break
        if not evicted:
            _gun_mesh_cache.erase(_gun_mesh_cache.keys()[0])
    _gun_mesh_cache[cache_key] = entry
    return entry

## v1.1.0 spawn-hitch fix: every weapon x {bot default selection,
## local profile selection} merge job, for the loading screen.
## Lobby runs these chunked between bar stages; prewarm_caches()
## runs them all at once (tests / fallback).
static func prewarm_jobs() -> Array:
    var jobs: Array = []
    var seen := {}
    var gs: Node = null
    var tree := Engine.get_main_loop() as SceneTree
    if tree and tree.root:
        gs = tree.root.get_node_or_null("GS")
    for wid in Weapons.DATA:
        var jobs_for_gun: Array = [[{}, "factory"]]  # bot default
        if gs and gs.has_method("get_attachment"):
            var sel := {}
            for slot in ["scope", "grip", "mag", "muzzle", "stock", "laser"]:
                sel[slot] = gs.call("get_attachment", wid, slot)
            var skin := "factory"
            if gs.has_method("weapon_skin_equipped"):
                skin = String(gs.call("weapon_skin_equipped", wid))
            jobs_for_gun.append([sel, skin])
        for job in jobs_for_gun:
            var key: String = wid + "|" + str(job[0]) + "|" + String(job[1])
            if not seen.has(key) and not _gun_mesh_cache.has(key):
                seen[key] = true
                jobs.append([wid, job[0], job[1]])
    return jobs

static func prewarm_one(host: Node3D, wid: String, sel: Dictionary,
        skin := "factory") -> void:
    _gun_cache_entry(host, wid, sel, skin)
    _prewarmed_keys[wid + "|" + str(sel) + "|" + skin] = true

static func prewarm_caches(host: Node3D) -> int:
    var jobs := prewarm_jobs()
    for job in jobs:
        prewarm_one(host, job[0], job[1], String(job[2]))
    MapBuilder.prewarm_materials()
    CharacterLook.prewarm_resources()
    # v1.2.0: body/gear/LOD merges for every look that will spawn
    # (lobby runs these chunked; here all at once for tests/fallback)
    var body_jobs := CharacterLook.prewarm_look_jobs()
    for job in body_jobs:
        var t0 := Time.get_ticks_usec()
        CharacterLook.prewarm_look_one(host, job)
        print("[PREWARM] body ", job["label"], " ms=",
            snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1))
    print("[PREWARM] caches ", CharacterLook.prewarm_cache_stats())
    return jobs.size() + body_jobs.size()

# ---------------- LOD pop mitigation (v1.1.0) ----------------
func _lod_collect_body() -> void:
    _lod_jitter = float(absi(hash(pname + str(team))) % 100) / 100.0 \
        * 1.6 - 0.8
    _lod_check_t = 0.12 * float(absi(hash(pname + "lod")) % 100) / 100.0
    _lod_body = [null, null, null]
    if _skel:
        var names := ["PerfMergedBody", "PerfMergedBodyLOD1",
            "PerfMergedBodyLOD2"]
        for i in range(3):
            var mi := _skel.get_node_or_null(names[i]) as MeshInstance3D
            if mi:
                mi.visibility_range_begin = 0.0
                mi.visibility_range_end = 0.0
                _lod_body[i] = mi
    # gear cull ranges get the same jitter so pouches/pack do not
    # pop in lockstep with the body switch
    _lod_gear_shadow = []
    if _model_inst:
        var stack: Array = [_model_inst]
        while not stack.is_empty():
            var n: Node = stack.pop_back()
            if n is MeshInstance3D and String(n.name) == "PerfMergedGear":
                var g := n as MeshInstance3D
                if g.visibility_range_end > 0.0:
                    g.visibility_range_end = maxf(4.0,
                        g.visibility_range_end + _lod_jitter)
                if String(g.get_meta("gear_kind", "")) == "vestpack":
                    _lod_gear_shadow.append(g)
            for c in n.get_children():
                stack.append(c)
    _lod_apply()

func _lod_collect_gun() -> void:
    _lod_gun = [[], [], []]
    if _gun_kick:
        for orient in _gun_kick.get_children():
            if orient.is_queued_for_deletion():
                continue  # previous gun, freed at frame end
            for offset in orient.get_children():
                for inst in offset.get_children():
                    var nm := String(inst.name)
                    if nm.begins_with("GunLOD"):
                        var level := int(nm.trim_prefix("GunLOD"))
                        if level >= 0 and level < 3:
                            for mi in inst.get_children():
                                if mi is MeshInstance3D:
                                    _lod_gun[level].append(mi)
    _lod_apply()

## v2.1.0 gun LOD bands (m): tighter than body - see _lod_gun_state.
const GUN_LOD1_BEGIN := 4.8
const GUN_LOD2_BEGIN := 13.0

func _lod_apply_level(nodes: Array, level: int, state: int,
        from: int, eased: float, t: float) -> void:
    for mi in nodes:
        if not is_instance_valid(mi):
            continue
        if level == state:
            (mi as MeshInstance3D).visible = true
            (mi as GeometryInstance3D).transparency = \
                0.0 if from < 0 else 1.0 - eased
        elif level == from and t < 1.0:
            (mi as MeshInstance3D).visible = true
            (mi as GeometryInstance3D).transparency = eased
        else:
            (mi as MeshInstance3D).visible = false
            (mi as GeometryInstance3D).transparency = 0.0

## Apply current state/fade to node visibility + transparency.
func _lod_apply() -> void:
    if _lod_state < 0:
        # resolve now so the first rendered frame never draws all
        # three LODs stacked (camera may not exist yet for the
        # human/sim bots: fall back to mode default)
        var cam := get_viewport().get_camera_3d() \
            if is_inside_tree() else null
        if cam:
            _lod_update(global_position.distance_to(
                cam.global_position), 0.0, true)
            return
        _lod_state = 0 if mode == "human" else 2
        _lod_gun_state = _lod_state
        _lod_from = -1
        _lod_gun_from = -1
        _lod_fade_t = 1.0
    var t := clampf(_lod_fade_t, 0.0, 1.0)
    var eased := t * t * (3.0 - 2.0 * t)
    for level in range(3):
        if _lod_body.size() == 3 and _lod_body[level] != null:
            _lod_apply_level([_lod_body[level]], level, _lod_state,
                _lod_from, eased, t)
        _lod_apply_level(_lod_gun[level], level, _lod_gun_state,
            _lod_gun_from, eased, t)
    # v2.1.0 shadow audit: vest+pack gear leaves the shadow pass at
    # body LOD2 (merged body + team disc carry the far shadow read)
    for g in _lod_gear_shadow:
        if is_instance_valid(g):
            (g as MeshInstance3D).cast_shadow = \
                GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
                if _lod_state >= 2 \
                else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _lod_next(state: int, dist: float, b1: float, b2: float,
        jitter: float) -> int:
    var h1 := CharacterLook.LOD_HYSTERESIS
    var h2 := CharacterLook.LOD_HYSTERESIS + 0.2
    match state:
        0:
            if dist > b2 + h2 + jitter:
                return 2
            if dist > b1 + h1 + jitter:
                return 1
        1:
            if dist > b2 + h2 + jitter:
                return 2
            if dist < b1 - h1 + jitter:
                return 0
        2:
            if dist < b1 - h1 + jitter:
                return 0
            if dist < b2 - h2 + jitter:
                return 1
    return state

## Distance-driven LOD state. force = test hook (ignore throttle).
func _lod_update(dist: float, delta: float, force := false) -> void:
    var gun_jitter := 0.0 if mode == "human" else _lod_jitter
    if _lod_state < 0:
        # first resolve: centre bands + jitter, no fade (spawn)
        _lod_state = 0 if dist < CharacterLook.LOD1_BEGIN + _lod_jitter \
            else (1 if dist < CharacterLook.LOD2_BEGIN + _lod_jitter else 2)
        _lod_gun_state = 0 if dist < GUN_LOD1_BEGIN + gun_jitter \
            else (1 if dist < GUN_LOD2_BEGIN + gun_jitter else 2)
        _lod_from = -1
        _lod_gun_from = -1
        _lod_fade_t = 1.0
        _lod_apply()
        return
    var next := _lod_next(_lod_state, dist, CharacterLook.LOD1_BEGIN,
        CharacterLook.LOD2_BEGIN, _lod_jitter)
    var gun_next := _lod_next(_lod_gun_state, dist, GUN_LOD1_BEGIN,
        GUN_LOD2_BEGIN, gun_jitter)
    if next != _lod_state or gun_next != _lod_gun_state:
        _lod_from = _lod_state if next != _lod_state else -1
        _lod_gun_from = _lod_gun_state if gun_next != _lod_gun_state else -1
        _lod_state = next
        _lod_gun_state = gun_next
        _lod_fade_t = 0.0
    if _lod_fade_t < 1.0:
        _lod_fade_t = minf(1.0,
            _lod_fade_t + delta / CharacterLook.LOD_FADE_TIME)
        if _lod_fade_t >= 1.0:
            _lod_from = -1
            _lod_gun_from = -1
        _lod_apply()

func _update_lod(delta: float) -> void:
    if _lod_fade_t < 1.0 and _lod_state >= 0:
        _lod_fade_t = minf(1.0,
            _lod_fade_t + delta / CharacterLook.LOD_FADE_TIME)
        if _lod_fade_t >= 1.0:
            _lod_from = -1
            _lod_gun_from = -1
        _lod_apply()
    _lod_check_t -= delta
    if _lod_check_t > 0.0:
        return
    # stagger checks across the squad (instance-id phase)
    _lod_check_t = 0.12
    var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
    if cam == null:
        return
    _lod_update(global_position.distance_to(cam.global_position), delta)

func reset_loadout_carry() -> void:
    # respawn/match-start: carry = selected primary + pistol, melee slot
    if mode == "human":
        var lo := GS.loadout_data()
        var prims: Array = lo["primaries"]
        var sel := String(carried[0]) if carried.size() > 0 else ""
        if sel not in prims:
            sel = String(prims[0])
        carried = [sel, String(lo["pistol"])]
        melee_id = String(lo["melee"])
        if weapon_id != sel:
            _force_weapon(sel)
        else:
            _refresh_stow()
    elif weapon_id == "buzzsaw":
        _force_weapon("viper")

func _force_weapon(id: String) -> void:
    weapon_id = id
    _reload_until = 0.0
    _reload_weapon_id = ""
    _reload_ammo_left = -1
    _hide_reload_prop()
    _equip_total = Weapons.switch_time(id)
    _equip_t = _equip_total
    _equip_model()

## Enemy ka weapon uthaya: secondary slot mein equip (carry-2 rule).
func equip_enemy_weapon(id: String) -> void:
    if not Weapons.DATA.has(id):
        return
    if carried.size() < 2:
        carried = [weapon_id, id]
    else:
        carried[1] = id
    ammo[id] = mag_size(id)
    _force_weapon(id)
    if mode == "human" and match_ref and match_ref.has_method("on_hud_weapon"):
        match_ref.on_hud_weapon()

func can_switch_to(id: String) -> bool:
    if mode != "human":
        return true  # bots/remote apni marzi (loadout sirf local human)
    if id in carried or id == melee_id or id == "buzzsaw":
        return true
    # loadout se change SIRF respawn no-damage (invincible) window mein
    if is_invincible():
        var lo := GS.loadout_data()
        return id in lo["primaries"] or id == String(lo["pistol"]) \
            or id == String(lo["melee"])
    return false

func switch_weapon(id: String) -> void:
    if id == weapon_id or not Weapons.DATA.has(id) or is_vaulting():
        return  # hands are on the obstacle mid-vault
    if not can_switch_to(id):
        return  # v4.1: match beech mein loadout change NAHI
    if mode == "human" and is_invincible() and id in Weapons.PRIMARY_IDS \
            and id in GS.loadout_primaries():
        carried[0] = id  # respawn window mein selected badla
    weapon_id = id
    _reload_until = 0.0  # switch cancels reload, mag NOT refilled
    _reload_weapon_id = ""
    _reload_ammo_left = -1
    _hide_reload_prop()
    _equip_total = Weapons.switch_time(id)
    _switch_until = Time.get_ticks_msec() / 1000.0 + _equip_total * 0.8
    if is_cooking():
        cancel_cook()  # QA v0.8: switching guns puts the frag away safely
    if _upper and _upper.active_clip() == String(_clips.get("Reload", "reload")):
        _upper.stop()
    _burst_index = 0
    _equip_t = _equip_total
    _equip_model()
    if mode == "human":
        Sfx.play("weapon_switch", -8.0)
        if match_ref and match_ref.has_method("on_hud_weapon"):
            match_ref.on_hud_weapon()

## Eye height glides with the stance transition (v4.9): a prone press
## no longer drops the shot/LOS origin instantly while the camera and
## capsule are still travelling. Stand eye = camera target 1.58.
func eye_pos() -> Vector3:
    return global_position + Vector3(0, _eye_virtual_h, 0)

## Head-zone floor, interpolated over the gliding capsule height
## (anchors: prone 0.70->0.45, crouch 1.15->1.05, stand 1.80->1.42).
func head_height() -> float:
    if _capsule_h <= 1.15:
        return lerpf(0.45, 1.05, clampf((_capsule_h - 0.70) / 0.45, 0.0, 1.0))
    return lerpf(1.05, 1.42, clampf((_capsule_h - 1.15) / 0.65, 0.0, 1.0))

## Top of the collision capsule RIGHT NOW (mid-glide included), so
## hit zones / grenade exposure follow the real hitbox, not the stance
## the player pressed a frame ago.
func stance_top() -> float:
    return _capsule_h

## Current / target capsule height (QA harness + debug).
func capsule_height() -> float:
    return _capsule_h

func capsule_target_height() -> float:
    return _capsule_target_h

## World position of the gun muzzle (tracer origin, so tracers leave the
## barrel and land on the crosshair hit point).
func muzzle_global() -> Vector3:
    if _muzzle and is_inside_tree():
        return _muzzle.global_position
    return global_position + Vector3(0, 1.38, 0)

## World aim direction from yaw/pitch (bots pitch ~0, humans track look).
func aim_dir() -> Vector3:
    return (Basis(Vector3.UP, yaw)
        * Vector3(0.0, sin(pitch), -cos(pitch))).normalized()

## v0.7.0 scope-glint eligibility: 4x/8x optic held in ADS. v5.1:
## ADS syncs over LAN (host-validated, scope bucket derived from the
## host-validated weapon+attachments), so a remote glints only while
## really aiming -- the old near-stationary heuristic is gone.
func is_scoped() -> bool:
    if not alive or frozen:
        return false
    if not Weapons.scope_bucket(weapon_id, attach_selection(weapon_id)) in ["4x", "8x"]:
        return false
    return ads

## Lens position for the scope glint FX (just ahead of the eye).
func glint_pos() -> Vector3:
    return eye_pos() + aim_dir() * 0.55

## Overlay spine dampening: prone chest must stay planted (full spine
## reload rotation buries the head/arms), crouch keeps most of it.
func _upper_spine_weight() -> float:
    if stance == "prone": return 0.30
    if stance == "crouch": return 0.75
    return 1.0

func is_invincible() -> bool:
    return Time.get_ticks_msec() / 1000.0 < invincible_until

func get_camera() -> Camera3D:
    return _camera

func add_shake(amount: float) -> void:
    _shake = minf(1.0, _shake + amount)

# ---------------- damage / death / respawn presentation ----------------
func on_damaged(attacker: Player, headshot: bool) -> void:
    _flash_until = Time.get_ticks_msec() / 1000.0 + 0.09
    _flinch = 1.0
    _hit_until = Time.get_ticks_msec() / 1000.0 + 0.30
    if match_ref and attacker == match_ref.local_player:
        _spotted_until = Time.get_ticks_msec() / 1000.0 + 2.5
    if mode == "bot" and alive and randf() < 0.45:
        # duck into cover briefly instead of standing in the open
        _bot_cover_until = Time.get_ticks_msec() / 1000.0 + randf_range(0.8, 1.5)
        _bot_cover_pos = Vector3.INF  # re-pick cover vs the shooter
        _bot_strafe = 1.0 if randf() < 0.5 else -1.0
    damaged.emit(attacker, headshot)

func on_death(attacker: Player) -> void:
    _cancel_vault()
    _end_slide(false)
    _reload_until = 0.0  # death cancels reload (no dead refill)
    _reload_weapon_id = ""
    _reload_ammo_left = -1
    _hide_reload_prop()
    if _upper:
        _upper.stop()
    _play_clip("Death", 0.08)
    if _label: _label.visible = false
    if _shield: _shield.visible = false
    if _disc: _disc.visible = false
    # v1.7: fall away from the shooter. The mocap clip collapses in a
    # fixed direction; a procedural tip/twist toward the hit direction
    # (away from attacker) biases the collapse without double-falling.
    _death_t = 0.0
    var fall_dir := -global_transform.basis.z
    if attacker != null and attacker != self:
        var away := global_position - attacker.global_position
        away.y = 0.0
        if away.length() > 0.05:
            fall_dir = away.normalized()
    var local_dir := fall_dir.rotated(Vector3.UP, -yaw)
    _death_tip = Vector3(local_dir.z * 0.40,
        clampf(local_dir.x, -1.0, 1.0) * 0.20,
        -local_dir.x * 0.40)
    # gun drops beside the body on the fall side, tumbling to lie flat
    if _gun_mount:
        _gun_mount.visible = true
        _gun_drop_from = _gun_mount.transform
        var side := 1.0 if local_dir.x >= 0.0 else -1.0
        var drop_basis := Basis(Vector3.UP, side * 0.55) \
            * Basis(Vector3.BACK, side * 1.38) \
            * Basis(Vector3.RIGHT, 0.06)
        _gun_drop_to = Transform3D(drop_basis,
            Vector3(side * 0.46, 0.07, -0.28 + local_dir.z * 0.22))
    _death_fade_nodes.clear()
    for root in [_model, _gun_mount]:
        if root:
            for n in root.find_children("*", "GeometryInstance3D", true, false):
                _death_fade_nodes.append(n)
    died.emit(attacker)

## v1.7 death presentation update (called from _animate while dead):
## tip-over with a small settle bounce, gun gravity drop + tumble,
## then a fade that completes before match hides the body at 2.2 s.
func _update_death(delta: float) -> void:
    if _death_t < 0.0:
        _death_t = 0.0  # died via a path that skipped on_death setup
    _death_t += delta
    var t := _death_t
    # tip: ease-out over 0.55 s, overshoot/settle wobble after impact
    var k := clampf(t / 0.55, 0.0, 1.0)
    var ease := 1.0 - pow(1.0 - k, 3.0)
    var settle := 0.0
    if t > 0.55:
        settle = sin((t - 0.55) * 11.0) * exp(-(t - 0.55) * 5.5) * 0.045
    if _model:
        _model.rotation = _death_tip * (ease + settle)
        # settle lift: the backward-fall clip + tip put the head bone
        # ~9 cm under the floor; ride the body up a touch as it settles
        _model.position.y = lerpf(_model.position.y, 0.07 * ease, delta * 7.0)
    # gun: held a beat, then falls (gravity ease-in), small bounce, rests
    if _gun_mount:
        var g := clampf((t - 0.10) / 0.48, 0.0, 1.0)
        var pos := _gun_drop_from.origin.lerp(_gun_drop_to.origin,
            g * g * (3.0 - 2.0 * g))
        pos.y = lerpf(_gun_drop_from.origin.y, _gun_drop_to.origin.y, g * g)
        if t > 0.58 and t < 0.95:
            pos.y += sin((t - 0.58) / 0.37 * PI) * 0.035  # bounce off ground
        var basis := _gun_drop_from.basis.slerp(_gun_drop_to.basis,
            clampf(g * 1.15, 0.0, 1.0))
        _gun_mount.transform = Transform3D(basis, pos)
    if _gun_kick:
        _gun_kick.position = Vector3.ZERO
        _gun_kick.rotation = Vector3.ZERO
    # fade 1.45 s -> 2.20 s (body hidden by match at 2.2 s: no pop)
    var fade := clampf((t - 1.45) / 0.75, 0.0, 1.0)
    if fade > 0.0:
        for n in _death_fade_nodes:
            if is_instance_valid(n):
                (n as GeometryInstance3D).transparency = fade

func on_respawn() -> void:
    _remote_prev_valid = false
    _remote_speed = 0.0
    reset_loadout_carry()
    clear_input_buffer()
    stance = "stand"
    _apply_stance(true)  # respawn teleport: capsule snaps with the body
    ads = false
    _ads_blend = 0.0
    peek = 0.0
    _peek_smooth = 0.0
    _burst_index = 0
    _bloom = 0.0
    _reload_until = 0.0
    _reload_weapon_id = ""
    _reload_ammo_left = -1
    _hide_reload_prop()
    _end_slide(false)
    _slide_cd_until = 0.0
    boost_gauge = Weapons.BOOST_GAUGE_SPAWN
    _gauge_kills_seen = kills
    _gauge_assists_seen = assists
    _spotted_until = 0.0
    _bot_target = null
    _bot_seen_at = -99.0
    _bot_target_lost_at = -99.0
    _bot_cover_until = 0.0
    _bot_cover_pos = Vector3.INF
    _bot_last_known = Vector3.INF
    _bot_shots_at_spot = 0
    # v4.4: stale hold timers must not leak into the next life
    _bot_hold_until = 0.0
    _bot_retreat_until = 0.0
    _bot_retreat_cd_until = 0.0
    _bot_peek_until = 0.0
    _bot_hide_until = 0.0
    _bot_stuck_t = 0.0
    _bot_stuck_jumped = false
    _bot_anchor_pos = Vector3.INF  # Child AO: stuck state nayi life mein nahi
    _bot_anchor_t = 0.0
    _bot_stuck_eps = 0
    _bot_yield_until = 0.0
    _bot_at_cover = false
    _cook_started_at = -1.0
    recent_damagers.clear()
    _equip_total = Weapons.switch_time(weapon_id)
    _equip_t = _equip_total
    _throw_until = 0.0
    _cancel_vault()
    _land_recover_until = 0.0
    if _upper:
        _upper.stop()
    _hit_until = 0.0
    _land_until = 0.0
    _loco = "idle"
    _ik_amount = 0.0
    if _ik:
        _ik.interpolation = 0.0
    if _model:
        _model.rotation = Vector3.ZERO
        _model.position = Vector3.ZERO
        _model.scale = Vector3.ONE
        _model.visible = true
    _death_t = -1.0
    _land_dip = 0.0
    _land_dip_target = 0.0
    _eye_h_smooth = 1.58
    for n in _death_fade_nodes:
        if is_instance_valid(n):
            (n as GeometryInstance3D).transparency = 0.0
    _death_fade_nodes.clear()
    if _gun_mount:
        _gun_mount.visible = true
        _gun_mount.transform = Transform3D(Basis.IDENTITY,
            Vector3(0.28, 1.30, -0.22))
    if _gun_kick:
        _gun_kick.position = Vector3.ZERO
        _gun_kick.rotation = Vector3.ZERO
    if _disc and mode != "human": _disc.visible = true
    _play_clip("Idle", 0.05)

func _physics_process(delta: float) -> void:
    _update_lod(delta)
    var now := Time.get_ticks_msec() / 1000.0
    _shoot_cooldown = maxf(0.0, _shoot_cooldown - delta)
    _kick_visual = lerpf(_kick_visual, 0.0, delta * 9.0)
    _flinch = lerpf(_flinch, 0.0, delta * 7.0)
    if now - _last_trigger_at > Weapons.BLOOM_DELAY:
        _bloom = maxf(0.0, _bloom - delta * Weapons.BLOOM_DECAY)
    if now - _last_trigger_at > 0.38:
        _burst_index = 0
    # reload completion (refill even if the trigger is never touched again)
    if _reload_until > 0.0 and now >= _reload_until:
        ammo[weapon_id] = _reload_capacity if _reload_capacity > 0 \
            else mag_size(weapon_id)
        _reload_until = 0.0
        _reload_weapon_id = ""
        _reload_ammo_left = -1
        _hide_reload_prop()
        _reload_sprint_hold = false  # sprint may resume if still pushed
        if mode == "human" and match_ref:
            match_ref.on_hud_weapon()
    if mode == "remote":
        _update_regen(now, delta)  # host-side TDM regen for puppets
        # first frame after spawn/respawn teleport: no speed sample
        # (a spawn-position delta read as ~100 m/s and could trip
        # the host slide/ADS speed policing on a legal state)
        var delta_pos := global_position - _remote_prev_pos \
            if _remote_prev_valid else Vector3.ZERO
        _remote_prev_pos = global_position
        _remote_prev_valid = true
        _remote_speed = lerpf(_remote_speed,
            Vector2(delta_pos.x, delta_pos.z).length() / maxf(delta, 0.001), delta * 8.0)
        _update_capsule_glide(delta)
        _animate(delta, _remote_speed)
        _update_nameplate(delta)
        _update_shield(now)
        return
    if not alive:
        velocity = Vector3.ZERO
        clear_input_buffer()
        _cook_started_at = -1.0
        _animate(delta, 0.0)
        return
    if frozen:
        # countdown freeze: camera/look still work, body and trigger do not
        # presses during the countdown must not queue into GO
        clear_input_buffer()
        _fire_input_was = mouse_fire_held() \
            or touch_fire
        _ads_input_was = mouse_ads_held() \
            or touch_ads
        velocity = Vector3.ZERO
        rotation.y = yaw
        # v3.5 spawn body language: frozen bots hold varied ready
        # poses through the countdown (crouch/peek by name hash)
        # instead of a row of identical statues; _bot_move resets
        # stance/peek on GO, the human is never posed.
        if mode == "bot":
            match absi(hash(pname)) % 4:
                0:
                    stance = "crouch"
                    peek = 0.55
                1:
                    stance = "stand"
                    peek = -0.6
                2:
                    stance = "stand"
                    peek = 0.6
                _:
                    stance = "stand"
                    peek = 0.0
            _apply_stance(true)  # countdown pose: exact, no glide
        _animate(delta, 0.0)
        _update_camera(delta)
        _update_nameplate(delta)
        _update_shield(now)
        return
    if mode == "human":
        _poll_buffered_presses(now)
    _update_cooking(now)
    # health regen (authority-side): PUBG TDM exact (v3.1) -- 5 s
    # after last damage, 10 HP/s to full, draining the boost gauge
    # (50% spawn, +50 kill / +20 assist). See DAMAGE-MATH.md.
    _update_regen(now, delta)
    var prev_pos := global_position
    if is_vaulting():
        _update_vault(delta)
    elif mode == "human":
        _human_move(delta)
    elif mode == "bot":
        _bot_move(delta)
    # v4.9: step the capsule glide after movement (headroom is judged
    # where the body ended the frame) and in the same frame the eye
    # steps in _update_camera, so hitbox and eye arrive together.
    _update_capsule_glide(delta)
    var h_speed := Vector2(velocity.x, velocity.z).length()
    _update_spread(h_speed)
    _update_footsteps(prev_pos)
    _animate(delta, h_speed)
    _update_camera(delta)
    _update_nameplate(delta)
    _update_shield(now)
    _update_flash(now)

func _update_spread(h_speed: float) -> void:
    spread_mult = Weapons.spread_mult_for(_bloom, h_speed,
        ads and _ads_blend > 0.5, stance,
        not is_on_floor() or is_vaulting(),
        float(attach_fx().get("hip_spread_mult", 1.0)))
    if sliding:
        spread_mult *= 1.35  # hip-fire on the move, no ADS in slide

## Live spread cone half-angle (radians) — HUD dynamic crosshair gap.
func current_spread_rad() -> float:
    # v4.8: base cone follows the ADS blend -- a shot on the ADS press
    # frame used to get full ADS precision (Viper 0.003 vs hip 0.020,
    # 6.7x tighter) while the gun was still at the hip.
    return Weapons.effective_spread(weapon_id, _ads_blend) * spread_mult

func ads_blend() -> float:
    return _ads_blend

func bloom() -> float:
    return _bloom

func _surface_at() -> String:
    # zone heuristic matching Depot Yard: raised = containers/train (metal),
    # low raised = crates/sheds (wood), edges = grass, warehouse/huts =
    # concrete, open yard = dirt/gravel
    var p := global_position
    if p.y > 1.15:
        return "metal"
    if p.y > 0.32:
        return "wood"
    if absf(p.z) > 20.5:
        return "grass"
    if (absf(p.x) < 15.0 and absf(p.z) < 11.0) or absf(p.x) > 30.0:
        return "concrete"
    return "dirt"

func _update_footsteps(prev_pos: Vector3) -> void:
    if not is_on_floor():
        return
    var moved := Vector2(global_position.x - prev_pos.x,
        global_position.z - prev_pos.z).length()
    if stance == "prone":
        _crawl_accum += moved
        if _crawl_accum < 1.15:
            return
        _crawl_accum = 0.0
        if mode == "human":
            Sfx.play("prone_crawl", -22.0, randf_range(0.92, 1.05))
        else:
            Sfx.play_at("prone_crawl", global_position, -16.0, randf_range(0.92, 1.05))
        return
    _step_accum += moved
    var stride := 2.6 if sprinting else (1.7 if stance == "crouch" else 2.2)
    if _step_accum < stride:
        return
    _step_accum = 0.0
    _step_side = 3 - _step_side  # alternate 1/2
    var sound := "footstep_" + _surface_at() + str(_step_side)
    var vol := -15.0
    if stance == "crouch":
        vol = -21.0
    elif sprinting:
        vol = -12.0
    if mode == "human":
        Sfx.play(sound, vol, randf_range(0.94, 1.06) * (1.07 if sprinting else 1.0))
    else:
        Sfx.play_at(sound, global_position, vol + 8.0,
            randf_range(0.94, 1.06) * (1.07 if sprinting else 1.0))

func _update_shield(now: float) -> void:
    if _shield == null:
        return
    var show := alive and now < invincible_until
    _shield.visible = show
    if show:
        var pulse := 1.0 + sin(now * 9.0) * 0.045
        _shield.scale = Vector3(pulse, 1.0, pulse)

var _flash_applied := -1.0

func _update_flash(now: float) -> void:
    # Child BC perf: mats loop har physics frame chalta tha halanke
    # energy sirf hit par badalti hai.
    var energy := 0.85 if now < _flash_until else 0.0
    if energy == _flash_applied:
        return
    _flash_applied = energy
    for mat in _flash_mats:
        if mat.emission_energy_multiplier != energy:
            mat.emission_energy_multiplier = energy

func _update_nameplate(delta: float) -> void:
    if _label == null or mode == "human":
        return
    _label_t -= delta
    var local: Player = match_ref.local_player if match_ref else null
    if local == null or not alive:
        _label.visible = false
        return
    var dist := global_position.distance_to(local.global_position)
    var now := Time.get_ticks_msec() / 1000.0
    if team == local.team:
        # teammates: always visible (through walls), name + HP
        _label.visible = dist < 70.0
        if _label_t <= 0.0:
            _label_t = 0.25
            _label.text = pname + "  " + str(int(maxf(0.0, health)))
    else:
        # enemies: only briefly after the local player damages them
        _label.visible = now < _spotted_until and dist < 45.0
        if _label_t <= 0.0:
            _label_t = 0.25
            _label.text = pname
    if _label.visible:
        # Child BC perf: lightened() + Color har physics frame har
        # bot par allocate hota tha; rang cache, alpha sirf badle par.
        var alpha := clampf(1.15 - dist / 55.0, 0.25, 1.0)
        if absf(alpha - _label_alpha) > 0.02 or _label_team != team:
            _label_alpha = alpha
            _label_team = team
            _label.modulate = Color(
                TEAM_COLORS[team].lightened(0.45), alpha)

func _play_clip(clip: String, blend := 0.14) -> void:
    if _anim == null or not _clips.has(clip):
        return
    var actual: String = _clips[clip]
    if _anim.current_animation != actual:
        _anim.play(actual, blend)

func _hand_local(bone: int) -> Vector3:
    var gt: Transform3D = _skel.global_transform * _skel.get_bone_global_pose(bone)
    return to_local(gt.origin)

func _animate(delta: float, speed: float) -> void:
    if _flash_t > 0.0:
        _flash_t -= delta
        if _flash_t <= 0.0 and _muzzle_flash:
            _muzzle_flash.visible = false
    if _model == null:
        return
    var now := Time.get_ticks_msec() / 1000.0
    var firing := now - _last_trigger_at < 0.20
    # v3.1 movement direction in body space (x = strafe, z = backpedal)
    var local_vel := Vector3(velocity.x, 0, velocity.z).rotated(Vector3.UP, -yaw)
    var dir_kind := ""
    if speed > 0.6 and is_on_floor():
        if absf(local_vel.x) >= absf(local_vel.z) * 1.15:
            dir_kind = "strafe_r" if local_vel.x > 0.0 else "strafe_l"
        elif local_vel.z > 0.6 and local_vel.z >= absf(local_vel.x) * 1.15:
            dir_kind = "back"
    var reloading := is_reloading()
    var throwing := now < _throw_until
    # locomotion hysteresis: walk/run/sprint thresholds differ entering vs
    # leaving, so speed hovering at a boundary never flickers clips
    if speed > 5.55 or (sprinting and speed > 5.0):
        _loco = "sprint"
    elif _loco == "sprint" and speed > 4.9:
        pass
    elif speed > 3.35:
        _loco = "run"
    elif _loco in ["run", "sprint"] and speed > 2.85:
        _loco = "run"
    elif speed > 0.55:
        _loco = "walk"
    elif _loco == "walk" and speed > 0.38:
        pass
    else:
        _loco = "idle"
    # v0.7.0: reload/throw layer over the lower body whenever stance or
    # movement would make the full-body clip pop (crouch/prone/moving).
    # Joining mid-action (stance/speed changed during a standing reload)
    # starts the overlay at the matching clip fraction, faded in.
    var upper_active: bool = _upper != null and _upper.is_active()
    # v3.1: directional mocap clips are unarmed (arms swing free);
    # a looping ready-pose upper layer keeps the gun shouldered
    # PUBG-style while the legs strafe/backpedal. Reload/throw
    # always pre-empt the loop.
    if _upper and _upper.is_looping() and (reloading or throwing
            or dir_kind == "" or ads or firing or not alive
            or stance not in ["stand", "crouch"]):
        _upper.stop()
        upper_active = false
    if alive and _upper and dir_kind != "" and not ads and not firing \
            and not reloading and not throwing \
            and stance in ["stand", "crouch"]:
        var want_upper := "ready_crouch_walk" if stance == "crouch" else "ready_run"
        if not upper_active or _upper.active_clip() != want_upper:
            _upper.play(want_upper, 0.9, 0.0, 1.0, true)
            upper_active = _upper.is_active()
    if alive and not upper_active and _upper:
        if reloading and (stance != "stand" or speed > 0.6):
            var total_r := maxf(0.2, _reload_until - _reload_started)
            _upper.play(String(_clips.get("Reload", "reload")),
                maxf(0.15, _reload_until - now),
                clampf((now - _reload_started) / total_r, 0.0, 0.95),
                _upper_spine_weight())
            upper_active = _upper.is_active()
        elif throwing and (stance != "stand" or speed > 0.6):
            _upper.play(String(_clips.get("Throw", "throw")),
                maxf(0.15, _throw_until - now),
                clampf(1.0 - (_throw_until - now) / 0.55, 0.0, 0.95),
                _upper_spine_weight())
            upper_active = _upper.is_active()
    if not alive:
        _play_clip("Death", 0.08)
    elif is_vaulting():
        # animation blend: rise on Jump, settle into Land for the second
        # half; procedural pitch/tuck below sells the mantle
        _play_clip("Jump" if _vault_t < 0.55 else "Land", 0.12)
    elif throwing and not upper_active:
        _play_clip("Throw", 0.06)
    elif reloading and stance == "stand" and not upper_active:
        _play_clip("Reload", 0.10)
    elif mode != "remote" and not is_on_floor():
        # jump_loop is not in the clip set: rise on jump_start, then blend
        # into the landing crouch early so the fall never freezes a frame
        if velocity.y > 0.8:
            _play_clip("Jump", 0.10)
        else:
            _play_clip("Land", 0.16)
    elif now < _land_until and stance == "stand" and speed < 3.6:
        _play_clip("Land", 0.07)
    elif sliding:
        # low crouch clip slowed right down; lean-back pose below
        # sells the slide (no dedicated slide mocap in the set)
        _play_clip("CrouchAimWalk" if firing else "CrouchWalk",
            _stance_blend(0.10))
    elif stance == "prone":
        _play_clip("ProneCrawl" if speed > 0.35 else "ProneIdle",
            _stance_blend(0.30))
    elif stance == "crouch":
        if speed > 0.6:
            if ads or firing:
                _play_clip("CrouchAimWalk", _stance_blend(0.14))
            elif dir_kind == "strafe_r":
                _play_clip("CrouchStrafeR", _stance_blend(0.13))
            elif dir_kind == "strafe_l":
                _play_clip("CrouchStrafeL", _stance_blend(0.13))
            elif dir_kind == "back":
                _play_clip("CrouchBack", _stance_blend(0.13))
            else:
                _play_clip("CrouchWalk", _stance_blend(0.15))
        else:
            # PUBG crouch drop is quick (~0.25 s), not a slow sink
            _play_clip("CrouchAimIdle" if (ads or firing) else "CrouchIdle",
                _stance_blend(0.24))
    elif now < _hit_until and speed < 3.4:
        _play_clip("HitReact", 0.05)
    elif firing or ads:
        if _loco == "sprint":
            _play_clip("AimSprint", _stance_blend(0.14))
        elif _loco == "run":
            _play_clip("Run_Shoot", _stance_blend(0.16))
        elif _loco == "walk":
            _play_clip("Walk_Shoot", _stance_blend(0.16))
        else:
            _play_clip("Idle_Shoot", _stance_blend(0.14))
    elif dir_kind == "strafe_r":
        _play_clip("StrafeR", _stance_blend(0.13))
    elif dir_kind == "strafe_l":
        _play_clip("StrafeL", _stance_blend(0.13))
    elif dir_kind == "back":
        _play_clip("BackJog" if speed > 2.6 else "BackWalk",
            _stance_blend(0.14))
    elif _loco == "sprint":
        _play_clip("Sprint", _stance_blend(0.15))
    elif _loco == "run":
        _play_clip("Run_Gun", _stance_blend(0.17))
    elif _loco == "walk":
        _play_clip("Walk", _stance_blend(0.16))
    else:
        _play_clip("Idle", _stance_blend(0.20))
    if _anim:
        # speed_scale keyed on the REAL clip names (aliases never match here)
        var clip := _anim.current_animation
        var want_scale := 1.0
        if clip in ["ready_sprint", "aim_sprint"]:
            want_scale = clampf(speed / 4.1, 0.80, 1.68)
        elif clip in ["ready_run", "aim_run"]:
            want_scale = clampf(speed / 3.35, 0.72, 1.58)
        elif clip in ["ready_walk", "aim_walk"]:
            want_scale = clampf(speed / 1.75, 0.62, 1.62)
        elif clip in ["ready_crouch_walk", "aim_crouch_walk"]:
            want_scale = 0.32 if sliding else clampf(speed / 1.45, 0.62, 1.55)
        elif clip == "prone_crawl":
            want_scale = clampf(speed / 0.95, 0.60, 1.45)
        elif clip == "reload":
            var total := maxf(0.2, _reload_until - _reload_started)
            want_scale = clampf(1.55 / total, 0.45, 1.7)
        elif clip == "throw":
            want_scale = 1.9  # 1.33s clip inside the 0.55s throw window
        elif clip == "jump_start":
            want_scale = 0.9 if is_vaulting() else 1.35
        elif clip == "jump_land":
            want_scale = 1.55 if now < _land_until else 0.55
        elif clip == "hit":
            want_scale = 1.25
        elif clip.begins_with("mocap_walk_") or clip.begins_with("mocap_jog_"):
            want_scale = clampf(speed / 2.1, 0.70, 2.05)
        elif clip.begins_with("mocap_crouch_"):
            want_scale = clampf(speed / 1.35, 0.70, 1.90)
        elif clip == "aim_idle" and ads and not firing:
            want_scale = 0.45  # held aim pose, gentle sway (was near-frozen)
        _speed_scale_smooth = lerpf(_speed_scale_smooth, want_scale, delta * 7.0)
        _anim.speed_scale = _speed_scale_smooth
    # idle life + cloth sway state (breathing/head/blink/springs in LifeRig)
    if stance != _prev_stance_anim or sliding != _prev_sliding_anim:
        _stance_trans_t = 0.0
    _stance_trans_t += delta
    _prev_stance_anim = stance
    _prev_sliding_anim = sliding
    if _life_rig and is_instance_valid(_life_rig):
        _life_rig.set_state(speed, stance, alive, ads or firing)
        _life_rig.set_move_state(Vector2(local_vel.x, local_vel.z),
            sprinting and speed > 5.0)
    # stance is in the clips now (crouch/prone mocap) - no squash/tilt hacks;
    # only peek lean + flinch stay procedural
    _peek_smooth = lerpf(_peek_smooth, peek, delta * 10.0)
    # mocap crouch-directional root sits high; squash keeps the
    # PUBG low crouch silhouette while strafing/backpedalling
    var scale_y_want := 0.88 if (stance == "crouch" and dir_kind != "") else 1.0
    # v3.4 landing squash: knees absorb (body compresses with gun dip)
    if alive and stance == "stand":
        scale_y_want -= clampf(_land_dip * 0.55, 0.0, 0.12)
    elif alive and stance == "crouch" and not sliding:
        scale_y_want -= clampf(_land_dip * 0.35, 0.0, 0.07)
    _model.scale.y = lerpf(_model.scale.y, scale_y_want, delta * 10.0)
    if alive:
        _model.rotation.x = lerpf(_model.rotation.x, -_flinch * 0.08, delta * 8.0)
    # ground alignment: prone clip root sits ~0.22m high (body floated),
    # crouch clip sinks slightly; ease the model to the floor per stance
    var ground_y := 0.0
    if stance == "prone":
        ground_y = -0.20
    elif stance == "crouch":
        ground_y = -0.20 if dir_kind != "" else 0.02
    if not alive:
        ground_y = 0.0
    # child L: vitruvian clips plant toes 2.5-3.8cm under origin
    # (measured idle/walk); lift model so soles sit on the floor
    if alive and _char_id >= 5:
        if stance == "stand":
            ground_y += 0.032
        elif stance == "crouch":
            ground_y += 0.020
    # v3.4: stance-change dip (crouch/prone entry + stand-up push) and
    # stride bob synced to the bob phase so run weight reads in the body
    if alive:
        var trans_env := sin(clampf(_stance_trans_t / 0.38, 0.0, 1.0) * PI)
        ground_y -= 0.045 * trans_env
        if stance == "stand" and speed > 1.2 and is_on_floor() and not sliding:
            ground_y += absf(cos(_bob_phase)) * 0.022 * clampf(speed / 5.5, 0.0, 1.0)
    if alive:
        _model.position.y = lerpf(_model.position.y, ground_y, delta * 7.0)
    var lean := -_peek_smooth * (0.10 if stance == "prone" else 0.28)  # ~16 deg peek (v1.3)
    # movement lean (PUBG feel): roll into strafes, pitch into sprint.
    # v3.1: stronger strafe roll + hips/torso twist toward travel so a
    # sideways run reads as a strafe, not a forward run sliding sideways.
    if alive and stance in ["stand", "crouch"]:
        lean += clampf(local_vel.x * 0.026, -0.14, 0.14)
    # v3.4 turn lean: roll into a fast turn (stronger at speed), plus a
    # small stride-synced roll so the run counter-rotation reads
    if alive and delta > 0.0001:
        var yaw_rate := clampf(wrapf(yaw - _prev_yaw_anim, -PI, PI) / delta,
            -6.0, 6.0)
        var turn_want := clampf(yaw_rate * 0.065, -0.20, 0.20) \
            * (0.35 + 0.65 * clampf(speed / 4.5, 0.0, 1.0))
        if stance == "prone" or ads:
            turn_want *= 0.3
        _turn_lean = lerpf(_turn_lean, turn_want, delta * 7.0)
    _prev_yaw_anim = yaw
    if alive:
        lean += _turn_lean
        if stance == "stand" and speed > 1.2 and is_on_floor() and not sliding:
            lean += sin(_bob_phase) * 0.020 * clampf(speed / 5.5, 0.0, 1.0)
    if alive:
        _model.rotation.z = lerpf(_model.rotation.z, lean, delta * 8.0)
        var twist := 0.0
        if stance == "stand" and not ads and speed > 0.6:
            twist = clampf(local_vel.x * 0.050, -0.24, 0.24)
        _model.rotation.y = lerpf(_model.rotation.y, twist, delta * 7.0)
    if alive and stance == "stand" and is_on_floor():
        var pitch_lean := clampf(-local_vel.z * 0.011, -0.055, 0.075)
        pitch_lean += clampf(_land_dip * 0.85, 0.0, 0.16)  # v3.4 land pitch
        if sprinting and speed > 5.0:
            pitch_lean = 0.145  # PUBG sprint: clear forward drive lean
        _model.rotation.x = lerpf(_model.rotation.x,
            -_flinch * 0.08 - pitch_lean, delta * 6.0)
    # v5.0: sliding syncs over LAN (apply_remote_stance); the speed
    # inference stays as a fallback for a crouched remote whose slide
    # packet has not landed yet.
    var slide_pose := sliding or (mode == "remote" \
        and stance == "crouch" and speed > 4.6)
    _slide_pose_w = move_toward(_slide_pose_w,
        1.0 if (slide_pose and alive) else 0.0,
        delta * (6.0 if slide_pose else 4.5))
    if _slide_pose_w > 0.02 and alive:
        # AW slide pose (Omer point 8, PUBG): smoothstep-eased weight
        # (enter/exit pop nahi), hips gehre, torso peeche lean + halka
        # twist; legs dono aage IK mein (lead extended, trail bent
        # aage -- pehle trail peeche tuck tha, PUBG slide aisa nahi).
        var w := _slide_pose_w
        w = w * w * (3.0 - 2.0 * w)
        _model.position.y = lerpf(_model.position.y,
            lerpf(ground_y, -0.36, w), delta * 9.0)
        _model.rotation.x = lerpf(_model.rotation.x, 0.74 * w, delta * 9.0)
        _model.rotation.z = lerpf(_model.rotation.z, 0.14 * w, delta * 9.0)
        _model.rotation.y = lerpf(_model.rotation.y, 0.18 * w, delta * 8.0)
    if is_vaulting():
        # mantle pitch: lean over the obstacle, deepest mid-vault; climb
        # leans less (hands plant, body rises more upright). Sideways
        # vault rolls toward the obstacle instead (facing is kept).
        var vb := sin(clampf(_vault_t, 0.0, 1.0) * PI)
        if _vault_sideways:
            _model.rotation.x = -0.10 * vb
            _model.rotation.z = _vault_side_sign * 0.34 * vb
        else:
            _model.rotation.x = -(0.20 if _vault_kind == "climb" else 0.36) * vb
        # mantle dip: the arc lifts the capsule over the top, but the
        # visible body must stay low enough for the planted palms to
        # reach the ledge (shoulder ~0.5 m above it at mid-vault);
        # tucked legs + pitch sell the clearance instead of height
        # 1.40 = shoulder height above origin in the Jump clip frame
        var dip := clampf(_vault_ledge.y + 0.60
            - (global_position.y + 1.40), -0.85, -0.05)
        _model.position.y = dip * vb
    # v1.3 sprint gun-lowered: muzzle drops ~24 deg + gun sinks while
    # sprinting (PUBG carry), blends back up when sprint breaks
    var lower_want := 1.0 if (alive and not reloading and not throwing
        and ((sprinting and speed > 5.0) or is_vaulting())) else 0.0
    _sprint_lower = move_toward(_sprint_lower, lower_want, delta * 5.5)
    # v1.7 landing dip envelope (all modes: bots' guns dip too)
    _land_dip_target = lerpf(_land_dip_target, 0.0, delta * 5.0)
    _land_dip = move_toward(_land_dip, _land_dip_target, delta * 1.6)
    var data := Weapons.get_data(weapon_id)
    var ads_rate := 1.0 / maxf(0.05, float(data["ads_time"]) * float(attach_fx().get("ads_time_mult", 1.0)))
    var ads_want := 1.0 if (ads and now >= _switch_until) else 0.0
    # ADS-out is ~1.5x faster than ADS-in (PUBG); blend drives FOV,
    # spring length and the scope overlay so they stay in sync.
    _ads_blend = move_toward(_ads_blend, ads_want,
        delta * ads_rate * (1.0 if ads_want > _ads_blend else 1.5))
    _equip_t = maxf(0.0, _equip_t - delta)
    var fpp := bool(GS.settings.get("fpp", false)) and mode == "human"
    _bob_phase += delta * speed * 1.9
    if not alive:
        _update_death(delta)
        _update_foot_ik(delta, speed)
        return
    if fpp or _skel == null or _bone_rh < 0:
        _align_gun_viewmodel(delta, speed)
    else:
        _align_gun_hands(delta, speed, firing, reloading, throwing, now)
    _update_stow(delta, speed)
    # kick / reload dip / equip raise on the inner node
    var dip := 0.0
    var dip_rot := 0.0
    var dip_roll := 0.0
    var dip_z := 0.0
    if reloading:
        var total := maxf(0.1, _reload_until - _reload_started)
        var phase := clampf((now - _reload_started) / total, 0.0, 1.0)
        var curve := sin(phase * PI)
        # full/overlay reload clip already moves the gun via the hands;
        # the procedural accent is class-shaped (v1.7): mag guns tilt
        # and dip, the double-barrel dips once per shell, bolt guns
        # roll + travel back on the bolt stroke and snap home.
        var amt := 0.6 if (stance == "stand" or (_upper and _upper.is_active())) else 1.0
        var kind := String(data.get("kind", "AR"))
        if kind == "Shotgun":
            # break-open snap, then one loading dip per shell (mag 2)
            dip_rot = sin(clampf(phase / 0.14, 0.0, 1.0) * PI) * 0.35 * amt
            var shells := maxi(1, int(data.get("mag", 2)))
            var sp := clampf((phase - 0.10) / 0.82, 0.0, 0.999)
            var shell_curve := sin(fmod(sp * float(shells), 1.0) * PI)
            dip = shell_curve * 0.13 * amt
            dip_rot += shell_curve * 0.22 * amt
            dip_roll = -shell_curve * 0.55 * amt  # loading side rolls up
        elif kind == "Sniper":
            # bolt stroke: lift+pull (roll, travel toward shooter),
            # hold, then push home with a snap at the end
            var stroke := 0.0
            if phase < 0.42:
                stroke = sin(clampf((phase - 0.10) / 0.32, 0.0, 1.0) * PI * 0.5)
            elif phase < 0.62:
                stroke = 1.0
            else:
                stroke = 1.0 - sin(clampf((phase - 0.62) / 0.30, 0.0, 1.0) * PI * 0.5)
            dip = curve * 0.07 * amt
            dip_rot = curve * 0.20 * amt
            dip_roll = stroke * 0.50 * amt
            dip_z = stroke * 0.10 * amt
        else:
            dip = curve * 0.16 * amt
            dip_rot = curve * 0.40 * amt
            dip_roll = curve * (0.55 if kind == "LMG" else 0.38) * amt
            dip_z = curve * 0.035 * amt
    _update_reload_prop(reloading, now)
    var raise := sin(clampf(_equip_t / maxf(0.05, _equip_total), 0.0, 1.0) * PI * 0.5)
    # v1.7 sprint sway: the lowered gun swings side to side with the
    # stride (TPP hands path; FPP gets the same in the view-model)
    var sway_x := sin(_bob_phase) * 0.046 * _sprint_lower
    var sway_y := absf(cos(_bob_phase)) * 0.028 * _sprint_lower
    _gun_kick.position = Vector3(sway_x, -dip - raise * 0.22
        - _sprint_lower * 0.055 - _land_dip * 0.35 + sway_y,
        _kick_visual * 0.55 + dip_z)
    # muzzle-down sprint carry (TPP hands path) + landing muzzle dip
    _gun_kick.rotation.x = (dip_rot + raise * 0.7 + _kick_visual * 1.6
        + _sprint_lower * (0.42 + sin(_bob_phase) * 0.075) + _land_dip * 1.15)
    _gun_kick.rotation.z = dip_roll + sin(_bob_phase) * 0.16 * _sprint_lower
    _update_foot_ik(delta, speed)

## v1.5 hand IK, applied right before draw (after AnimationPlayer):
## vault palms on the ledge, otherwise the left support hand on the
## fore-grip. Analytic solver in CharacterLook (SkeletonIK3D no-op here).
func _apply_hand_ik() -> void:
    if _skel == null or not alive or _model == null or not _model.visible:
        return
    if is_vaulting() and _plant_weight > 0.01:
        _apply_vault_leg_tuck()
    elif _slide_pose_w > 0.02 and stance != "prone":
        # v3.4 legs-forward slide: lead foot spears ahead low, trail
        # foot tucks bent behind; pole forward keeps knees up
        # legs spear along the TRAVEL direction (strafe/cover slides
        # face the enemy, not the slide); remote inference has no
        # synced slide dir, so it falls back to facing.
        var fwd := _slide_dir if sliding else -global_transform.basis.z
        fwd.y = 0.0
        fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
        var rgt := Vector3(-fwd.z, 0, fwd.x)
        var pole := fwd + Vector3.UP * 0.55
        CharacterLook.solve_leg_ik(_skel, "Left",
            global_position + fwd * 0.95 - rgt * 0.16 + Vector3.UP * 0.08,
            _slide_pose_w * 0.9, pole)
        # AW: trail leg bhi AAGE bent (PUBG slide), peeche tuck nahi
        CharacterLook.solve_leg_ik(_skel, "Right",
            global_position + fwd * 0.42 + rgt * 0.24 + Vector3.UP * 0.16,
            _slide_pose_w * 0.9, pole)
    if mode == "human" and bool(GS.settings.get("fpp", false)):
        return
    var facing := -global_transform.basis.z
    facing.y = 0.0
    var right_vec := global_transform.basis.x
    right_vec.y = 0.0
    if is_vaulting() and _plant_weight > 0.01:
        if _plant_l != Vector3.INF:
            CharacterLook.solve_arm_ik(_skel, "Left", _plant_l,
                _plant_weight, -right_vec * 0.55 + Vector3.DOWN - facing * 0.55)
        elif _ik_target:
            CharacterLook.solve_arm_ik(_skel, "Left",
                _ik_target.global_position, _ik_amount,
                -right_vec * 0.55 + Vector3.DOWN - facing * 0.55)
        if _plant_r != Vector3.INF:
            CharacterLook.solve_arm_ik(_skel, "Right", _plant_r,
                _plant_weight, right_vec * 0.55 + Vector3.DOWN - facing * 0.55)
    elif _ik_target and _ik_amount > 0.03:
        CharacterLook.solve_arm_ik(_skel, "Left",
            _ik_target.global_position, _ik_amount,
            -right_vec * 0.55 + Vector3.DOWN - facing * 0.55)
    # v5.7 carry pose: right hand planted EXACT on the grip point,
    # then wrist wrapped around the grip (orient_hand_on_gun); left
    # wrist wraps the fore-grip whenever its IK is planted.
    # Child AF: full weight -- the solver blends from the CLIP hand
    # every frame (anim re-poses first), so 0.98 permanently left
    # 2% of the clip-to-grip distance as a gap; the envelope is
    # _carry_w's own smoothing, no second discount needed.
    if _carry_hand_w > 0.03 and not is_vaulting() \
            and _slide_pose_w <= 0.02:
        CharacterLook.solve_arm_ik(_skel, "Right",
            to_global(_carry_hand_local), _carry_hand_w,
            right_vec * 0.55 + Vector3.DOWN - facing * 0.55)
    if _gun_mount and not is_vaulting() and _slide_pose_w <= 0.02:
        var gun_basis_w := _gun_mount.global_transform.basis \
            .orthonormalized()
        if _wrist_r_w > 0.03:
            CharacterLook.orient_hand_on_gun(_skel, "Right",
                gun_basis_w, _wrist_r_w,
                "handle" if Weapons.get_data(weapon_id).get(
                    "kind", "") == "Melee" else "grip")
        if _wrist_l_w > 0.03:
            CharacterLook.orient_hand_on_gun(_skel, "Left",
                gun_basis_w, _wrist_l_w)

## v1.6 mantle leg tuck: the dip that lets the palms reach the ledge
## drops the Jump-clip legs through the obstacle. Pull both feet up to
## just over the top edge (world-fixed, like the palm plants) with
## knees pole-forward, on the same plant envelope. Sideways vault:
## obstacle-side foot steps over, far foot trails clear behind.
func _apply_vault_leg_tuck() -> void:
    var dir := _vault_dir
    dir.y = 0.0
    dir = dir.normalized() if dir.length() > 0.01 else Vector3(0, 0, -1)
    var lateral := Vector3(-dir.z, 0, dir.x)  # right of travel
    var pole := dir + Vector3.UP * 0.35
    var w := _plant_weight
    if _vault_sideways:
        var over := _vault_ledge + dir * 0.12 + Vector3(0, 0.26, 0)
        var trail := _vault_ledge - dir * 0.58 \
            - lateral * _vault_side_sign * 0.18 + Vector3(0, -0.30, 0)
        if _vault_side_sign > 0.0:
            CharacterLook.solve_leg_ik(_skel, "Right", over, w, pole)
            CharacterLook.solve_leg_ik(_skel, "Left", trail, w, pole)
        else:
            CharacterLook.solve_leg_ik(_skel, "Left", over, w, pole)
            CharacterLook.solve_leg_ik(_skel, "Right", trail, w, pole)
    else:
        CharacterLook.solve_leg_ik(_skel, "Left",
            _vault_ledge + dir * 0.06 - lateral * 0.17
            + Vector3(0, 0.24, 0), w, pole)
        CharacterLook.solve_leg_ik(_skel, "Right",
            _vault_ledge + dir * 0.06 + lateral * 0.17
            + Vector3(0, 0.24, 0), w, pole)

## v1.5 vault hands: palms plant on the ledge (world-fixed targets, so
## the hands stay put while the body passes over), gun drops to a hip
## carry instead of following the right hand onto the obstacle.
## Sideways vault plants only the obstacle-side hand; the gun hand and
## fore-grip IK keep working. FPP never reaches here (viewmodel path).
func _align_vault_hands(delta: float) -> void:
    var pts := CharacterLook.vault_plant_points(_vault_ledge, _vault_dir,
        _vault_sideways, _vault_side_sign)
    var w := CharacterLook.vault_plant_weight(clampf(_vault_t, 0.0, 1.0))
    var left: Vector3 = pts["left"]
    var right: Vector3 = pts["right"]
    # hip carry: muzzle down-forward, clear of the planted hands
    var carry := Vector3(0.24, 1.02, -0.16)
    if _vault_sideways and _vault_side_sign > 0.0:
        carry.x = -0.10  # gun swings to the free (left) side
    _gun_mount.position = _gun_mount.position.lerp(carry, delta * 12.0)
    _gun_mount.rotation = Vector3(-0.55, 0.0, 0.0)  # muzzle down
    _plant_l = left
    _plant_r = right
    _plant_weight = w * 0.97
    _ik_amount = lerpf(_ik_amount, 0.72, delta * 14.0)
    if _ik_target:
        # fore-grip target kept fresh for the non-planting hand
        _ik_target.global_position = _gun_mount.global_transform * \
            Vector3(0.0, Weapons.fore_y_off(weapon_id), -_fore_dist) \
            - CharacterLook.palm_offset("Left",
                _gun_mount.global_transform.basis.orthonormalized())

## TPP/bot/remote: gun grip sits in the right hand, barrel along the
## right->left hand line (both hands on the gun in ready/carry), blending
## toward the aim direction in ADS/fire while left-arm IK keeps the
## support hand planted on the fore-grip.
func _align_gun_hands(delta: float, speed: float, firing: bool,
        reloading: bool, throwing: bool, now: float) -> void:
    if is_vaulting():
        _align_vault_hands(delta)
        return
    _plant_weight = 0.0
    _plant_l = Vector3.INF
    _plant_r = Vector3.INF
    var rh := _hand_local(_bone_rh)
    var lh := _hand_local(_bone_lh)
    var aim_dir := Vector3(0.0, sin(pitch), -cos(pitch))
    var grip := lh if throwing else rh
    var hand_vec := lh - rh
    var hand_dir := aim_dir
    if hand_vec.length() > 0.12 and hand_vec.length() < 0.55:
        hand_dir = hand_vec.normalized()
    var blend := clampf(_ads_blend * 0.82 + (0.35 if firing else 0.0), 0.0, 0.92)
    var kind0 := String(Weapons.get_data(weapon_id).get("kind", "AR"))
    if kind0 == "Pistol":
        # single-hand point in ADS/fire; idle keeps the carry preset
        blend = clampf(blend + 0.30 * maxf(_ads_blend,
            1.0 if firing else 0.0), 0.0, 0.95)
    if stance == "prone" and speed <= 0.35:
        blend = 0.92  # prone hands are side by side; gun points at aim
    elif stance == "prone":
        blend = 1.0
    elif throwing or reloading:
        blend = 0.25
    # v5.7 PUBG carry preset per weapon class (child H, Weapons.
    # hold_preset; char space z=forward -> player local z mirrored):
    # AR stand ready / run chest / sprint lowered (child C), heavy
    # classes (LMG/sniper) lower, LMG sprint near stick-down, pistol
    # + melee single-hand grip point at the right side. ADS/fire
    # blend (above) takes the gun from carry onto the aim line.
    var preset := Weapons.hold_preset(weapon_id)
    var carry_on := stance == "stand" and not reloading \
        and not throwing
    _carry_w = move_toward(_carry_w, 1.0 if carry_on else 0.0,
        delta * 6.0)
    var t_run := smoothstep(0.8, 4.5, speed)
    var sd: Vector3 = preset["stand_dir"]
    var rd: Vector3 = preset["run_dir"]
    var carry_dir := Vector3(sd.x, sd.y, -sd.z).slerp(
        Vector3(rd.x, rd.y, -rd.z), t_run).normalized()
    var sh: Vector3 = preset["stand_hand"]
    var rh2: Vector3 = preset["run_hand"]
    var carry_grip := Vector3(sh.x, sh.y, -sh.z).lerp(
        Vector3(rh2.x, rh2.y, -rh2.z), t_run)
    if sprinting and speed > 5.0:
        var t_spr := clampf((speed - 5.0) / 1.2, 0.0, 1.0)
        var spd: Vector3 = preset["sprint_dir"]
        var sph: Vector3 = preset["sprint_hand"]
        carry_dir = carry_dir.slerp(
            Vector3(spd.x, spd.y, -spd.z).normalized(), t_spr)
        carry_grip = carry_grip.lerp(
            Vector3(sph.x, sph.y, -sph.z), t_spr)
    carry_grip.y += absf(cos(_bob_phase)) * 0.020 * t_run
    carry_dir.y += sin(_bob_phase) * 0.020 * t_run
    carry_dir = carry_dir.normalized()
    var cw := _carry_w * (1.0 - blend)
    var base_dir := hand_dir.slerp(carry_dir, cw)
    var dir := base_dir.slerp(aim_dir, blend).normalized()
    if dir.length() < 0.5:
        dir = aim_dir
    var z_axis := -dir
    var cu: Vector3 = preset["carry_up"]
    var up_hint := Vector3.UP.lerp(
        Vector3(cu.x, cu.y, -cu.z).normalized(), cw)
    var y_axis := up_hint - z_axis * up_hint.dot(z_axis)
    if y_axis.length() < 0.05:
        y_axis = Vector3.UP - z_axis * z_axis.y
    y_axis = y_axis.normalized()
    var x_axis := y_axis.cross(z_axis).normalized()
    var basis := Basis(x_axis, y_axis, z_axis)
    if absf(_peek_smooth) > 0.01:
        basis = Basis(dir, -_peek_smooth * 0.20) * basis  # gun rolls with peek lean
    if _life_rig and is_instance_valid(_life_rig):
        # v5.7 carry grip wrap: firmer finger curl on grip hands
        # (right index stays loose on trigger per LifeRig spec);
        # single-hand classes: left hangs with natural curl
        var r_curl := 1.50 if kind0 in ["Pistol", "Melee"] else 1.38
        _life_rig.set("grip_right", lerpf(1.0, r_curl, cw))
        # child AQ: melee index wraps the handle (trigger-loose
        # index is for guns only)
        _life_rig.set("grip_index_right",
            1.45 if kind0 == "Melee" else 1.0)
        _life_rig.set("grip_left", lerpf(1.0,
            1.38 if bool(preset["two_hand"]) else 0.30, cw))
    _wrist_r_w = 0.0 if throwing else maxf(cw,
        0.88 if kind0 in ["Pistol", "Melee"] else 0.72) \
        if alive and stance != "prone" else 0.0
    _wrist_l_w = _ik_amount if bool(preset["two_hand"]) \
        and not reloading and not throwing else 0.0
    var grip_pos := grip.lerp(carry_grip, cw)
    # child AM palm offset: IK target is the WRIST, grip_pos is
    # where the PALM centre belongs -- plant the wrist one palm
    # length back along the wrap axes (basis here is player-local,
    # palm_offset returns the same space). Gun placement itself
    # is untouched, so ADS/sight alignment cannot shift.
    _carry_hand_local = grip_pos - CharacterLook.palm_offset(
        "Right", basis,
        "handle" if kind0 == "Melee" else "grip")
    _carry_hand_w = cw
    _gun_mount.transform = Transform3D(basis,
        grip_pos - dir * 0.018 + Vector3(0.0, 0.004, 0.0))  # palm into grip
    # support-hand IK onto the fore-grip. v4.1 hold rules: heavy guns
    # (LMG/sniper/shotgun/crossbow/DMR) always two-hand firm; pistol
    # and melee are single-hand (left arm free, right index on trigger
    # via the LifeRig grip pose in character_look.gd).
    var kind := String(Weapons.get_data(weapon_id).get("kind", "AR"))
    var ik_want := 0.72  # v1.3 firmer fore-grip plant (natural elbow)
    if cw > 0.5:
        # child AF: 1.0, not 0.96 -- solver blends from the clip hand
        # each frame, so 0.96 left a permanent 4% gap (Viper lh_fore
        # measured 0.044 m). _ik_amount's own lerp is the envelope.
        ik_want = 1.0  # carry: support hand exact on the fore point
    if kind in ["LMG", "Sniper", "Shotgun", "Crossbow", "DMR"]:
        ik_want = maxf(ik_want, 0.98)
    elif kind in ["Pistol", "Melee"]:
        ik_want = 0.0
    if reloading and _reload_prop and _reload_prop.visible:
        ik_want = 0.85  # v3.1 support hand carries the mag/shell
    elif not alive or reloading or throwing or (stance == "prone" and speed > 0.35):
        ik_want = 0.0
    elif kind in ["Pistol", "Melee"]:
        ik_want = 0.0
    elif ads or firing or stance == "prone":
        ik_want = maxf(ik_want, 0.97)  # child AF: was 0.92 (8% gap)
    _ik_amount = lerpf(_ik_amount, ik_want, delta * 9.0)
    # v1.6 fix: this was guarded by the legacy _ik (always null since the
    # analytic solver replaced SkeletonIK3D), so the fore-grip target
    # never moved off the player origin and the support hand was pulled
    # toward the feet instead of the fore-grip.
    if _ik_target:
        if reloading and _reload_prop and _reload_prop.visible:
            _ik_target.global_position = _reload_prop.global_position
        else:
            # child AM: support wrist one palm length back from
            # the fore-grip point, palm centre on the handguard
            _ik_target.global_position = _gun_mount.global_transform * \
                Vector3(0.0, Weapons.fore_y_off(weapon_id), -_fore_dist) \
                - CharacterLook.palm_offset("Left",
                    _gun_mount.global_transform.basis.orthonormalized())

## v3.1 reload prop travel on the reload phase curve. Mag guns:
## old mag gun->pouch (0.08-0.30), grab (hidden at pouch), new mag
## pouch->mag-well (0.52-0.80), seated. Shotgun: one shell per
## missing-shell cycle pouch->breech. Sniper: brass round to the
## breech while the bolt is back. Fitted ext-mag mesh hides while
## the mag is out of the gun.
func _update_reload_prop(reloading: bool, now: float) -> void:
    if _reload_prop == null:
        return
    if not reloading or not alive:
        if _reload_prop.visible:
            _hide_reload_prop()
        return
    var total := maxf(0.1, _reload_until - _reload_started)
    var phase := clampf((now - _reload_started) / total, 0.0, 1.0)
    var kind := String(Weapons.get_data(weapon_id).get("kind", "AR"))
    if _reload_prop_kind != kind:
        _set_reload_prop(kind)
    var pouch := Vector3(-0.24, 0.88, 0.02)
    var well := pouch
    if _gun_mount:
        var well_local := Vector3(0.0, -0.17, -0.06)
        if kind == "Shotgun":
            well_local = Vector3(0.0, -0.05, -0.02)
        elif kind == "Sniper":
            well_local = Vector3(0.0, 0.02, 0.02)
        well = to_local(_gun_mount.global_transform * well_local)
    var pos := pouch
    var show := true
    if kind == "Shotgun":
        var shells := maxi(1, mag_size(weapon_id)
            - maxi(0, _reload_ammo_left))
        var sp := clampf((phase - 0.08) / 0.84, 0.0, 0.999)
        var cyc := fmod(sp * float(shells), 1.0)
        var k := smoothstep(0.15, 0.75, cyc)
        pos = pouch.lerp(well, k)
        pos.y += sin(k * PI) * 0.10
        _reload_prop.rotation = Vector3(1.2 - k * 0.9, 0.0, 0.25)
    elif kind == "Sniper":
        var k2 := smoothstep(0.30, 0.62, phase)
        pos = pouch.lerp(well, k2)
        pos.y += sin(k2 * PI) * 0.08
        show = phase > 0.16 and phase < 0.72
        _reload_prop.rotation = Vector3(1.35, 0.0, 0.15)
    else:
        if phase < 0.08:
            pos = well
        elif phase < 0.30:
            var k3 := smoothstep(0.08, 0.30, phase)
            pos = well.lerp(pouch, k3)
            pos.y += sin(k3 * PI) * 0.06
        elif phase < 0.52:
            pos = pouch
            show = phase > 0.44  # hand dips into pouch, new mag out
        elif phase < 0.80:
            var k4 := smoothstep(0.52, 0.80, phase)
            pos = pouch.lerp(well, k4)
            pos.y += sin(k4 * PI) * 0.09
        else:
            pos = well
            show = phase < 0.86
        _set_gun_mag_visible(phase < 0.14 or phase >= 0.80)
        _reload_prop.rotation = Vector3(0.18, 0.0, 0.30)
    _reload_prop.visible = show
    _reload_prop.position = pos

## FPP view-model: camera-centred gun with bob/sway (hands not visible).
func _align_gun_viewmodel(delta: float, speed: float) -> void:
    if _ik:
        _ik.interpolation = 0.0
    _ik_amount = 0.0
    var eye_h := _eye_h_smooth  # v1.7: glides with stance transitions
    var hip := Vector3(0.34 + _peek_smooth * 0.10,
        minf(1.36, eye_h - 0.24) - _sprint_lower * 0.13, -0.30)
    var aimed := Vector3(0.0, eye_h - 0.05, -0.46)
    var mount_pos := hip.lerp(aimed, _ads_blend)
    var bob_amt := clampf(speed / 5.0, 0.0, 1.0) * (1.0 - _ads_blend * 0.8)
    # v1.7: sprint sway is wider + rolls with the stride (figure-8)
    mount_pos.x += sin(_bob_phase) * 0.011 * bob_amt * (1.0 + _sprint_lower * 1.7)
    mount_pos.y += absf(cos(_bob_phase)) * 0.013 * bob_amt * (1.0 + _sprint_lower * 0.9)
    mount_pos.x += clampf(_look_vel.x * 0.012, -0.05, 0.05) * (1.0 - _ads_blend * 0.6)
    mount_pos.y += clampf(_look_vel.y * 0.010, -0.04, 0.04) * (1.0 - _ads_blend * 0.6)
    _gun_mount.position = _gun_mount.position.lerp(mount_pos, delta * 14.0)
    _gun_mount.rotation = Vector3(pitch * (0.35 + 0.65 * _ads_blend)
        + _kick_visual * 0.8 + _sprint_lower * 0.42 + _land_dip * 1.15, 0.0,
        -_peek_smooth * 0.20 + sin(_bob_phase) * 0.055 * _sprint_lower)

func _update_camera(delta: float) -> void:
    if mode != "human" or _camera == null:
        return
    # look velocity for weapon sway
    if delta > 0.0:
        _look_vel = _look_vel.lerp(Vector2(
            wrapf(yaw - _prev_yaw, -PI, PI) / delta,
            (pitch - _prev_pitch) / delta), delta * 10.0)
    _prev_yaw = yaw
    _prev_pitch = pitch
    var target_h := 1.58
    if sliding: target_h = 0.92  # v3.1 slide camera dip (below crouch)
    elif stance == "crouch": target_h = 1.12
    elif stance == "prone": target_h = 0.55
    # Camera height setting (v0.8.0 proper hook; was a hud.gd offset):
    # raises/lowers the rig itself, stance heights stay relative.
    target_h = maxf(0.35, target_h + clampf(
        float(GS.settings.get("camera_height", 0.0)), -0.3, 0.5))
    # v1.7 stance glide: constant-rate eye travel (crouch ~0.23 s,
    # prone ~0.45 s, rising a touch slower) instead of an exp lerp
    # whose first frame steps hardest right when the clip starts
    var eye_rate := EYE_RATE_DOWN if target_h < _eye_h_smooth else EYE_RATE_UP
    _eye_h_smooth = move_toward(_eye_h_smooth, target_h, delta * eye_rate)
    _shake = lerpf(_shake, 0.0, delta * 6.0)
    var bob_y := absf(cos(_bob_phase)) * 0.019 * clampf(
        Vector2(velocity.x, velocity.z).length() / 6.0, 0.0, 1.0) * (1.0 - _ads_blend)
    _cam_rig.position.y = _eye_h_smooth
    _cam_rig.position.x = _peek_smooth * 0.38
    # v2.3 scoped sway + breath hold (4x/8x only; red-dot/2x stay steady
    # like PUBG). Figure-8 breath cycle scaled by ADS blend and stance;
    # hold Sprint while scoped to hold breath (sprint itself needs move
    # input, so this never fights locomotion). Sway moves the real aim:
    # shots leave along the camera axis.
    var scoped := ads and Weapons.scope_bucket(weapon_id,
        attach_selection(weapon_id)) in ["4x", "8x"]
    holding_breath = false
    if scoped and _ads_blend > 0.5:
        _sway_t += delta
        var want_hold := (Input.is_action_pressed("sprint")
            or touch_sprint) and _exhale_t <= 0.0
        if want_hold and _breath_left > 0.0:
            holding_breath = true
            _breath_left -= delta
            if _breath_left <= 0.0:
                _exhale_t = Weapons.EXHALE_TIME  # forced exhale
        else:
            _breath_left = minf(Weapons.BREATH_HOLD_MAX,
                _breath_left + delta * 0.8)
        _exhale_t = maxf(0.0, _exhale_t - delta)
        var mult := Weapons.BREATH_SWAY_MULT if holding_breath else \
            (Weapons.EXHALE_SWAY_MULT if _exhale_t > 0.0 else 1.0)
        var stance_mult := 0.45 if stance == "prone" else \
            (0.7 if stance == "crouch" else 1.0)
        var move_mult := 1.0 + clampf(Vector2(velocity.x,
            velocity.z).length() / 2.35, 0.0, 1.0) * 0.8
        var ph := _sway_t * TAU / Weapons.SWAY_PERIOD
        var amp := _ads_blend * mult * stance_mult * move_mult
        _sway_pitch = sin(ph) * Weapons.SWAY_PITCH * amp
        _sway_yaw = sin(ph * 0.5) * Weapons.SWAY_YAW * amp
    else:
        _sway_pitch = lerpf(_sway_pitch, 0.0, delta * 8.0)
        _sway_yaw = lerpf(_sway_yaw, 0.0, delta * 8.0)
        _breath_left = minf(Weapons.BREATH_HOLD_MAX,
            _breath_left + delta * 0.8)
        _exhale_t = maxf(0.0, _exhale_t - delta)
    breath_frac = clampf(_breath_left / Weapons.BREATH_HOLD_MAX, 0.0, 1.0)
    # v3.1 free-look orbit: held = stays, released = springs back to
    # behind-the-aim; fire/ADS snaps it home so the shot axis is honest
    if not cam_orbit_held:
        var rate := 20.0 if (touch_fire or ads or mouse_fire_held()) else 6.5
        cam_orbit = cam_orbit.lerp(Vector2.ZERO, 1.0 - exp(-delta * rate))
        if cam_orbit.length() < 0.001:
            cam_orbit = Vector2.ZERO
    rotation.y = yaw + _sway_yaw
    _spring.rotation.x = pitch + _kick_visual + _sway_pitch + cam_orbit.y
    var data := Weapons.get_data(weapon_id)
    var fpp := bool(GS.settings.get("fpp", false))
    _model.visible = not fpp
    # v2.5 PUBG TPP framing: 2.85 m hip / 1.35 m ADS, character sits
    # left-of-centre and fills ~40% of frame height (was 3.6/1.45).
    var hip_len := 0.05 if fpp else 2.85
    var ads_len := 0.05 if fpp else 1.35
    _spring.spring_length = lerpf(hip_len, ads_len, _ads_blend)
    # v1.1 TPP clip fix: the shoulder x-offset is NOT spring-tested, so
    # backed against a wall the lens slid sideways into the body. Pull
    # the offset in as the spring compresses, and hide the model only
    # when the spring is crushed almost onto the rig (PUBG-style), so
    # the camera never renders the inside of the head/backpack.
    var hit_len := _spring.get_hit_length()
    var room := clampf(hit_len / 2.4, 0.0, 1.0) if not fpp else 0.0
    if not fpp:
        _model.visible = hit_len > 0.85
    # v2.3: fully scoped (4x/8x, overlay up) = through-the-optic view;
    # the TPP body/gun otherwise fills the scope window as a silhouette.
    var through_scope := ads and _ads_blend > 0.8 and Weapons.scope_bucket(
        weapon_id, attach_selection(weapon_id)) in ["4x", "8x"]
    if through_scope:
        _model.visible = false
    if _gun_mount:
        _gun_mount.visible = not through_scope
    var base_fov := float(GS.settings.get("fov", 72.0))
    var hip_fov := base_fov + (6.0 if sprinting and not ads else 0.0) \
        + (4.0 if sliding else 0.0)  # sprint/slide FOV kick
    # v2.3: FOV follows the ADS blend (per-gun ads_time) instead of its
    # own exp lerp, which finished in ~0.23 s for every gun and left
    # the sniper zoom done long before the gun/scope arrived.
    _camera.fov = lerpf(_camera.fov, lerpf(hip_fov,
        Weapons.zoom_fov(weapon_id, attach_selection(weapon_id)),
        _ads_blend), delta * 22.0)
    # AY: shoulder offset _cam_offset par hai (spring camera ki
    # position overwrite karta tha); peek bhi yahi se judta hai.
    # ADS mein offset kam (0.62 -> 0.34): zoom FOV par poora 0.62
    # character ko screen kinare par dhakel deta tha (measured
    # head_x=69/1280); 0.34 par character lower-left wazeh, crosshair
    # bilkul saaf.
    var shoulder := lerpf(0.62, 0.34, _ads_blend)
    _cam_offset.position.x = lerpf(_cam_offset.position.x,
        ((0.0 if fpp else shoulder) + _peek_smooth * 0.55)
            * (0.25 + 0.75 * room),
        delta * 14.0)
    # v2.5 aim-feel curve: fast flicks get a small weighted lag on the
    # lens only (body yaw/pitch stay 1:1 with input, fine aim exact);
    # the residual decays exponentially, capped so shots stay honest.
    var flick := clampf(_look_vel.length() / 6.0, 0.0, 1.0)
    _cam_lag = _cam_lag.lerp(Vector2.ZERO, delta * (16.0 - flick * 7.0))
    _cam_lag.x = clampf(_cam_lag.x - wrapf(yaw - _prev_yaw_lag, -PI, PI)
        * 0.16 * flick, -0.055, 0.055)
    _cam_lag.y = clampf(_cam_lag.y - (pitch - _prev_pitch_lag)
        * 0.16 * flick, -0.04, 0.04)
    _prev_yaw_lag = yaw
    _prev_pitch_lag = pitch
    _cam_rig.rotation.y = _cam_lag.x + cam_orbit.x
    _camera.position.y = (0.10 if not fpp else 0.0) - _land_dip + bob_y \
        + _cam_lag.y + randf_range(-1.0, 1.0) * _shake * 0.05
    _camera.rotation.z = -_peek_smooth * 0.045 \
        + (0.055 if sliding else 0.0) \
        + randf_range(-1.0, 1.0) * _shake * 0.02

# v4.8 feel audit: ground accel/brake split. Old single exp rate 14/s
# both ways: t90 to run speed 164 ms and a 0.44 m slide stopping from
# sprint (6.2/14) -- PUBG TDM strafe/stop is snappier. Accel 20/s
# (t90 ~117 ms at 60 fps), brake/reversal 26/s (stop slide ~0.19 m, flip
# crosses zero in ~55 ms). Air control stays weak (2.2/s, v1.3).
const GROUND_ACCEL := 20.0
const GROUND_BRAKE := 26.0
const AIR_ACCEL := 2.2

## Pure velocity step shared by human + bots (bots used to snap to full
## speed instantly -- infinite accel vs the player's 164 ms t90, so bot
## strafe flips were unhittable in a way no human move is).
static func accel_step(cur: Vector2, target: Vector2, delta: float,
        grounded: bool) -> Vector2:
    var rate := AIR_ACCEL
    if grounded:
        rate = GROUND_BRAKE if target.length() < cur.length() \
            or cur.dot(target) < 0.0 else GROUND_ACCEL
    var f := 1.0 - exp(-rate * delta)  # frame-rate independent
    return cur.lerp(target, f)

func _human_move(delta: float) -> void:
    var input_vec := Vector2(
        Input.get_axis("move_left", "move_right"),
        Input.get_axis("move_forward", "move_back"))
    if touch_move.length() > 0.05:
        input_vec = Vector2(touch_move.x, touch_move.y)
    # peek: keyboard wins while held; otherwise HUD-written value stands
    var kb_peek := 0.0
    if Input.is_action_pressed("peek_left"): kb_peek = -1.0
    if Input.is_action_pressed("peek_right"): kb_peek = 1.0
    if kb_peek != 0.0:
        peek = kb_peek
        _kb_peek_active = true
    elif _kb_peek_active:
        peek = 0.0
        _kb_peek_active = false
    # AW (Omer point 8): joystick FULL upar push = sprint LOCK --
    # thumb thora relax (-0.7) ho jaye to bhi sprint chalta rahe,
    # aadha se neeche pull / release par unlock. Normal push analog
    # walk/run hai (dir magnitude), full push sprint 6.2 m/s.
    if touch_move.y < -0.97:
        _sprint_lock = true
    elif touch_move.y > -0.55:
        _sprint_lock = false
    var sprint_raw := Input.is_action_pressed("sprint") or touch_sprint \
        or touch_move.y < -0.92 or _sprint_lock
    if not sprint_raw:
        _reload_sprint_hold = false  # re-push = deliberate sprint-cancel
    sprinting = sprint_raw \
        and input_vec.y < -0.3 and stance == "stand" and peek == 0.0 \
        and not sliding and not _reload_sprint_hold \
        and not (mouse_fire_held() or touch_fire)
    # v1.3 PUBG rule: breaking into a sprint cancels the reload (mag is
    # NOT refilled); reloading at jog speed is fine, sprinting is not
    if sprinting and is_reloading():
        cancel_reload()
    var was_ads := ads
    var now_h := Time.get_ticks_msec() / 1000.0
    # ADS engages only with the gun up (raise finished, not reloading);
    # a press during raise/reload is buffered (press_ads) and engages
    # when the window opens even if the hold was already released.
    ads = (mouse_ads_held() or touch_ads
        or now_h <= _buf_ads_until) and not sprinting and not sliding \
        and now_h >= _switch_until and now_h >= _reload_until
    if ads and not was_ads:
        Sfx.play("ads_in", -14.0)
    elif was_ads and not ads:
        Sfx.play("ads_out", -18.0)
    if Input.is_action_just_pressed("crouch"):
        press_crouch()  # running + crouch = slide (v3.1)
    if Input.is_action_just_released("crouch"):
        release_crouch()
    if Input.is_action_just_pressed("prone"):
        press_prone()
    # v4.1: neeche 1-7 weapon change KHATAM — 1 primary, 2 secondary
    # (pistol/enemy), 3 melee. Loadout change respawn window mein HUD se.
    if Input.is_action_just_pressed("weapon_1"): switch_weapon(String(carried[0]))
    if Input.is_action_just_pressed("weapon_2"): switch_weapon(String(carried[1]))
    if Input.is_action_just_pressed("weapon_3"): switch_weapon(melee_id)
    if Input.is_action_just_pressed("grenade"):
        start_cook()
    if _grenade_held:
        if Input.is_action_pressed("grenade"):
            if match_ref:
                match_ref.update_grenade_arc(_grenade_arc_points(),
                    throw_underhand())
        else:
            release_cook()
    # reload press is polled in _poll_buffered_presses (buffered)
    # v1.3 movement table (MOVEMENT.md): PUBG ratios, TDM pace
    var speed := 4.7  # hip run (PUBG standing run)
    if sprinting: speed = 6.2
    elif stance == "crouch": speed = 2.6
    elif stance == "prone": speed = 1.2  # PUBG crawl ~1.2 m/s
    # v4.8: ADS move-speed follows the ADS blend (was an instant
    # 4.7 -> 2.35 m/s cliff on the press frame, before the gun had
    # even raised; PUBG slows as the scope comes up).
    if not sprinting and _ads_blend > 0.001:
        var ads_speed := 1.6 if String(Weapons.get_data(weapon_id)["scope"]) in ["4x", "8x"] else 2.35
        if stance == "crouch": ads_speed *= 0.72
        elif stance == "prone": ads_speed = 0.0
        speed = lerpf(speed, ads_speed, _ads_blend)
    if peek != 0.0:
        # PUBG peek: lean out + strafe. Strafing TOWARD the peek side
        # (jiggle out) stays quick; strafing away (tucking back) or
        # pushing forward while leaned is slower.
        if absf(input_vec.x) > 0.3 and signf(input_vec.x) == peek:
            speed *= 0.90
        elif absf(input_vec.x) > 0.3:
            speed *= 0.62
        else:
            speed *= 0.72
    if Time.get_ticks_msec() / 1000.0 < _land_recover_until:
        speed *= 0.55  # landing recovery cap
    # directional factors (PUBG: backpedal ~70% run / strafe slower)
    if input_vec.y > 0.3:
        speed *= 0.72
    elif absf(input_vec.x) > 0.7 and absf(input_vec.y) <= 0.3:
        speed *= 0.88
    # AW sprint lock: relax par bhi poori sprint speed (analog
    # magnitude 0.7 speed ko 4.34 kar deta tha, lock ka matlab hi
    # full speed hai jab tak pull-back na ho)
    if _sprint_lock and sprinting and input_vec.y < -0.3:
        input_vec.y = -1.0
    var basis_y := Basis(Vector3.UP, yaw)
    var dir := (basis_y * Vector3(input_vec.x, 0, input_vec.y))
    if dir.length() > 1.0:
        dir = dir.normalized()
    var slide_held := _crouch_held or touch_slide \
        or Input.is_action_pressed("crouch")
    var sv := _slide_velocity(delta, dir, slide_held)
    if sv != Vector3.INF:
        velocity.x = sv.x
        velocity.z = sv.z
    else:
        var stepped := accel_step(Vector2(velocity.x, velocity.z),
            Vector2(dir.x, dir.z) * speed, delta, is_on_floor())
        velocity.x = stepped.x
        velocity.z = stepped.y
    # v1.5 auto-vault (setting "auto_vault", pause menu): sprinting into
    # crouch cover mantles over it without the jump press. Vault-over
    # only -- auto-climbing crates/roofs while sprinting past would
    # hijack routes, so climbs still need jump. Throttled probe.
    _auto_vault_probe_t -= delta
    if sprinting and is_on_floor() and stance == "stand" and not ads \
            and not _grenade_held and _auto_vault_probe_t <= 0.0 \
            and bool(GS.settings.get("auto_vault", true)):
        _auto_vault_probe_t = 0.07
        if try_vault(dir, true):
            auto_vault_count += 1
            return
    _prev_vy = velocity.y
    if not is_on_floor():
        velocity.y -= _gravity * delta
        _was_on_floor = false
    elif Time.get_ticks_msec() / 1000.0 <= _buf_jump_until:
        _buf_jump_until = 0.0
        # v1.4: jump toward low cover/crate = vault/climb (PUBG rule);
        # only a clear path (or prone/backpedal) gives a plain jump
        var vault_dir := dir
        if vault_dir.length() < 0.2:
            vault_dir = -global_transform.basis.z
            vault_dir.y = 0.0
        if sliding:
            _end_slide(true)  # jump-cancel: slide momentum carries
        elif stance != "prone" and input_vec.y <= 0.3 \
                and try_vault(vault_dir):
            return
        velocity.y = 5.3  # ~1.0 m jump at g=14 (PUBG-like)
        Sfx.play("jump", -16.0)
        if stance != "stand":
            stance = "stand"
            _apply_stance()
    else:
        if not _was_on_floor:
            _was_on_floor = true
            _note_landing(-_prev_vy, true)
        if velocity.y < 0.0:
            velocity.y = -0.5  # ground stick; never kill a rising jump
    move_and_slide()
    # v1.8: a jump pressed just before touchdown executes on the
    # landing frame itself, not one frame later (the 0.25 s buffer
    # could expire in between — caught by v18b QA)
    if _buf_jump_until > 0.0 \
            and Time.get_ticks_msec() / 1000.0 <= _buf_jump_until \
            and is_on_floor() and _prev_vy < -0.5:
        _buf_jump_until = 0.0
        _was_on_floor = true
        var vault_dir2 := dir
        if vault_dir2.length() < 0.2:
            vault_dir2 = -global_transform.basis.z
            vault_dir2.y = 0.0
        if stance == "prone" or input_vec.y > 0.3 \
                or not try_vault(vault_dir2):
            velocity.y = 5.3
            Sfx.play("jump", -16.0)
            if stance != "stand":
                stance = "stand"
                _apply_stance()
    # firing (peek & fire setting: holding peek also fires)
    var firing := mouse_fire_held() or touch_fire
    if not firing and peek != 0.0 and bool(GS.settings.get("peek_fire", false)):
        firing = true
    var data := Weapons.get_data(weapon_id)
    var want_fire: bool = firing and (bool(data["auto"]) or not _trigger_was_down)
    var now_f := Time.get_ticks_msec() / 1000.0
    var fire_blocked := now_f < _switch_until or now_f < _reload_until \
        or _shoot_cooldown > 0.0 or is_cooking()
    if not want_fire and now_f <= _buf_fire_until and not fire_blocked:
        want_fire = true  # buffered tap (raise/reload/cooldown tail)
    if want_fire and not fire_blocked:
        # only consume the buffer when the shot can actually leave;
        # clearing it on a blocked attempt ate the queued tap (v18b QA)
        _buf_fire_until = 0.0
        try_shoot()
    _trigger_was_down = firing

var _char_id := 1
var _capsule_stance := "stand"  # stance the capsule is gliding toward
var _capsule_h := 1.80          # current capsule height (mid-glide too)
var _capsule_target_h := 1.80
var _capsule_rate := 0.0        # m/s for the current glide
var _capsule_hold_t := 0.0      # s growth has been headroom-blocked

static func stance_capsule_height(s: String) -> float:
    match s:
        "crouch": return 1.15
        "prone": return 0.70  # == 2*radius, the smallest valid capsule
        _: return 1.80

static func stance_eye_height(s: String) -> float:
    match s:
        "crouch": return 1.12
        "prone": return 0.55
        _: return 1.58

## Capsule speed that makes the hitbox arrive exactly when the eye
## does: same duration as the eye travel at EYE_RATE_DOWN/UP.
## stand->crouch 0.65m in 0.19s, stand->prone 1.10m in 0.43s,
## prone->stand 1.10m in 0.54s. Pure/static for the QA harness.
static func capsule_glide_rate(from_h: float, to_h: float,
        from_eye: float, to_eye: float) -> float:
    var dh := absf(to_h - from_h)
    var de := absf(to_eye - from_eye)
    if dh < 0.001:
        return 0.0
    var eye_rate := EYE_RATE_DOWN if to_eye < from_eye else EYE_RATE_UP
    if de < 0.001:
        return eye_rate
    return eye_rate * dh / de

func _stance_height(s: String) -> float:
    return stance_capsule_height(s)

## True if a capsule of `height` fits here without entering world geometry.
## Growing the capsule blindly (prone->stand under a crate/shelf/roof edge)
## used to embed the player inside the prop and stick/clip them out.
func _headroom_clear(height: float) -> bool:
    if not is_inside_tree():
        return true
    var shape := CapsuleShape3D.new()
    shape.radius = 0.33
    shape.height = height
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = shape
    # bottom lifted 6 cm so the floor we stand on does not count as a blocker
    query.transform = Transform3D(Basis.IDENTITY,
        global_position + Vector3(0, 0.06 + height / 2.0, 0))
    query.collision_mask = 1
    query.exclude = [get_rid()]
    return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _set_capsule_h(h: float) -> void:
    _capsule_h = h
    if _capsule:
        _capsule.height = h
    if _col_shape:
        _col_shape.position.y = h / 2.0  # bottom stays planted at feet

## v4.9 stance capsule glide. Before, the capsule snapped to the new
## height on the press frame while the eye glided 0.19-0.54 s, so a
## prone-dodge shrank the hitbox before the body visually arrived.
## Now _apply_stance only retargets; _update_capsule_glide steps the
## height at capsule_glide_rate() so hitbox and eye arrive together.
## Growth blocked by cover mid-glide holds, then cancels the rise.
## instant=true is for teleports/scripted arcs (respawn, vault,
## countdown pose) where there is no transition to match.
## glide_time overrides the duration (slide eye dip, see try_slide).
func _apply_stance(instant := false, glide_time := -1.0) -> void:
    var want_h := _stance_height(stance)
    if stance == _capsule_stance and not instant:
        return  # bots re-apply every frame; glide already targeted
    # Judge growth against the stance we are leaving, not the gliding
    # capsule: a rapid crouch->stand under low cover (capsule not yet
    # shrunk) skipped the headroom check and stood through the ceiling.
    if want_h > _stance_height(_capsule_stance) + 0.01 and alive \
            and not instant and not _headroom_clear(want_h):
        stance = _capsule_stance  # not enough headroom: stay down
        return
    _capsule_stance = stance
    _capsule_hold_t = 0.0
    _capsule_target_h = want_h
    _capsule_target_eye = stance_eye_height(stance)
    if instant or absf(want_h - _capsule_h) < 0.001:
        _capsule_rate = 0.0
        _eye_virtual_h = _capsule_target_eye
        _set_capsule_h(want_h)
        return
    _capsule_rate = absf(want_h - _capsule_h) / glide_time \
        if glide_time > 0.01 else capsule_glide_rate(_capsule_h, want_h,
            _eye_virtual_h, _capsule_target_eye)

## Step capsule + virtual eye one physics frame. Growth is checked
## against headroom at the CANDIDATE height every frame: rising into
## a shelf/cover edge mid-glide holds the capsule just below it
## (stance stays targeted, growth resumes when clear) instead of
## clipping through. Shrinking is always safe (top only lowers).
func _update_capsule_glide(delta: float) -> void:
    if delta <= 0.0:
        return
    var eye_rate := EYE_RATE_DOWN if _capsule_target_eye < _eye_virtual_h \
        else EYE_RATE_UP
    _eye_virtual_h = move_toward(_eye_virtual_h, _capsule_target_eye,
        delta * eye_rate)
    if absf(_capsule_target_h - _capsule_h) < 0.0005:
        return
    var cand := move_toward(_capsule_h, _capsule_target_h,
        _capsule_rate * delta)
    if cand > _capsule_h + 0.0005 and alive and not is_vaulting() \
            and not _headroom_clear(cand):
        # Hold below the cover and retry; if it stays blocked, cancel
        # the rise to the highest stance that fits -- otherwise the
        # stance anim/eye read "stand" with the head through the shelf
        # while only the capsule politely holds underneath.
        _capsule_hold_t += delta
        if _capsule_hold_t > 0.30:
            _capsule_hold_t = 0.0
            stance = "crouch" if _capsule_h >= 1.15 else "prone"
            _apply_stance()
        return
    _capsule_hold_t = 0.0
    _set_capsule_h(cand)

## v5.0 stance animation blend time = eye/capsule glide duration.
## Before, the clip crossfade was a fixed 0.13-0.30 s on the press
## frame while capsule+eye glided 0.19-0.54 s (v4.9), so the body
## visually arrived (prone drop, prone->stand rise) before/after the
## hitbox did. Now the crossfade lasts exactly the eye travel:
## stand->crouch 0.192, stand->prone 0.429, prone->stand 0.542,
## slide entry 0.275 (eye dip 0.92), slide exit->stand 0.347.
## Pure/static for the QA harness.
static func stance_anim_blend_time(from_s: String, to_s: String,
        from_slide := false, to_slide := false) -> float:
    var fe := 0.92 if from_slide else stance_eye_height(from_s)
    var te := 0.92 if to_slide else stance_eye_height(to_s)
    if absf(te - fe) < 0.001:
        return 0.10
    var rate := EYE_RATE_DOWN if te < fe else EYE_RATE_UP
    return absf(te - fe) / rate

## Blend for the clip chosen this frame: the full glide duration on
## the stance/slide change frame, the caller's default otherwise
## (locomotion clip swaps inside one stance keep their old blends).
func _stance_blend(default_blend: float) -> float:
    if stance != _prev_stance_anim or sliding != _prev_sliding_anim:
        return stance_anim_blend_time(_prev_stance_anim, stance,
            _prev_sliding_anim, sliding)
    return default_blend

## Replicated speed of a remote puppet (host slide validation).
func remote_speed() -> float:
    return _remote_speed

## v5.0 LAN stance sync entry point (host puppet + client remotes +
## host correction on the guest's own body). Sets stance/sliding and
## retargets the capsule+virtual-eye glide with the SAME timing the
## owner used: slide entry glides over the 0.92 eye dip, slide
## exit->stand over the rise back to 1.58, plain stance changes over
## the stance eye travel. The virtual eye target stays stance-based
## (crouch 1.12 even mid-slide) exactly like the owner's eye_pos(),
## so host hit/LOS math matches the guest's own shot origin check.
## Headroom refusal inside _apply_stance may revert stance; callers
## read the actual stance/sliding back. Returns true if changed.
func apply_remote_stance(new_stance: String, new_sliding: bool) -> bool:
    if new_stance not in ["stand", "crouch", "prone"]:
        return false
    if new_sliding:
        new_stance = "crouch"  # slide is a crouch-height state
    if new_stance == stance and new_sliding == sliding:
        return false
    var was_sliding := sliding
    if sliding and not new_sliding:
        _end_slide(false)  # dust off; stance/glide set below
    sliding = new_sliding
    if new_sliding:
        _slide_t = 0.0
        _slide_held = false
        ads = false
        sprinting = false
        if _slide_dust:
            _slide_dust.emitting = true
    stance = new_stance
    var glide := -1.0
    if new_sliding and not was_sliding:
        glide = absf(0.92 - _eye_virtual_h) / EYE_RATE_DOWN
    elif was_sliding and not new_sliding and new_stance == "stand":
        glide = absf(1.58 - 0.92) / EYE_RATE_UP
    _apply_stance(false, glide if glide > 0.01 else -1.0)
    return true

## v5.1 LAN ADS/peek sync entry point (host puppet + client remotes
## + host correction on the guest's own body). Sets ads/peek; the
## existing _animate path does the rest for every mode: aim clips +
## life-rig state, _ads_blend gun raise at the weapon's ads_time,
## _peek_smooth body lean (0.28 rad stand/crouch, 0.10 prone) and
## gun roll. Peek is visual-only by design (owner eye_pos/capsule
## stay centred), so no hitbox change. Returns true if changed.
func apply_remote_aim(new_ads: bool, new_peek: float) -> bool:
    if new_peek != new_peek:  # NaN never applies
        return false
    new_peek = clampf(new_peek, -1.0, 1.0)
    if new_ads == ads and absf(new_peek - peek) < 0.001:
        return false
    ads = new_ads
    peek = new_peek
    return true

## Smoothed peek lean weight (QA harness + debug).
func peek_smooth() -> float:
    return _peek_smooth

## v5.2 LAN reload sync state (host puppet + client remotes + host
## correction on the guest's own body). Accessors for match.gd poll.
func reload_weapon_id() -> String:
    return _reload_weapon_id if is_reloading() else ""

func reload_ammo_left() -> int:
    return _reload_ammo_left if is_reloading() else -1

func reload_remaining() -> float:
    return maxf(0.0, _reload_until
        - Time.get_ticks_msec() / 1000.0) if is_reloading() else 0.0

func reload_phase() -> float:
    if not is_reloading():
        return 0.0
    var total := maxf(0.1, _reload_until - _reload_started)
    return clampf((Time.get_ticks_msec() / 1000.0 - _reload_started)
        / total, 0.0, 1.0)

## Reload prop visibility (QA harness + debug).
func reload_prop_visible() -> bool:
    return _reload_prop != null and _reload_prop.visible

## Start/end the replicated reload visual. Start sets the same
## timers/prop/upper-body layer a local start_reload would (so the
## normal _animate path plays the reload clip + mag prop travel and
## ADS stays down), with the HOST-derived duration -- a guest never
## claims its own reload length. A start for a gun that is not held
## is refused (stale start racing a weapon switch must not resurrect
## a reload on the new gun); a duplicate start for the held gun is a
## no-op (first start wins, echoes never restart the clip). End is
## cancel semantics: timers/prop/clip clear, magazine NOT refilled
## (natural completion refills locally before the end is sent).
## An end naming a different gun than the one reloading is stale
## (switch + fresh reload already happened) and is refused.
## Returns true if changed.
func apply_remote_reload(reloading: bool, wid: String,
        duration := 0.0, ammo_left := -1) -> bool:
    if reloading:
        if not Weapons.DATA.has(wid) or wid != weapon_id:
            return false
        if String(Weapons.get_data(wid).get("kind", "")) == "Melee":
            return false  # melee never reloads (host validates too)
        if is_reloading() and _reload_weapon_id == wid:
            return false
        if not alive:
            return false
        var now := Time.get_ticks_msec() / 1000.0
        var dur := clampf(duration, 0.1, 9.0)
        ads = false  # gun goes down for the reload (local rule)
        _reload_weapon_id = wid
        _reload_ammo_left = clampi(ammo_left, 0, mag_size(wid))
        _reload_capacity = Weapons.reload_capacity(wid,
            attach_selection(wid), _reload_ammo_left)
        _reload_started = now
        _reload_until = now + dur
        _set_reload_prop(String(
            Weapons.get_data(wid).get("kind", "AR")))
        if _upper and (stance != "stand"
                or Vector2(velocity.x, velocity.z).length() > 0.6):
            _upper.play(String(_clips.get("Reload", "reload")),
                dur, 0.0, _upper_spine_weight())
        if mode != "human":
            Sfx.play_at(String(Weapons.get_data(wid).get(
                "reload_sound", "reload")), global_position, -4.0)
        return true
    if wid != "" and is_reloading() and _reload_weapon_id != wid:
        return false  # stale end for the previous gun
    if not is_reloading() and _reload_until <= 0.0:
        return false
    _reload_until = 0.0
    _reload_started = 0.0
    _reload_weapon_id = ""
    _reload_ammo_left = -1
    _reload_sprint_hold = false
    _hide_reload_prop()
    if _upper and _upper.active_clip() \
            == String(_clips.get("Reload", "reload")):
        _upper.stop()
    if mode == "human" and match_ref:
        match_ref.on_hud_weapon()
    return true

# ---------------- player-player separation (no mixing/overlap) ----------------
const BODY_RADIUS := 0.35
const MIN_BODY_DIST := 0.72  # 2*radius + 2 cm breathing room

## Push a body by `motion` only as far as world geometry allows, so
## separation can never shove anyone into/through a wall.
func apply_separation(motion: Vector3) -> void:
    if motion.length() < 0.0005 or not alive:
        return
    var step := motion
    for i in range(4):
        # recovery_as_collision=false: a body already penetrating another
        # must be allowed to move OUT of the overlap
        if not test_move(global_transform, step, null, safe_margin, false):
            global_position += step
            return
        step *= 0.5

## Soft-push two overlapping bodies apart (called pairwise by Match every
## physics frame; CharacterBody-vs-CharacterBody alone lets sprinting or
## freshly spawned players interpenetrate). Remote puppets are never moved
## locally (their owner syncs position) - the local body takes the full push.
static func separate_pair(a: Player, b: Player) -> void:
    if not a.alive or not b.alive:
        return
    var delta := b.global_position - a.global_position
    if absf(delta.y) > 1.2:
        return  # one is on a crate/container above the other
    delta.y = 0.0
    var dist := delta.length()
    if dist >= MIN_BODY_DIST:
        return
    var dir := delta / dist if dist > 0.001 else Vector3.RIGHT
    var overlap := MIN_BODY_DIST - dist
    var a_movable := a.mode != "remote"
    var b_movable := b.mode != "remote"
    # The other body is excluded from each push's wall test, otherwise
    # test_move sees the existing overlap and refuses every motion.
    if a_movable:
        b.collision_layer = 0
        a.apply_separation(-dir * overlap * (0.5 if b_movable else 1.0))
        b.collision_layer = 2
    if b_movable:
        a.collision_layer = 0
        b.apply_separation(dir * overlap * (0.5 if a_movable else 1.0))
        a.collision_layer = 2

# ---------------- vault / climb (v1.4) ----------------
# PUBG-style: jump into crouch cover (1.1 m walls/sandbags/barrels) or a
# crate and you mantle over it; taller steps (1.3-1.4 m crates beside
# containers/carriages) climb ONTO the top, then again onto the 2.6 m
# roof. Crouch-sprint deliberately NOT added (see MOVEMENT.md v1.4).
const VAULT_MAX_H := 1.25   # vault OVER: crouch cover is 1.1 m
const CLIMB_MAX_H := 1.45   # climb ONTO: container step crates 1.3-1.4 m
const VAULT_MIN_H := 0.42   # lower than this is a step, walk over it

func is_vaulting() -> bool:
    return _vault_t >= 0.0

func _cancel_vault() -> void:
    if _vault_t < 0.0:
        return
    _vault_t = -1.0
    if _col_shape:
        _col_shape.set_deferred("disabled", false)

## Shared landing recovery (v1.3 human rule, v1.4 bots aligned):
## speed x0.55 for 0.20 s (jump) / 0.38 s (fall > 7.5 m/s) + gun dip.
func _note_landing(fall: float, audible: bool) -> void:
    if fall <= 3.0:
        return
    var now := Time.get_ticks_msec() / 1000.0
    _land_dip_target = clampf((fall - 3.0) * 0.035, 0.04, 0.22)
    _land_until = now + 0.34
    _land_recover_until = now + (0.38 if fall > 7.5 else 0.20)
    if audible:
        Sfx.play("land", -10.0)
        add_shake(clampf(fall / 40.0, 0.0, 0.25))
    elif mode == "bot":
        Sfx.play_at("land", global_position, -14.0)

func _ray_down(xz: Vector3, from_y: float, to_y: float) -> Dictionary:
    var query := PhysicsRayQueryParameters3D.create(
        Vector3(xz.x, from_y, xz.z), Vector3(xz.x, to_y, xz.z), 1)
    query.exclude = [get_rid()]
    return get_world_3d().direct_space_state.intersect_ray(query)

func _capsule_clear_at(pos: Vector3, height := 1.8) -> bool:
    var shape := CapsuleShape3D.new()
    shape.radius = 0.33
    shape.height = height
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = shape
    query.transform = Transform3D(Basis.IDENTITY,
        pos + Vector3(0, 0.06 + height / 2.0, 0))
    query.collision_mask = 1
    query.exclude = [get_rid()]
    return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

## Probe ahead for a vaultable/climbable obstacle and start the mantle.
## Returns false (plain jump / keep running) when nothing qualifies:
## too tall (walls/containers), too low (step), no clear landing, or a
## ceiling over the landing. Bots call this on routes/advances too.
func try_vault(dir: Vector3, over_only := false) -> bool:
    if not alive or frozen or is_vaulting() or not is_inside_tree():
        return false
    if mode != "remote" and not is_on_floor():
        return false
    var f := Vector3(dir.x, 0, dir.z)
    if f.length() < 0.2:
        return false
    f = f.normalized()
    var feet := global_position
    # obstacle face must actually block us at shin/chest height, else we
    # would vault over empty air beside a crate
    var space := get_world_3d().direct_space_state
    var face := PhysicsRayQueryParameters3D.create(
        feet + Vector3(0, 0.55, 0), feet + Vector3(0, 0.55, 0) + f * 1.15, 1)
    face.exclude = [get_rid()]
    if space.intersect_ray(face).is_empty():
        return false
    # find the top surface ahead (nearest probe that is a real ledge)
    var top_y := -1.0
    var top_at := Vector3.ZERO
    for d in [0.55, 0.8, 1.05]:
        var hit := _ray_down(feet + f * d, feet.y + CLIMB_MAX_H + 0.35,
            feet.y - 0.3)
        if hit.is_empty() or (hit["normal"] as Vector3).y < 0.6:
            continue
        var h: float = (hit["position"] as Vector3).y - feet.y
        if h >= VAULT_MIN_H and h <= CLIMB_MAX_H:
            top_y = (hit["position"] as Vector3).y
            top_at = hit["position"]
            break
        if h > CLIMB_MAX_H:
            return false  # wall/container face: no mantle
    if top_y < 0.0:
        return false
    var hgt := top_y - feet.y
    # landing beyond the obstacle (vault over) if it drops back down
    if hgt <= VAULT_MAX_H:
        for beyond in [0.85, 1.15, 1.45]:
            var land_xz: Vector3 = top_at + f * float(beyond)
            var hit := _ray_down(land_xz, top_y + 0.4, feet.y - 1.8)
            if hit.is_empty() or (hit["normal"] as Vector3).y < 0.55:
                continue
            var land: Vector3 = hit["position"]
            if land.y > top_y - 0.35:
                continue  # still on top of it: keep looking / climb
            if _capsule_clear_at(land + Vector3(0, 0.02, 0)):
                _start_vault(land + Vector3(0, 0.02, 0), top_y, "vault",
                    f, top_at)
                return true
    if over_only:
        return false  # auto-vault never climbs (see _human_move)
    # climb onto the top (container steps, deep crates, barrels)
    var onto: Vector3 = top_at + f * 0.30
    onto.y = top_y + 0.02
    if _capsule_clear_at(onto):
        _start_vault(onto, top_y, "climb", f, top_at)
        return true
    return false

func _start_vault(to: Vector3, top_y: float, kind: String, f: Vector3,
        ledge := Vector3.ZERO) -> void:
    _vault_from = global_position
    _vault_to = to
    _vault_top_y = top_y
    _vault_kind = kind
    _vault_t = 0.0
    _vault_ledge = ledge if ledge != Vector3.ZERO else \
        Vector3(lerpf(_vault_from.x, to.x, 0.45), top_y,
            lerpf(_vault_from.z, to.z, 0.45))
    _vault_dir = f
    # v1.5 sideways vault: travel mostly across the facing (strafe jump
    # into cover) keeps the facing/camera and plants one hand; a
    # forward vault still turns the body into the obstacle.
    var facing := -global_transform.basis.z
    facing.y = 0.0
    _vault_sideways = kind == "vault" and facing.length() > 0.01 \
        and absf(f.dot(facing.normalized())) < 0.45
    var right_vec := global_transform.basis.x
    right_vec.y = 0.0
    _vault_side_sign = 1.0 if f.dot(right_vec.normalized()) >= 0.0 else -1.0
    if _vault_sideways:
        sideways_vault_count += 1
    var dist := Vector2(to.x - _vault_from.x, to.z - _vault_from.z).length()
    # AW (Omer point 9): ledge edge arc ke kis fraction par cross
    # hota hai -- _update_vault feet ko us se pehle top_y se oopar
    # le jata hai, warna capsule-off arc container ke andar se
    # guzarta tha (feet roof se neeche, xz wall ke paar).
    # ledge probe point edge se aage hota hai (roof par hit) aur
    # capsule radius bhi hai -- 0.45 m pehle hi clear mano
    _vault_edge_t = clampf((Vector2(_vault_ledge.x - _vault_from.x,
        _vault_ledge.z - _vault_from.z).length() - 0.45)
        / maxf(dist, 0.01), 0.15, 0.8)
    # PUBG mantle pace: vault ~0.45 s, climb slower (hands plant + rise)
    _vault_dur = clampf(0.34 + dist * 0.10 + (top_y - _vault_from.y) * 0.08,
        0.42, 0.72) if kind == "vault" else clampf(
        0.48 + (top_y - _vault_from.y) * 0.16, 0.55, 0.78)
    stance = "stand"
    # Vault arc is scripted with the capsule disabled and the landing
    # spot pre-validated: snap, so a prone->vault does not land with a
    # still-growing capsule that headroom-holds under the cover edge.
    _apply_stance(true)
    ads = false
    if is_reloading():
        cancel_reload()  # hands leave the gun: reload aborted, mag kept
    if is_cooking():
        cancel_cook()
    if not _vault_sideways:
        yaw = atan2(-f.x, -f.z)
        rotation.y = yaw
    if _col_shape:
        _col_shape.set_deferred("disabled", true)
    if mode == "human":
        Sfx.play("jump", -18.0, 0.85)
    else:
        Sfx.play_at("jump", global_position, -16.0, 0.85)

func _update_vault(delta: float) -> void:
    _vault_t += delta / maxf(0.1, _vault_dur)
    var t := clampf(_vault_t, 0.0, 1.0)
    var ease := t * t * (3.0 - 2.0 * t)  # smoothstep: no pop at either end
    var pos := _vault_from.lerp(_vault_to, ease)
    # arc: feet clear the top edge mid-vault, settle onto the landing
    var lift := maxf(0.0, _vault_top_y - 0.10
        - lerpf(_vault_from.y, _vault_to.y, 0.5))
    pos.y = lerpf(_vault_from.y, _vault_to.y, ease) + sin(t * PI) * lift
    # AW ledge-clearance floor: edge cross karne se pehle feet
    # top_y+0.04 par, phir landing tak settle. Climb (to.y==top_y)
    # aur vault-over dono par body solid ke andar nahi jati.
    var clear_y: float
    if t < _vault_edge_t:
        var k := t / _vault_edge_t
        clear_y = lerpf(_vault_from.y, _vault_top_y + 0.04,
            k * k * (3.0 - 2.0 * k))
    else:
        var k2 := (t - _vault_edge_t) / maxf(1.0 - _vault_edge_t, 0.01)
        clear_y = lerpf(_vault_top_y + 0.04, _vault_to.y,
            k2 * k2 * (3.0 - 2.0 * k2))
    pos.y = maxf(pos.y, clear_y)
    velocity = (pos - global_position) / maxf(delta, 0.001)
    global_position = pos
    rotation.y = yaw
    if _vault_t >= 1.0:
        var kind := _vault_kind
        _vault_t = -1.0
        if kind == "vault":
            vault_count += 1
        else:
            climb_count += 1
        if _col_shape:
            _col_shape.set_deferred("disabled", false)
        velocity = Vector3(velocity.x, -0.5, velocity.z) * 0.55
        _was_on_floor = true  # soft mantle landing: no recovery window
        _land_dip_target = maxf(_land_dip_target, 0.05)
        _land_until = Time.get_ticks_msec() / 1000.0 + 0.22


## v1.4 throw strength by hold: a tap is a soft toss, holding ~1.1 s
## reaches full power. The fuse still cooks while holding, so full
## power costs fuse time (PUBG tradeoff). 0..1.
func throw_strength() -> float:
    if _cook_started_at < 0.0:
        return 1.0
    var hold := Time.get_ticks_msec() / 1000.0 - _cook_started_at
    return clampf(0.55 + 0.45 * (hold / 1.1), 0.55, 1.0)

## v1.4 underhand (low/roll throw): aim down past ~17 deg while holding
## the frag and the throw becomes a short underhand roll instead of the
## overhand lob. Arc preview turns cyan so the mode reads at a glance.
## v1.5 HUD toggle cycles the persisted mode AUTO -> UNDER -> OVER:
## AUTO keeps the aim rule, UNDER/OVER force the throw either way.
func throw_mode() -> String:
    var m := String(GS.settings.get("throw_mode", "auto"))
    return m if m in ["auto", "under", "over"] else "auto"

func toggle_throw_mode() -> String:
    var nxt: String = {"auto": "under", "under": "over",
        "over": "auto"}[throw_mode()]
    GS.settings["throw_mode"] = nxt
    GS.save()
    return nxt

func throw_underhand() -> bool:
    if mode != "human":
        return false
    match throw_mode():
        "under": return true
        "over": return false
        _: return pitch < -0.30

func _grenade_origin(underhand: bool) -> Vector3:
    return eye_pos() + Vector3(0, -0.52, 0) if underhand else eye_pos()

func _grenade_dir(underhand := false, strength := 1.0, elev := -1.0) -> Vector3:
    var dir := -global_transform.basis.z
    if mode == "human" and _camera:
        dir = -_camera.global_transform.basis.z
    if elev >= 0.0:
        # v1.9 bot ballistic throw: explicit elevation (radians) at the
        # given strength, facing-flat direction. Human paths never pass
        # elev and keep the fixed-arc behaviour below.
        var flat := Vector3(dir.x, 0, dir.z).normalized()
        var spd := Weapons.GRENADE_THROW_SPEED * strength
        return (flat * cos(elev) + Vector3.UP * sin(elev)) * (spd / 17.0)
    if underhand:
        # flat, low release: 5.0..9.5 m/s by hold, rolls out 4-8 m
        var flat := Vector3(dir.x, 0, dir.z).normalized()
        var speed := lerpf(5.0, 9.5, clampf((strength - 0.55) / 0.45, 0.0, 1.0))
        return (flat + Vector3.UP * 0.10).normalized() * (speed / 17.0)
    # scaled so match.gd's dir*17.0 == throw speed (full hold = 20 m/s,
    # ~22 m flat-aim range; tap = 11 m/s soft toss; arc uses same dir)
    var speed := Weapons.GRENADE_THROW_SPEED * strength
    return (dir + Vector3.UP * 0.35).normalized() * (speed / 17.0)

func _grenade_arc_points() -> Array:
    var pts: Array = []
    var under := throw_underhand()
    var pos := _grenade_origin(under)
    var vel := _grenade_dir(under, throw_strength()) * 17.0
    for i in range(30):
        pts.append(pos)
        vel.y -= 14.0 * 0.09
        pos += vel * 0.09
        if pos.y < 0.1:
            pts.append(Vector3(pos.x, 0.1, pos.z))
            break
    return pts

## Grenade cooking (PUBG TDM pace): pin out on press, fuse (2.2 s total)
## burns in hand, release throws with whatever fuse is left, holding the
## full fuse explodes in hand. HUD arc reads cook_frac().
func start_cook() -> void:
    if not alive or frozen or grenades <= 0 or _cook_started_at >= 0.0:
        return
    _cook_started_at = Time.get_ticks_msec() / 1000.0
    _grenade_held = true
    if mode == "human":
        Sfx.play("grenade_pin", -10.0)
    else:
        Sfx.play_at("grenade_pin", global_position, -8.0)

func is_cooking() -> bool:
    return _cook_started_at >= 0.0

func cook_frac() -> float:
    if _cook_started_at < 0.0:
        return 0.0
    return clampf((Time.get_ticks_msec() / 1000.0 - _cook_started_at)
        / Weapons.GRENADE_FUSE, 0.0, 1.0)

func cook_remaining() -> float:
    if _cook_started_at < 0.0:
        return Weapons.GRENADE_FUSE
    return maxf(0.0, Weapons.GRENADE_FUSE
        - (Time.get_ticks_msec() / 1000.0 - _cook_started_at))

func release_cook() -> void:
    if _cook_started_at < 0.0:
        return
    var remaining := cook_remaining()
    var under := throw_underhand()
    var strength := throw_strength()
    _cook_started_at = -1.0
    _grenade_held = false
    if match_ref:
        match_ref.clear_grenade_arc()
    throw_grenade(true, maxf(0.12, remaining), under, strength)

func cancel_cook() -> void:
    _cook_started_at = -1.0
    _grenade_held = false
    if match_ref:
        match_ref.clear_grenade_arc()

func _update_cooking(now: float) -> void:
    if _cook_started_at < 0.0:
        return
    if now - _cook_started_at >= Weapons.GRENADE_FUSE:
        # overcooked: it goes off in hand (self damage + suicide scoring
        # handled by match._explode/_apply_damage with attacker == self)
        _cook_started_at = -1.0
        _grenade_held = false
        grenades = maxi(0, grenades - 1)
        if match_ref:
            match_ref.clear_grenade_arc()
            match_ref.explode_in_hand(self)
            if mode == "human":
                match_ref.on_hud_weapon()

func throw_grenade(pin_pulled := false, fuse_remaining := -1.0,
        underhand := false, strength := 1.0, elev := -1.0) -> void:
    if not alive or frozen or grenades <= 0 or is_vaulting():
        return
    _throw_underhand = underhand
    _pending_throw_dir = _grenade_dir(underhand, strength, elev)
    _pending_throw_origin = _grenade_origin(underhand)
    grenades -= 1
    invincible_until = 0.0  # attacking ends spawn protection
    _throw_until = Time.get_ticks_msec() / 1000.0 + 0.55
    if _upper and (stance != "stand"
            or Vector2(velocity.x, velocity.z).length() > 0.6):
        _upper.play(String(_clips.get("Throw", "throw")), 0.55, 0.0,
            _upper_spine_weight())
    if mode == "human":
        if not pin_pulled:
            Sfx.play("grenade_pin", -10.0)
        Sfx.play("grenade_throw", -10.0, 0.8 if underhand else 1.0)
    else:
        Sfx.play_at("grenade_pin", global_position, -8.0)
        Sfx.play_at("grenade_throw", global_position, -6.0)
    if match_ref and mode == "human":
        match_ref.on_hud_weapon()
    # grenade leaves the hand mid throw-clip; the fuse keeps burning
    # during the wind-up, so a cooked throw bursts sooner after release
    var fuse := Weapons.GRENADE_FUSE if fuse_remaining < 0.0 else fuse_remaining
    await get_tree().create_timer(0.26).timeout
    # QA v0.8: dying mid-wind-up used to eat the frag (consumed, never
    # spawned). The pin is out — it drops/spawns anyway (dead-man's frag).
    if match_ref and is_instance_valid(match_ref):
        match_ref.spawn_grenade(self, _pending_throw_origin,
            _pending_throw_dir, maxf(0.08, fuse - 0.26))


# ---------------- slide (v3.1, PUBG Mobile TDM/Arena) ----------------
## Hold crouch while running (or the HUD slide button): burst slide
## in the movement direction, camera/body drop to crouch height,
## dust kicked up behind, hip-fire stays free (PUBG rule), ADS and
## reload are dropped, jump cancels keeping momentum, then a short
## cooldown stops slide-spam. Holding the input extends the slide
## from SLIDE_MIN_TIME up to SLIDE_MAX_TIME (longer hold, farther).
func try_slide(dir := Vector3.ZERO) -> bool:
    if sliding or not alive or frozen or is_vaulting() \
            or stance == "prone" or not is_on_floor():
        return false
    var now := Time.get_ticks_msec() / 1000.0
    if now < _slide_cd_until:
        return false
    var hvel := Vector3(velocity.x, 0, velocity.z)
    if dir.length() < 0.1:
        dir = hvel
    if dir.length() < 0.1 or hvel.length() < 4.4:
        return false  # must actually be running/sprinting
    _slide_dir = Vector3(dir.x, 0, dir.z).normalized()
    sliding = true
    _slide_t = 0.0
    slide_count += 1
    stance = "crouch"
    _apply_stance(false, absf(0.92 - _eye_h_smooth) / EYE_RATE_DOWN)
    ads = false
    sprinting = false
    if is_reloading():
        cancel_reload()  # sprint-family move: mag NOT refilled
    if _slide_dust:
        _slide_dust.emitting = true
    if mode == "human":
        Sfx.play("land", -16.0, 0.72)
        add_shake(0.06)
    else:
        Sfx.play_at("land", global_position, -14.0, 0.72)
    return true

func _end_slide(with_cooldown := true, stand_up := false) -> void:
    if not sliding:
        return
    sliding = false
    _slide_t = 0.0
    if _slide_dust:
        _slide_dust.emitting = false
    if with_cooldown:
        _slide_cd_until = Time.get_ticks_msec() / 1000.0 + SLIDE_COOLDOWN
    # v3.5: a slide that ends with the input released stands back up
    # (sprint can re-engage at once); holding crouch stays crouched.
    if stand_up and stance == "crouch":
        stance = "stand"
        # eye rises 0.92 -> 1.58; capsule growth matches that travel
        _apply_stance(false, absf(1.58 - 0.92) / EYE_RATE_UP)

func slide_cooldown_left() -> float:
    return maxf(0.0, _slide_cd_until - Time.get_ticks_msec() / 1000.0)

## Advance the slide; returns the horizontal velocity for this frame
## or Vector3.INF when not sliding. Steering is limited (direction
## can bend ~35 deg/s toward the wish dir -- Arena slide follows the
## trajectory you started with, it is not free strafing).
func _slide_velocity(delta: float, wish_dir: Vector3,
        held: bool) -> Vector3:
    if not sliding:
        return Vector3.INF
    _slide_t += delta
    var dur := SLIDE_MAX_TIME if held else SLIDE_MIN_TIME
    if _slide_t >= dur or not is_on_floor():
        _end_slide(true, not held)
        return Vector3.INF
    if wish_dir.length() > 0.2:
        var wish := Vector3(wish_dir.x, 0, wish_dir.z).normalized()
        var bend := clampf(_slide_dir.signed_angle_to(wish, Vector3.UP),
            -0.62 * delta, 0.62 * delta)
        _slide_dir = _slide_dir.rotated(Vector3.UP, bend)
    var k := clampf(_slide_t / SLIDE_MAX_TIME, 0.0, 1.0)
    var speed := lerpf(SLIDE_START_SPEED, SLIDE_END_SPEED, k * k)
    if _slide_dust:
        _slide_dust.position = -_slide_dir.rotated(Vector3.UP, -yaw) \
            * 0.45 + Vector3(0, 0.12, 0)
    return _slide_dir * speed

func _build_slide_dust() -> void:
    _slide_dust = CPUParticles3D.new()
    _slide_dust.name = "SlideDust"
    _slide_dust.amount = 18
    _slide_dust.lifetime = 0.55
    _slide_dust.emitting = false
    _slide_dust.local_coords = false
    _slide_dust.direction = Vector3(0, 1, 0)
    _slide_dust.spread = 55.0
    _slide_dust.initial_velocity_min = 0.7
    _slide_dust.initial_velocity_max = 1.9
    _slide_dust.gravity = Vector3(0, -1.6, 0)
    _slide_dust.scale_amount_min = 0.05
    _slide_dust.scale_amount_max = 0.13
    var quad := QuadMesh.new()
    quad.size = Vector2(0.10, 0.10)
    var mat := StandardMaterial3D.new()
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color = Color(0.78, 0.70, 0.55, 0.20)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
    quad.material = mat
    _slide_dust.mesh = quad
    _slide_dust.position = Vector3(0, 0.12, 0.45)
    add_child(_slide_dust)

# ---------------- reload prop (v3.1 visible mag/shell/bolt) ----------------
## A small physical prop the support hand carries through the reload:
## curved-look magazine (AR/SMG/LMG), red shell (shotgun, one per
## shell loaded), brass round (bolt sniper). It travels pouch ->
## mag-well -> pouch on the reload phase curve in _animate, while
## the fitted ext-mag mesh on the gun hides during the mag-out
## window, so the swap reads at TPP distance, not just a gun tilt.
func _build_reload_prop() -> void:
    _reload_prop = MeshInstance3D.new()
    _reload_prop.name = "ReloadProp"
    _reload_prop.visible = false
    _reload_prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(_reload_prop)

func _set_reload_prop(kind: String) -> void:
    if _reload_prop == null:
        return
    _reload_prop_kind = kind
    var mat := StandardMaterial3D.new()
    mat.roughness = 0.55
    match kind:
        "Shotgun":
            var cyl := CylinderMesh.new()
            cyl.top_radius = 0.016
            cyl.bottom_radius = 0.016
            cyl.height = 0.065
            mat.albedo_color = Color(0.72, 0.10, 0.08)
            cyl.material = mat
            _reload_prop.mesh = cyl
        "Sniper":
            var cyl2 := CylinderMesh.new()
            cyl2.top_radius = 0.007
            cyl2.bottom_radius = 0.010
            cyl2.height = 0.085
            mat.albedo_color = Color(0.85, 0.62, 0.22)
            mat.metallic = 0.7
            cyl2.material = mat
            _reload_prop.mesh = cyl2
        _:
            var box := BoxMesh.new()
            box.size = Vector3(0.045, 0.21, 0.075) if kind != "LMG" \
                else Vector3(0.09, 0.16, 0.13)
            mat.albedo_color = Color(0.10, 0.10, 0.11)
            box.material = mat
            _reload_prop.mesh = box

func _hide_reload_prop() -> void:
    if _reload_prop:
        _reload_prop.visible = false
    _set_gun_mag_visible(true)

## Show/hide the fitted attach_ext_mag group on the held gun (LOD0
## keeps it as its own merged group; LOD1+ folds it into the body,
## where the prop alone carries the read).
func _set_gun_mag_visible(on: bool) -> void:
    if _gun_kick == null:
        return
    for n in _gun_kick.find_children("attach_ext_mag", "MeshInstance3D",
            true, false):
        (n as MeshInstance3D).visible = on

# ---------------- TDM regen / boost gauge (v3.1) ----------------
## Authority-side: kills/assists (match-written counters) top the
## gauge up; after REGEN_DELAY without damage, HP refills at
## REGEN_RATE draining the gauge 1:1 (Weapons.regen_step).
func _update_regen(now: float, delta: float) -> void:
    if kills > _gauge_kills_seen:
        boost_gauge = minf(Weapons.BOOST_GAUGE_MAX, boost_gauge
            + Weapons.BOOST_GAUGE_KILL * float(kills - _gauge_kills_seen))
    if assists > _gauge_assists_seen:
        boost_gauge = minf(Weapons.BOOST_GAUGE_MAX, boost_gauge
            + Weapons.BOOST_GAUGE_ASSIST
            * float(assists - _gauge_assists_seen))
    _gauge_kills_seen = kills
    _gauge_assists_seen = assists
    if not (match_ref and match_ref.is_authority() and alive):
        return
    var before := health
    var out := Weapons.regen_step(health, boost_gauge, now,
        last_damage_time, delta)
    health = float(out[0])
    boost_gauge = float(out[1])
    if health != before and mode == "human" and match_ref:
        match_ref.on_hud_health()

func set_stance(s: String) -> void:
    stance = s
    _apply_stance()

## Sprint/switch cancel: reload aborted, magazine NOT refilled.
func cancel_reload() -> void:
    if not is_reloading():
        return
    _reload_sprint_hold = false
    _reload_until = 0.0
    _reload_started = 0.0
    _reload_weapon_id = ""
    _reload_ammo_left = -1
    _hide_reload_prop()
    if _upper and _upper.active_clip() == String(_clips.get("Reload", "reload")):
        _upper.stop()
    if mode == "human" and match_ref:
        match_ref.on_hud_weapon()

func start_reload() -> void:
    var data := Weapons.get_data(weapon_id)
    if int(ammo[weapon_id]) >= mag_size(weapon_id):
        return
    var now := Time.get_ticks_msec() / 1000.0
    if is_vaulting():
        if mode == "human":
            _buf_reload_until = _queue_until(
                now + maxf(0.0, 1.0 - _vault_t) * _vault_dur)
        return
    if sliding:
        # slide entry drops reload; pressing reload mid-slide queues
        # to the slide exit (human) instead of reloading at slide
        # speed. Bots end the slide and reload (sprint-family rule).
        if mode == "human":
            _buf_reload_until = _queue_until(_slide_end_est(now))
            return
        _end_slide(true)
    if mode == "human" and sprinting:
        # reload tap while sprinting used to start then cancel next
        # frame (sound/anim flash, no reload). Break to a jog reload;
        # releasing and re-pushing sprint still cancels deliberately.
        _reload_sprint_hold = true
        sprinting = false
    if now < _reload_until or now < _switch_until:
        # v1.8: press during weapon-raise (or reload tail) queues
        # instead of dropping; _poll_buffered_presses executes it.
        if mode == "human":
            _buf_reload_until = _queue_until(
                maxf(_reload_until, _switch_until))
        return
    # v3.1 exact timings: tactical vs empty, per-shell shotgun,
    # extended mag slower / ext-quickdraw -30%, chamber +1 (AR/SMG)
    _reload_weapon_id = weapon_id
    _reload_ammo_left = int(ammo[weapon_id])
    _reload_capacity = Weapons.reload_capacity(weapon_id,
        attach_selection(weapon_id), _reload_ammo_left)
    var reload_secs := Weapons.reload_time(weapon_id,
        attach_selection(weapon_id), _reload_ammo_left)
    _set_reload_prop(String(data.get("kind", "AR")))
    _reload_started = now
    _reload_until = now + reload_secs
    if _upper and (stance != "stand"
            or Vector2(velocity.x, velocity.z).length() > 0.6):
        _upper.play(String(_clips.get("Reload", "reload")),
            reload_secs, 0.0, _upper_spine_weight())
    var rsound := String(data.get("reload_sound", "reload"))
    var rpitch := 1.0
    if weapon_id == "wasp": rpitch = 1.12
    elif weapon_id == "buzzsaw": rpitch = 0.72
    elif weapon_id in ["marksman", "longshot"]: rpitch = 0.85
    if mode == "human":
        Sfx.play(rsound, -7.0, rpitch)
    else:
        Sfx.play_at(rsound, global_position, -4.0, rpitch)
    if mode == "human" and match_ref:
        match_ref.on_hud_weapon()
    var started := _reload_started
    await get_tree().create_timer(maxf(0.1, reload_secs - 0.22)).timeout
    if alive and _reload_started == started and is_reloading():
        if mode == "human":
            Sfx.play("weapon_switch", -13.0, 1.15)
        else:
            Sfx.play_at("weapon_switch", global_position, -10.0, 1.15)

## Ammo pickup: instant full mag, cancels any reload in progress.
func refill_current_mag() -> void:
    ammo[weapon_id] = mag_size(weapon_id)
    _reload_until = 0.0
    _reload_weapon_id = ""
    _reload_ammo_left = -1
    _hide_reload_prop()
    if mode == "human" and match_ref:
        match_ref.on_hud_weapon()

func is_reloading() -> bool:
    return Time.get_ticks_msec() / 1000.0 < _reload_until

func try_shoot() -> void:
    # QA v0.8: frag cooking in hand = gun is down, cannot fire
    if not alive or frozen or _shoot_cooldown > 0.0 or is_cooking() \
            or is_vaulting():
        return
    var now := Time.get_ticks_msec() / 1000.0
    if now < _reload_until or now < _switch_until:
        return
    var data := Weapons.get_data(weapon_id)
    if int(ammo[weapon_id]) <= 0:
        if mode == "human":
            Sfx.play("dry_fire", -8.0)
        start_reload()
        _shoot_cooldown = 0.3
        return
    ammo[weapon_id] = int(ammo[weapon_id]) - 1
    shots_fired += int(data["pellets"])
    if mode == "bot" and _bot_first_shot_pending and match_ref:
        _bot_first_shot_pending = false
        var delay := now - _bot_seen_at
        if delay >= 0.0 and delay < 5.0 \
                and match_ref.bot_stats["reaction_samples"].size() < 400:
            match_ref.bot_stats["reaction_samples"].append(delay)
    _bot_shots_at_spot += 1
    invincible_until = 0.0  # attacking ends spawn protection
    _shoot_cooldown = float(data["interval"])
    _last_trigger_at = now
    if not bool(attach_fx().get("suppressed", false)):
        _last_shot_at = now  # suppressed: no minimap/compass gunfire dot
    _bloom = minf(Weapons.BLOOM_CAP, _bloom + float(data.get("bloom", 0.05)))
    # recoil pattern: climb mostly stays (pull down to control), part is visual
    var kick := Weapons.recoil_kick(weapon_id, _burst_index) \
        * float(attach_fx().get("recoil_mult", 1.0))  # grip/stock/muzzle
    _burst_index += 1
    if mode == "human":
        var control := Weapons.RECOIL_CONTROL_ADS if ads \
            else Weapons.RECOIL_CONTROL_HIP
        pitch = clampf(pitch + kick.y * control, -1.25, 1.25)
        yaw -= kick.x * (Weapons.RECOIL_YAW_ADS if ads
            else Weapons.RECOIL_YAW_HIP)
        _kick_visual += kick.y * 0.55
        if weapon_id in ["marksman", "longshot", "twin"]:
            add_shake(0.18)
    else:
        _kick_visual += kick.y * 0.4
    if _muzzle_flash:
        # v2.3: unsuppressed flash is the fx_effects additive sprite +
        # light (match.gd); this solid sphere doubled it into a blob.
        # Keep it only as the small suppressed puff at the real muzzle.
        var suppressed := bool(attach_fx().get("suppressed", false))
        _muzzle_flash.visible = suppressed
        _muzzle_flash.rotation.z = randf() * TAU
        _muzzle_flash.scale = Vector3.ONE * randf_range(0.85, 1.3) \
            * Vector3(1, 1, 2.6) * 0.35 * Weapons.flash_scale(weapon_id)
        _flash_t = 0.04
    var origin: Vector3
    var dir: Vector3
    if mode == "human" and _camera:
        origin = _camera.global_position
        dir = -_camera.global_transform.basis.z
    elif mode == "bot" and _bot_target and is_instance_valid(_bot_target):
        origin = eye_pos()
        # v1.9: aim at the target's actual stance height — the old fixed
        # 1.25 m chest point sat ABOVE a crouched (top 1.15) or prone
        # (0.70) target, so bots shot over cover-stance enemies at every
        # difficulty and measured accuracy was flat across tiers.
        var aim_at := _bot_target.global_position \
            + Vector3(0, _bot_target.stance_top() * 0.68, 0)
        if randf() < 0.10 * bot_difficulty:
            aim_at.y = _bot_target.global_position.y \
                + _bot_target.head_height() + 0.17  # headshot attempts
        dir = (aim_at - origin).normalized()
        # difficulty exponent >1: tiers must feel different, not +-10%.
        # Burst bloom (later shots in a burst wander, like human recoil)
        # and target-speed tracking error (strafing actually dodges).
        var err := 0.030 / (_bot_skill * pow(bot_difficulty, 1.15))
        err *= 1.0 + 0.08 * float(mini(_burst_index, 6))
        var t_speed := Vector2(_bot_target.velocity.x,
            _bot_target.velocity.z).length()
        err *= 1.0 + clampf(t_speed - 1.5, 0.0, 5.0) * 0.06
        dir = dir.rotated(Vector3.UP, randf_range(-err, err))
        dir = dir.rotated(Vector3.RIGHT, randf_range(-err, err) * 0.7)
    else:
        origin = eye_pos()
        dir = -global_transform.basis.z
    if match_ref:
        match_ref.resolve_shot(self, origin, dir, weapon_id)
    if int(ammo[weapon_id]) <= 0:
        start_reload()
    if mode == "human" and match_ref:
        match_ref.on_hud_weapon()

# ---------------- BOT AI ----------------
# v0.6: lane/role coordination (match assigns), real cover points with
# peek-shooting cycles, grenades at last-known/grouped enemies, sniper
# prone + relocate, focus fire. Difficulty (bot_difficulty, set from the
# Easy/Normal/Hard setting) scales reaction, aim error, perception rate
# and range, burst pauses and grenade/peek eagerness.
func bot_init_route(route: Array, skill: float, lane := -1, role := "") -> void:
    _bot_route = route
    _bot_route_idx = 0
    _bot_skill = skill
    if lane >= 0:
        bot_lane = lane
    if role != "":
        bot_role = role
    _bot_cover_pos = Vector3.INF
    _bot_shots_at_spot = 0
    _bot_hold_until = 0.0
    # v1.2 personality: same bot plays the same way all match, bots differ
    var h := absi(hash(pname + "|" + bot_role))
    _bot_tempo = 0.75 + float(h % 70) / 100.0        # 0.75..1.44
    _bot_jumpiness = 0.05 + float((h / 7) % 22) / 100.0  # 0.05..0.26
    _bot_peek_side = 1.0 if h % 2 == 0 else -1.0
    if bot_role == "anchor":
        _bot_tempo *= 0.8
        _bot_jumpiness *= 0.4
    elif bot_role == "rusher":
        _bot_tempo *= 1.15
        _bot_jumpiness *= 1.5

func _bot_is_sniper() -> bool:
    # Child AS: array literal har call par allocate hota tha; ye
    # physics frame mein bot ke ~5 jagah call hota hai (7 bot x 60).
    return weapon_id == "marksman" or weapon_id == "longshot"

func _bot_want_cover(now: float) -> bool:
    # hurt, reloading, or between bursts: get behind something solid
    return is_reloading() or health < 38.0 or now < _bot_cover_until

## v1.9 med use from safety (tucked at cover / retreated / out of
## contact). Attempt cadence scales with difficulty; stock and heal
## amounts are the human rules, validated host-side in match.gd.
func _bot_maybe_heal(now: float) -> void:
    if health >= 45.0 or now < _bot_heal_cd or not match_ref:
        return
    _bot_heal_cd = now + randf_range(2.2, 3.2) / bot_difficulty
    match_ref.bot_request_heal(self)

## Turn yaw toward a target at a capped rate (wrap-safe). Combat yaw
## used to snap instantly to the target every frame: the body
## teleported around and the v3.4 turn lean only spiked one frame.
## Aim is target-based (try_shoot), so this is pure body language;
## harder bots turn faster.
func _turn_yaw_toward(target_yaw: float, delta: float, rate: float) -> void:
    yaw += clampf(wrapf(target_yaw - yaw, -PI, PI),
        -rate * delta, rate * delta)

func _bot_move(delta: float) -> void:
    var now := Time.get_ticks_msec() / 1000.0
    _bot_perceive_t -= delta
    if _bot_perceive_t <= 0.0:
        # Child Y: phase per bot (name hash) -- pehle 7 bots aik hi
        # physics frame mein 28 tak LOS raycast karte thay, phone par
        # har 0.15 s aik frame spike. Cadence wahi, phase alag.
        var period := clampf(0.15 / bot_difficulty, 0.07, 0.32)
        _bot_perceive_t = period * (0.85
            + 0.3 * float(absi(hash(pname)) % 100) / 100.0)
        _bot_perceive(now)
    var move_dir := Vector3.ZERO
    var speed := 4.9
    sprinting = false
    var has_target := _bot_target and is_instance_valid(_bot_target) and _bot_target.alive
    # v1.6: a bot still travelling to a raised (roof) route spot keeps
    # moving instead of dropping prone for a distant target -- the
    # sniper prone-hold otherwise froze roof-bound snipers at the first
    # sightline and the roof route never happened. Close enemies
    # (<10 m) still interrupt; once on the spot the dwell/combat
    # branches take over as before.
    if has_target and _bot_route.size() > 0 \
            and (_bot_route[_bot_route.size() - 1] as Vector3).y > 1.5 \
            and not (_bot_route_idx >= _bot_route.size() - 1
                and global_position.y > 1.5) \
            and global_position.distance_to(_bot_target.global_position) > 10.0:
        has_target = false
    if has_target:
        var to_t := _bot_target.global_position - global_position
        to_t.y = 0
        var dist := to_t.length()
        var desired := 15.0
        if _bot_is_sniper(): desired = 28.0
        elif weapon_id == "twin": desired = 7.0
        elif weapon_id == "wasp": desired = 10.0
        elif bot_role == "anchor": desired = 19.0
        _turn_yaw_toward(atan2(-to_t.x, -to_t.z), delta,
            clampf(7.5 * bot_difficulty * _bot_tempo, 3.5, 11.0))
        _bot_strafe_t -= delta
        if _bot_strafe_t <= 0.0:
            _bot_strafe_t = randf_range(0.7, 1.6) / (_bot_tempo * bot_difficulty)
            # Child AG: was 62% peek-side bias -- the bot kept strafing
            # the SAME way flip after flip and drifted into walls/cover
            # edges mid-fight (stuck logic then reset its route). Real
            # strafing alternates: mostly flip, sometimes hold a beat.
            # Peek side still rules at cover (peek = _bot_peek_side).
            if randf() < 0.78:
                _bot_strafe = -_bot_strafe
            if randf() < _bot_jumpiness * bot_difficulty and is_on_floor() \
                    and not _bot_want_cover(now) and dist > 5.0:
                velocity.y = randf_range(4.9, 5.5)  # jump-strafe
            # v1.2 trick move roll (not for snipers holding a lane)
            if now >= _bot_trick_cd and not _bot_is_sniper() and dist > 5.0 \
                    and randf() < 0.34 * bot_difficulty:
                _bot_trick = ["juke", "jump_peek", "crouch_drop",
                    "wide_swing", "back_step"][randi() % 5]
                _bot_trick_until = now + randf_range(0.45, 0.85)
                _bot_trick_cd = now + randf_range(2.2, 4.5) / bot_difficulty
                trick_count += 1
                if _bot_trick == "juke":
                    _bot_strafe = -_bot_strafe  # fake one way...
                    _bot_strafe_t = 0.22        # ...snap back fast
                elif _bot_trick == "jump_peek" and is_on_floor():
                    velocity.y = 5.3
        if now >= _bot_trick_until:
            _bot_trick = ""
        var fwd := to_t.normalized()
        var side := Vector3(-fwd.z, 0, fwd.x) * _bot_strafe
        # --- cover + peek cycle -------------------------------------------
        var at_cover := false
        var peeking := false
        # v1.9: reloading / badly hurt bots seek cover at ANY range (the
        # old dist>6 gate left close-range reloaders strafing in the
        # open); between-burst cover still only beyond 6 m.
        # v4.4: hurt-cover only inside fire range -- beyond 52 m the
        # bot cannot shoot back from cover and hid there forever
        var want_cover_now := is_reloading() \
            or (health < 38.0 and dist < 52.0) \
            or (now < _bot_cover_until and dist > 6.0)
        _bot_want_cover_now = want_cover_now
        _bot_cover_dist = global_position.distance_to(_bot_cover_pos) \
            if _bot_cover_pos != Vector3.INF else 999.0
        if want_cover_now:
            if _bot_cover_pos == Vector3.INF and match_ref:
                _bot_cover_pos = match_ref.bot_cover_point(self, _bot_target)
            if _bot_cover_pos != Vector3.INF:
                var to_c := _bot_cover_pos - global_position
                to_c.y = 0
                if to_c.length() > 0.9:
                    move_dir = to_c.normalized()
                    speed = 5.4
                    stance = "stand"
                else:
                    at_cover = true
                    # alternate: tuck in (crouch/prone, no fire) -> peek out
                    # (lean + burst) -> tuck in. Hard bots peek sooner.
                    # v1.9: badly hurt bots stay tucked longer, peek less,
                    # and use a med while tucked (same stock as humans).
                    if health < 45.0:
                        _bot_maybe_heal(now)
                    if now >= _bot_peek_until and now >= _bot_hide_until:
                        var hide_chance := 0.65 if health < 38.0 else 0.5
                        if randf() < hide_chance:
                            var hide_len := randf_range(0.9, 1.7) \
                                if health < 38.0 else randf_range(0.5, 1.1)
                            _bot_hide_until = now + hide_len / bot_difficulty
                        else:
                            _bot_peek_until = now + randf_range(0.7, 1.3)
                            _bot_burst_left = maxi(_bot_burst_left, randi_range(2, 5))
                    peeking = now < _bot_peek_until and not is_reloading()
                    # v1.2 peek variety: mostly crouch-peek, sometimes a
                    # standing wide peek, rarely a jump-peek over the top
                    var peek_stand := peeking and _bot_trick in ["wide_swing", "jump_peek"]
                    stance = "prone" if (_bot_is_sniper() and dist > 18.0) \
                        else ("stand" if peek_stand else "crouch")
                    if peeking and _bot_trick == "jump_peek" and is_on_floor() \
                            and randf() < delta * 6.0:
                        velocity.y = 5.0
                    peek = _bot_peek_side * (0.95 if peeking else 0.25)
                    move_dir = side * (0.85 if peek_stand else (0.55 if peeking else 0.0))
                    speed = 2.3 if peek_stand else 1.6
            else:
                # no cover point nearby: old sidestep + crouch fallback
                stance = "prone" if (_bot_is_sniper() and dist > 20.0
                    and not is_reloading()) else "crouch"
                peek = _bot_strafe * 0.6
                move_dir = (side - fwd * 0.35).normalized()
                speed = 1.1 if stance == "prone" else 2.6
        else:
            if not _bot_want_cover(now):
                _bot_cover_pos = Vector3.INF
            peek = 0.0
            if _bot_is_sniper() and dist > 18.0 and dist < 52.0 \
                    and _bot_shots_at_spot < 3:
                # sniper: prone, scoped, still — relocate after 3 shots.
                # v4.4: beyond 52 m fire control never shoots, so the
                # prone hold was permanent; fall through and advance.
                stance = "prone"
                ads = true
                move_dir = Vector3.ZERO
                speed = 1.0
            elif _bot_is_sniper() and _bot_shots_at_spot >= 3:
                stance = "stand"
                ads = false
                move_dir = (side - fwd * 0.5).normalized()  # relocate
                speed = 5.2
                if randf() < delta * 0.5:
                    _bot_shots_at_spot = 0
            else:
                stance = "stand"
                ads = dist > 12.0
                if dist > desired + 3.0:
                    move_dir = (fwd + side * 0.4).normalized()
                    sprinting = dist > desired + 12.0 and bot_role != "anchor" \
                        and int(ammo[weapon_id]) > 0
                    speed = 6.2 if sprinting else 4.9
                elif dist < desired - 4.0:
                    move_dir = (-fwd * 0.7 + side * 0.6).normalized()
                else:
                    move_dir = side
                    speed = 3.4 * _bot_tempo
                # v1.2 trick overlays on the open-fight movement
                match _bot_trick:
                    "crouch_drop":
                        stance = "crouch"
                        speed *= 0.55
                    "wide_swing":
                        move_dir = (side * 1.3 + fwd * 0.55).normalized()
                        speed = 4.6
                        peek = _bot_strafe * 0.5
                    "back_step":
                        move_dir = (-fwd * 0.9 + side * 0.45).normalized()
                        speed = 4.2
                    "jump_peek":
                        move_dir = (side * 1.2 + fwd * 0.3).normalized()
                        speed = 4.4
                    "juke":
                        speed = 4.8  # fast snap after the fake
        _bot_at_cover = at_cover  # Child AO: stuck recovery peek-flip kare, route reset nahi
        if at_cover:
            ads = peeking and dist > 12.0
        _apply_stance()
        _bot_maybe_grenade(now, dist, delta)
        # fire control: reaction delay, bursts; tucked-in bots hold fire,
        # peeking bots fire their burst, everyone else fires in the open
        var may_fire := (peeking or not at_cover) \
            and not (now < _bot_hide_until and at_cover) \
            and now >= _switch_until and not is_vaulting()  # v1.4 switch lock
        if may_fire and not is_reloading() \
                and now - _bot_seen_at > 0.36 / (_bot_skill * pow(bot_difficulty, 1.3)) and dist < 52.0:
            if _bot_burst_left > 0:
                var before := _shoot_cooldown
                try_shoot()
                if _shoot_cooldown > before:
                    _bot_burst_left -= 1
                    if _bot_burst_left <= 0:
                        _bot_pause_until = now + randf_range(0.35, 0.9) \
                            / pow(bot_difficulty, 1.3)
                        if randf() < 0.30 * bot_difficulty:
                            _bot_cover_until = now + randf_range(0.9, 1.8)
                            _bot_cover_pos = Vector3.INF
            elif now >= _bot_pause_until:
                # Child AG: one burst size for every gun read wrong --
                # SMG stopped after 3 rounds (0.14 s), shotgun "burst"
                # outlived its 2-shell mag into the reload. Size the
                # burst to the gun's interval instead.
                if _bot_is_sniper():
                    _bot_burst_left = 1
                elif weapon_id == "wasp" or weapon_id == "hornet":
                    _bot_burst_left = randi_range(8, 14)
                elif weapon_id == "twin" or weapon_id == "pump":
                    _bot_burst_left = randi_range(1, 2)
                elif weapon_id == "buzzsaw":
                    _bot_burst_left = randi_range(10, 18)
                else:
                    _bot_burst_left = randi_range(4, 8)
    else:
        ads = false
        peek = 0.0
        stance = "stand"
        _apply_stance()
        _bot_want_cover_now = false
        _bot_at_cover = false
        _bot_cover_dist = 999.0
        # enemy ducked out of sight recently: frag the last-known spot
        # (v1.9: Easy bots keep their frags here too — this path used to
        # bypass the difficulty gate and Easy threw MORE frags than Hard)
        if _bot_last_known != Vector3.INF and now - _bot_last_known_at < 4.0 \
                and grenades > 0 and now > _bot_grenade_cd \
                and bot_difficulty >= 0.6:
            var d_known := global_position.distance_to(_bot_last_known)
            if d_known > 9.0 and d_known < 24.0 and randf() < 0.25 * bot_difficulty * delta:
                if _bot_throw_at(_bot_last_known):
                    _bot_grenade_cd = now + 12.0
                else:
                    _bot_grenade_cd = now + 3.0  # arc blocked, retry later
        # v1.9 low-HP retreat: badly hurt with nobody in sight, fall
        # back to the nearest hard cover, crouch, med/regen to 60+
        # instead of continuing the route into the enemy hut at 20 HP.
        var retreating := false
        # v4.4: retreat window expired without reaching 60 HP (empty
        # boost gauge + no meds = regen impossible): cool down 18 s
        # and rejoin the fight instead of crouching at cover forever
        # (observed 31 HP retreat held 34+ s, re-triggering every 6 s).
        if _bot_retreat_until > 0.0 and now >= _bot_retreat_until \
                and health < 60.0:
            _bot_retreat_until = 0.0
            _bot_retreat_cd_until = now + 18.0
            _bot_cover_pos = Vector3.INF
        if health < 32.0 and now - last_damage_time > 1.0 \
                and now >= _bot_retreat_until \
                and now >= _bot_retreat_cd_until:
            _bot_retreat_until = now + 6.0
            _bot_cover_pos = Vector3.INF
        if health < 60.0 and now < _bot_retreat_until:
            retreating = true
            if _bot_cover_pos == Vector3.INF and match_ref:
                _bot_cover_pos = match_ref.bot_nearest_cover(self)
            var to_rc := _bot_cover_pos - global_position \
                if _bot_cover_pos != Vector3.INF else Vector3.ZERO
            to_rc.y = 0
            if to_rc.length() > 0.9:
                move_dir = to_rc.normalized()
                speed = 5.2
                _turn_yaw_toward(atan2(-move_dir.x, -move_dir.z), delta, 5.5)
            else:
                move_dir = Vector3.ZERO
                stance = "crouch"
                _apply_stance()
                if health < 45.0:
                    _bot_maybe_heal(now)
        elif health >= 60.0 and _bot_retreat_until > 0.0:
            _bot_retreat_until = 0.0
            _bot_cover_pos = Vector3.INF
        if not retreating and health < 45.0 \
                and now - last_damage_time > 2.5:
            _bot_maybe_heal(now)
        if retreating:
            pass  # move_dir / stance set by the retreat block above
        elif _bot_route.is_empty():
            move_dir = Vector3.ZERO
        else:
            # v4.4 waypoint pass-by: combat/strafe drift can carry a
            # bot past a waypoint without entering its 1.6 m accept
            # radius; the old code then routed it BACK to that missed
            # point (observed mid-map bots heading to their own spawn
            # exit, route 0/15). Advance while the next point is
            # clearly closer -- but never skip into a raised roof
            # point from the ground (climb sequence must be walked).
            while _bot_route_idx < _bot_route.size() - 1:
                var cur_wp: Vector3 = _bot_route[_bot_route_idx]
                var next_wp: Vector3 = _bot_route[_bot_route_idx + 1]
                if next_wp.y > 1.5 and global_position.y <= 1.5:
                    break
                var d_cur := Vector2(global_position.x - cur_wp.x,
                    global_position.z - cur_wp.z).length()
                var d_next := Vector2(global_position.x - next_wp.x,
                    global_position.z - next_wp.z).length()
                if d_next < d_cur - 0.5:
                    _bot_route_idx += 1
                else:
                    break
            var wp: Vector3 = _bot_route[_bot_route_idx]
            var to_wp := wp - global_position
            to_wp.y = 0
            # v1.5 roof sniper spot: final raised waypoint = dwell prone
            # scanning the lane, then take a fresh route back down
            if _bot_route_idx >= _bot_route.size() - 1 and wp.y > 1.5 \
                    and to_wp.length() < 1.6 and global_position.y > 1.5:
                if _bot_hold_until <= 0.0:
                    _bot_hold_until = now + randf_range(8.0, 14.0)
                if now < _bot_hold_until:
                    move_dir = Vector3.ZERO
                    stance = "prone" if _bot_is_sniper() else "crouch"
                    ads = _bot_is_sniper()
                    var scan := sin(now * 0.35 + float(get_instance_id() % 7))
                    _turn_yaw_toward((PI / 2.0 if team == 1 else -PI / 2.0)
                        + scan * 0.45, delta, 1.1)
                    _apply_stance()
                else:
                    _bot_hold_until = 0.0
                    if match_ref:
                        match_ref.bot_new_route(self)
            elif to_wp.length() < 1.6:
                _bot_route_idx += 1
                if _bot_route_idx >= _bot_route.size() and match_ref:
                    # Child AS: resume=true -- route-end par bot enemy
                    # spawn par hota hai, fresh spawn-frame route
                    # pass-by se wapas aakhri point par loop banata
                    # tha (seed99). match.gd ab return trip deta hai.
                    match_ref.bot_new_route(self, true)
            else:
                move_dir = to_wp.normalized()
                _turn_yaw_toward(atan2(-move_dir.x, -move_dir.z), delta, 5.5)
                # anchors hold their lane instead of rushing the enemy hut;
                # v1.9: never sprint mid-reload (sprint cancels the reload
                # and the bot arrived with an empty mag) or while hurt
                sprinting = bot_role != "anchor" and int(ammo[weapon_id]) > 0 \
                    and not is_reloading() and health >= 38.0
                speed = 5.8 if sprinting else 4.6
                if wp.y > global_position.y + 0.5:
                    speed = 5.0  # climb waypoint ahead: controlled approach
    # v1.4 bot/player rule alignment:
    # - sprinting cancels reload (mag NOT refilled), same as the player
    # - landing recovery caps speed x0.55, same windows as the player
    # - weapon-switch lock blocks ADS until the raise mostly finishes
    if sprinting and is_reloading():
        cancel_reload()
    if now < _land_recover_until:
        speed *= 0.55
    if now < _switch_until:
        ads = false
    # Child AO yield: doorway/body deadlock se peeche hatna asal walk
    # hai (separation nudge nahi) -- doosra banda guzar jata hai, phir
    # route/combat movement wapas. Fire control upar ho chuka, yield
    # mein bhi bot fire karta rehta hai.
    if now < _bot_yield_until and _bot_yield_dir.length() > 0.1:
        move_dir = _bot_yield_dir
        speed = 3.4
        sprinting = false
        stance = "stand"
        _apply_stance()
    # bots vault/climb on routes and advances: running into crouch cover
    # or a step crate mantles over/onto it instead of detouring/sticking.
    # Throttled probe; try_vault itself verifies obstacle + landing.
    _bot_vault_probe_t -= delta
    if _bot_vault_probe_t <= 0.0 and is_on_floor() and stance == "stand" \
            and move_dir.length() > 0.1 and speed >= 4.4 and not ads:
        var climb_ahead := _bot_route_idx < _bot_route.size() \
            and (_bot_route[_bot_route_idx] as Vector3).y \
                > global_position.y + 0.5
        _bot_vault_probe_t = 0.10 if climb_ahead else 0.28
        if try_vault(move_dir):
            return
    # v3.1 bots slide occasionally on a sprinting advance/route.
    # v3.5 purposeful slides: dive into cover when hurt/reloading,
    # slide the wide-swing trick, plus the ambient route slide --
    # with per-slide hold variety (short/long) and a bot cooldown so
    # it reads as a move, not a gait. Not snipers, not mid-reload.
    if not sliding and is_on_floor() and not _bot_is_sniper() \
            and not is_reloading() and move_dir.length() > 0.1 \
            and now >= _bot_slide_cd_until:
        var cover_slide := _bot_want_cover_now and speed >= 5.0 \
            and _bot_cover_dist > 2.2 and _bot_cover_dist < 6.5
        var trick_slide := _bot_trick == "wide_swing" and speed >= 4.4
        var route_slide := sprinting and speed >= 5.4
        var chance := 0.0
        if cover_slide:
            chance = 0.85 * bot_difficulty
        elif trick_slide:
            chance = 1.4 * bot_difficulty
        elif route_slide:
            chance = 0.10 * bot_difficulty
        if chance > 0.0 and randf() < delta * chance:
            velocity.x = move_dir.x * maxf(speed, 5.0)
            velocity.z = move_dir.z * maxf(speed, 5.0)
            if try_slide(move_dir):
                _bot_slide_held = randf() < 0.55
                _bot_slide_cd_until = now \
                    + randf_range(3.0, 6.0) / bot_difficulty
    if sliding:
        stance = "crouch"
        _apply_stance()
        ads = false
        var bsv := _slide_velocity(delta, move_dir, _bot_slide_held)
        if bsv != Vector3.INF:
            move_dir = _slide_dir
            speed = bsv.length()
    rotation.y = yaw
    if sliding:
        velocity.x = move_dir.x * speed
        velocity.z = move_dir.z * speed
    else:
        # v4.8: bots accelerate/brake like the player (was instant snap)
        var bstep := accel_step(Vector2(velocity.x, velocity.z),
            Vector2(move_dir.x, move_dir.z) * speed, delta,
            is_on_floor())
        velocity.x = bstep.x
        velocity.z = bstep.y
    var bot_prev_vy := velocity.y
    var bot_was_floor := is_on_floor()
    if not is_on_floor():
        velocity.y -= _gravity * delta
    elif velocity.y < 0.0:
        velocity.y = -0.5
    var prev_pos := global_position
    move_and_slide()
    if is_on_floor() and not bot_was_floor:
        _note_landing(-bot_prev_vy, false)  # jump-peek/trick landings
    # stuck? jump; stuck long? sidestep out + fresh route. NEVER teleport:
    # the old random +-1.5 m teleport could land a bot inside a wall/crate
    # or inside another player (visible mixing/clipping glitch).
    # v4.4: the timer used to accumulate ONLY on grounded frames while
    # its own jump kept the bot airborne most of each arc, so the
    # 1.2 s threshold took ~50 s of wall-pushing (spawn-room wall,
    # container side, head-on teammate deadlock all held whole
    # matches). Accumulate real time while intended movement makes
    # <25% progress, jump once per episode, then sidestep + resume
    # route (trimmed to here, not back to the spawn exit).
    if move_dir.length() > 0.1:
        var moved := Vector2(global_position.x - prev_pos.x, global_position.z - prev_pos.z).length()
        # Child AS wall-slide (seed13 target10): Raptor warehouse west
        # door post (-10,1) par combat strafe mein vel 1.2 / intended
        # ~3.4 = 0.35 ratio par 6 s+ phansa -- 0.25 threshold isay
        # "movement" gin kar reset ho jata tha, aur anchor bhi nahi
        # pakarta tha (oscillation 0.7 m cross kar jati thi). Ground
        # accel rate 20/s hai, flip transient <0.2 s, is liye 0.42
        # threshold normal strafe/advance ko false-positive nahi deta.
        if moved < speed * delta * 0.42:
            _bot_stuck_t += delta
            if _bot_stuck_t > 0.4 and is_on_floor() \
                    and not _bot_stuck_jumped:
                if try_vault(move_dir):
                    _bot_stuck_t = 0.0
                    _bot_stuck_jumped = false
                    return
                velocity.y = 5.0
                _bot_stuck_jumped = true
            if _bot_stuck_t > 1.2:
                _bot_stuck_t = 0.0
                _bot_stuck_jumped = false
                _bot_stuck_recover(move_dir, now)
        else:
            _bot_stuck_t = 0.0
            _bot_stuck_jumped = false
    else:
        _bot_stuck_t = 0.0
        _bot_stuck_jumped = false
    # Child AO anchor progress: seed58 target10 par Falcon+Jawan dono
    # warehouse west door (-10,1) par 6+ s net-still thay, vel 3-4
    # ke saath. Per-frame moved-check separation/body pushes ko
    # "movement" gin kar reset ho jata tha, aur recovery (sidestep +
    # resume route) dono ko wohi lane/waypoint wapas de deti thi --
    # deadlock loop. Net displacement anchor se napo: intent hai,
    # cover-hold/prone-hold nahi, phir bhi 1.6 s mein 0.7 m nahi
    # hila to asal stuck hai, chahe har frame kuch hil raha ho.
    # Strafe/advance mein displacement 0.7 m foran cross karke anchor
    # reset kar deta hai, is liye open fight false-positive nahi.
    if move_dir.length() > 0.1 and not _bot_at_cover \
            and stance != "prone" and now >= _bot_yield_until:
        # AW seed5: Cobra warehouse east wall (10,-2) par wp (8,0)
        # ki taraf oscillation mein 6 s+ phansa, vel 2.7, stuck_eps 0
        # -- oscillation 0.7 m anchor baar baar cross kar ke timer
        # reset kar deti thi. Route/retreat mein sirf displacement
        # progress nahi: goal (waypoint/cover) se faasla bhi kam
        # hona chahiye. Combat (target hai) mein strafe jaiz hai,
        # wahan purana displacement-only rule.
        var goal := Vector3.INF
        if _bot_target == null and _bot_route_idx < _bot_route.size():
            goal = _bot_route[_bot_route_idx]
        elif now < _bot_retreat_until and _bot_cover_pos != Vector3.INF:
            goal = _bot_cover_pos
        var goal_d := -1.0
        if goal != Vector3.INF:
            goal_d = Vector2(global_position.x - goal.x,
                global_position.z - goal.z).length()
        if _bot_anchor_pos == Vector3.INF:
            _bot_anchor_pos = global_position
            _bot_anchor_t = 0.0
            _bot_anchor_goal_d = goal_d
        var net := Vector2(global_position.x - _bot_anchor_pos.x,
            global_position.z - _bot_anchor_pos.z).length()
        var progressed := net >= 0.7 and (goal_d < 0.0
            or _bot_anchor_goal_d < 0.0
            or goal_d < _bot_anchor_goal_d - 0.25)
        if progressed:
            _bot_anchor_pos = global_position
            _bot_anchor_t = 0.0
            _bot_anchor_goal_d = goal_d
        else:
            if net >= 0.7:
                # hil raha hai magar goal ki taraf nahi: anchor aage
                # barhao, timer chalne do (oscillation pakri jayegi)
                _bot_anchor_pos = global_position
                if goal_d >= 0.0 and _bot_anchor_goal_d >= 0.0:
                    _bot_anchor_goal_d = minf(_bot_anchor_goal_d, goal_d)
            _bot_anchor_t += delta
            if _bot_anchor_t > 1.6:
                _bot_anchor_pos = global_position
                _bot_anchor_t = 0.0
                _bot_anchor_goal_d = goal_d
                _bot_stuck_recover(move_dir, now)
    else:
        _bot_anchor_pos = global_position
        _bot_anchor_t = 0.0
        _bot_anchor_goal_d = -1.0

## Child AO stuck recovery, escalating. Episode 1: blocker se door +
## peeche yield-walk (doorway khali karo, doosra guzre), strafe/peek
## side flip. Episode 2+ (12 s cluster ke andar): resume route lekin
## current lane avoid -- purani recovery dono stuck teammates ko wohi
## lane/waypoint deti thi aur deadlock dobara ban jata tha. At cover
## par route reset ghalat tha (combat branch route use hi nahi karta,
## cover_pos reset hokar wohi point re-pick hota tha): sirf peek side
## flip + hide khatam, doosri taraf se peek karo.
func _bot_stuck_recover(move_dir: Vector3, now: float) -> void:
    if now - _bot_stuck_ep_at > 12.0:
        _bot_stuck_eps = 0
    _bot_stuck_ep_at = now
    _bot_stuck_eps += 1
    _bot_strafe = -_bot_strafe
    _bot_peek_side = -_bot_peek_side
    if _bot_at_cover:
        _bot_hide_until = 0.0
        _bot_peek_until = now + 0.8
        return
    var away := Vector3.ZERO
    var nearest := 1.7
    if match_ref:
        for p in match_ref.players:
            if p == self or not p.alive:
                continue
            var d := global_position.distance_to(p.global_position)
            if d < nearest:
                nearest = d
                away = global_position - p.global_position
                away.y = 0.0
    if away.length() < 0.05:
        away = Vector3(-move_dir.z, 0, move_dir.x) * _bot_strafe
    var back := -move_dir.normalized() if move_dir.length() > 0.1 \
        else Vector3.ZERO
    _bot_yield_dir = (away.normalized() * 0.85 + back * 0.65).normalized()
    # stagger: dono stuck bots aik saath wapas na ghusen
    _bot_yield_until = now + randf_range(0.55, 0.95) \
        + 0.25 * float(mini(_bot_stuck_eps, 3))
    if _bot_stuck_eps >= 2 and match_ref:
        match_ref.bot_new_route(self, true, bot_lane)

func _bot_maybe_grenade(now: float, dist: float, delta: float) -> void:
    if grenades <= 0 or now <= _bot_grenade_cd or bot_difficulty < 0.6:
        return  # Easy bots keep their frags in the pouch
    if dist < 10.0 or dist > 24.0 or now - _bot_seen_at < 2.0:
        return
    # Child AS: grouped/teammate scan (8 distance_to) har physics
    # frame har bot par chalta tha, jabke throw chance per-second
    # hai. 12 Hz poll + chance poll-interval se scale -- rate waisa.
    _bot_grenade_poll_t -= delta
    if _bot_grenade_poll_t > 0.0:
        return
    _bot_grenade_poll_t = 0.08
    delta = 0.08
    # grouped enemies or a target holding one spot = frag it, cooked so
    # it bursts on arrival instead of bouncing away
    var grouped := 0
    for p in match_ref.players:
        if p.team != team and p.alive \
                and p.global_position.distance_to(_bot_target.global_position) < 4.5:
            grouped += 1
        # v1.9: a teammate already on top of the target = wasted frag
        if p != self and p.team == team and p.alive \
                and p.global_position.distance_to(_bot_target.global_position) < 4.0:
            return
    # per-second probabilities (this runs every physics frame)
    var chance := 0.05 * bot_difficulty
    if grouped >= 2:
        chance = 0.35 * bot_difficulty
    elif health < 45.0:
        chance = 0.18 * bot_difficulty  # hurt bot frags to break the push
    if randf() < chance * delta:
        if _bot_throw_at(_bot_target.global_position):
            _bot_grenade_cd = now + randf_range(10.0, 16.0)
        else:
            _bot_grenade_cd = now + 3.0  # arc blocked, retry later

## v1.9 ballistic bot throw. The old fixed 19-degree arc overshot a
## 10 m target by ~3.6 m and fell ~5 m short at 27 m, with no wall
## check (frags bounced off warehouse walls back at the thrower).
## Now: solve the low-arc elevation for the distance at full throw
## speed, jitter the aim point by difficulty, verify the arc actually
## clears world geometry, and set the fuse to burst just after
## landing. Returns false (no frag spent) when the arc is blocked.
func _bot_throw_at(target_pos: Vector3) -> bool:
    var jitter := 1.9 / bot_difficulty
    var aim := target_pos + Vector3(randf_range(-jitter, jitter), 0,
        randf_range(-jitter, jitter))
    var to := aim - global_position
    to.y = 0
    var dist := to.length()
    if dist < 8.0 or dist > 25.0:
        return false
    yaw = atan2(-to.x, -to.z)
    rotation.y = yaw
    var speed := Weapons.GRENADE_THROW_SPEED
    var grav := 14.0  # match.gd grenade gravity
    var sin2 := clampf(dist * grav / (speed * speed), 0.05, 0.98)
    var elev := 0.5 * asin(sin2)
    # arc clearance: step the trajectory, raycast each segment against
    # world geometry; a hit well short of the target means wall/roof
    var origin := eye_pos()
    var vel := (to.normalized() * cos(elev) + Vector3.UP * sin(elev)) * speed
    var pos := origin
    var space := get_world_3d().direct_space_state
    var flight := 0.0
    for i in range(28):
        var next := pos + vel * 0.08
        var query := PhysicsRayQueryParameters3D.create(pos, next, 1)
        query.exclude = [get_rid()]
        var hit := space.intersect_ray(query)
        if not hit.is_empty():
            var hit_pos: Vector3 = hit["position"]
            if Vector2(hit_pos.x - aim.x, hit_pos.z - aim.z).length() > 3.0 \
                    and hit_pos.y > 0.35:
                if match_ref:
                    match_ref.bot_stats["grenade_blocked"] += 1
                return false
            break  # lands at/near the target (or ground): good throw
        pos = next
        vel.y -= grav * 0.08
        flight += 0.08
        if pos.y < 0.1:
            break
    var fuse := clampf(flight + 0.40, 0.75, Weapons.GRENADE_FUSE)
    throw_grenade(false, fuse, false, 1.0, elev)
    return true

func _bot_perceive(now: float) -> void:
    if match_ref == null:
        return  # AW: match ke baghair bot (test/lobby) crash na kare
    var best: Player = null
    var best_score := 1e9
    var range_max := clampf(55.0 * bot_difficulty, 38.0, 62.0)
    for p in match_ref.players:
        if p.team == team or not p.alive:
            continue
        var dist := global_position.distance_to(p.global_position)
        if dist > range_max:
            continue
        # Child AG: LOS point follows the target's real capsule --
        # fixed 1.25 m meant prone enemies behind low cover were
        # invisible even with head/shoulders showing, and standing
        # targets behind 1.3 m cover counted as seen.
        if not match_ref.has_los(eye_pos(), p.global_position
                + Vector3(0, clampf(p.stance_top() * 0.72, 0.45, 1.30), 0), self):
            continue
        # focus fire: prefer the enemy a teammate is already engaging,
        # and finish wounded targets — team coordination, not lone rushes
        var score := dist
        if p.health < 45.0:
            score -= 9.0
        for mate in match_ref.players:
            if mate != self and mate.team == team and mate.mode == "bot" \
                    and mate._bot_target == p:
                score -= 7.0
                break
        if score < best_score:
            best = p
            best_score = score
    if best:
        _bot_last_known = best.global_position
        _bot_last_known_at = now
    if best != _bot_target:
        # Child AG: reaction grace. Switching between two visible
        # enemies (focus-fire score flips) or re-acquiring after a
        # brief peek used to restart the full reaction delay every
        # perceive tick -- bot stared, never fired. Only a real
        # contact gap (>0.55 s with nobody seen) pays reaction again;
        # a switch keeps the clock already paid.
        var had_contact := _bot_target != null \
            or now - _bot_target_lost_at < 0.55
        _bot_target = best
        if best:
            if not had_contact:
                _bot_seen_at = now
                _bot_first_shot_pending = true
            _bot_cover_pos = Vector3.INF
        else:
            _bot_target_lost_at = now

# ---------------- foot IK (v0.7.0, guarded) ----------------
# Two-bone SkeletonIK3D per leg + a ground raycast under each animated
# foot, so standing/crouched feet plant on uneven props (crate edges,
# barriers, container steps) instead of floating/clipping. Guarded hard
# because a bad IK solve reads worse than no IK:
#  - only alive, stand/crouch, grounded, near-still (idle/slow shuffle);
#    prone, airborne, sprint/run cycles and death fade it fully out
#  - target clamped to +-0.42 m of the animated foot and the player
#    origin, hit normal must be floor-like, max interpolation 0.85
#  - toggle: foot_ik_enabled (per player) / GS setting "foot_ik"
# No pelvis drop: one foot up bends that knee, the other leg stays as
# animated (pelvis adjustment is the risky part, deliberately skipped).

func _setup_foot_ik() -> void:
    if _skel == null:
        return
    for side in ["Left", "Right"]:
        var root_bone: String = "mixamorig_" + side + "UpLeg"
        var tip_bone: String = "mixamorig_" + side + "Foot"
        if _skel.find_bone(root_bone) < 0 or _skel.find_bone(tip_bone) < 0:
            continue
        var target := Node3D.new()
        target.name = "FootIKTarget" + side
        add_child(target)
        var ik := SkeletonIK3D.new()
        ik.name = "FootIK" + side
        ik.root_bone = root_bone
        ik.tip_bone = tip_bone
        _skel.add_child(ik)
        ik.target_node = ik.get_path_to(target)
        ik.interpolation = 0.0
        # No magnet pole: a guessed pole twisted the knees inward in QA;
        # FABRIK from the animated pose keeps the clip's knee direction.
        ik.use_magnet = false
        ik.start()
        _foot_ik[side] = {"ik": ik, "target": target,
            "bone": _skel.find_bone(tip_bone), "amount": 0.0}

func _foot_ik_wanted(speed: float) -> bool:
    if not foot_ik_enabled or not bool(GS.settings.get("foot_ik", true)):
        return false
    if not alive or frozen or stance == "prone" or is_vaulting():
        return false
    if speed > (0.9 if stance == "crouch" else 1.4):
        return false
    if mode != "remote" and not is_on_floor():
        return false
    return true

func _update_foot_ik(delta: float, speed: float) -> void:
    if _foot_ik.is_empty() or _skel == null:
        return
    var wanted := _foot_ik_wanted(speed)
    var space := get_world_3d().direct_space_state if is_inside_tree() else null
    # Child Y: khara banda har frame 2 raycast karta tha; plant target
    # 30 Hz par bhi waisa hi lagta hai (amount lerp har frame chalta
    # hai). Phase name-hash se, taake squad aik frame mein na mare.
    _foot_ik_frame += 1
    var probe := (_foot_ik_frame + absi(hash(pname)) % 2) % 2 == 0
    for side in _foot_ik:
        var spec: Dictionary = _foot_ik[side]
        var ik: SkeletonIK3D = spec["ik"]
        var amount: float = spec["amount"]
        var target_pos: Vector3 = spec.get("cached_pos", Vector3.ZERO)
        var have_target: bool = wanted and bool(spec.get("cached_ok", false))
        if wanted and space and probe:
            have_target = false
            var foot_world: Vector3 = (_skel.global_transform
                * _skel.get_bone_global_pose(int(spec["bone"]))).origin
            # only plant a foot the clip has near the ground
            if foot_world.y - global_position.y < 0.62:
                var query := PhysicsRayQueryParameters3D.create(
                    foot_world + Vector3(0, 0.55, 0),
                    foot_world + Vector3(0, -0.70, 0), 1)
                query.exclude = [get_rid()]
                var hit := space.intersect_ray(query)
                if not hit.is_empty() and (hit["normal"] as Vector3).y > 0.55:
                    # ankle height above the sole, clamped near origin
                    target_pos = hit["position"] + Vector3(0, 0.10, 0)
                    target_pos.y = clampf(target_pos.y,
                        global_position.y - 0.35, global_position.y + 0.52)
                    var dy := target_pos.y - foot_world.y
                    if absf(dy) > 0.03 and absf(dy) < 0.38:
                        have_target = true
        if probe or not wanted:
            spec["cached_pos"] = target_pos
            spec["cached_ok"] = have_target
        var goal := 0.70 if have_target else 0.0
        amount = lerpf(amount, goal, clampf(delta * 7.0, 0.0, 1.0))
        if amount < 0.01:
            amount = 0.0
        spec["amount"] = amount
        _foot_ik[side] = spec
        if have_target and amount > 0.0:
            (spec["target"] as Node3D).global_position = target_pos
        ik.interpolation = amount
