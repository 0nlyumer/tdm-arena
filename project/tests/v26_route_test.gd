extends Node3D
# Route/map validation (v2.6 exact-spot yard, v3.0.0 small spawn
# strip + simple front wall + 3 exits): bot routes vs the measured
# yard elements and the spawn wall. Head-height sphere sweep (r=0.34 at y=1.35, so low
# crouch cover the bots vault does not count) along every route
# segment, both teams, all lanes + roof route, jittered samples;
# waypoint + cover-point clearance; measured element centres occupied.
# Run: tools/godot --headless --path project res://tests/v26_route_test.tscn
# Exit code = failures. Sphere y=1.55: above vaultable low cover
# (crouch/sandbag/crate <=1.4 m), below container/train/wall tops.

const MatchScript := preload("res://scripts/match.gd")

var _failures := 0
var _checks := 0
var _space: PhysicsDirectSpaceState3D
var _sphere := SphereShape3D.new()

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[V26R] PASS ", name, " ", detail)
	else:
		_failures += 1
		print("[V26R] FAIL ", name, " ", detail)

func _blocked(pos: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _sphere
	q.transform = Transform3D(Basis.IDENTITY, pos)
	q.collision_mask = 1
	return not _space.intersect_shape(q, 1).is_empty()

func _sweep(pts: Array, label: String) -> void:
	var worst := ""
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		if a.y > 0.1 or b.y > 0.1:
			continue  # raised roof-route tail: climb, checked separately
		var steps := maxi(1, int(a.distance_to(b) / 0.25))
		for k in range(steps + 1):
			var p := a.lerp(b, float(k) / float(steps))
			if _blocked(Vector3(p.x, 1.55, p.z)):
				worst = "seg %d at (%.1f,%.1f)" % [i, p.x, p.z]
				break
		if worst != "":
			break
	check(label + " head-sweep clear", worst == "", worst)

func _ready() -> void:
	_sphere.radius = 0.34
	var info: Dictionary = MapBuilder.build(self)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_space = get_world_3d().direct_space_state
	var m := Node3D.new()
	m.set_script(MatchScript)
	add_child(m)
	seed(26011)
	for team in [0, 1]:
		for lane in [0, 1, 2]:
			_sweep(m._route_pts(team, m.ROUTE_LANES[lane], false),
				"team%d lane%d" % [team, lane])
			for s in range(6):
				_sweep(m._make_route(team, lane, "support"),
					"team%d lane%d jitter%d" % [team, lane, s])
		_sweep(m._make_roof_route(team, 1), "team%d roof" % team)
		# v4.4: spawn -> first waypoint leg too. Route segments alone
		# were clear while the v4.1 spawn room blocked lane 0's run
		# along the strip, so bots pushed its wall whole matches.
		for lane in [0, 1, 2]:
			var first: Vector3 = m._route_pts(team,
				m.ROUTE_LANES[lane], false)[0]
			for sp in info["spawns"][team]:
				_sweep([sp, first], "team%d lane%d spawn%s->first" % [
					team, lane, str(sp.round())])
		var roof_first: Vector3 = m._make_roof_route(team, 1)[0]
		for sp in info["spawns"][team]:
			_sweep([sp, roof_first], "team%d roof spawn%s->first" % [
				team, str(sp.round())])
	# waypoints themselves must not sit inside hard cover
	var wp_bad := ""
	for team in [0, 1]:
		for lane in [0, 1, 2]:
			for p in m._route_pts(team, m.ROUTE_LANES[lane], false):
				if _blocked(Vector3(p.x, 1.55, p.z)):
					wp_bad = "team%d lane%d %s" % [team, lane, str(p)]
	check("all waypoints clear", wp_bad == "", wp_bad)
	# cover points reachable (not inside geometry)
	var cov_bad := ""
	for c in m.COVER_POINTS:
		if _blocked(Vector3(c.x, 1.55, c.z)):
			cov_bad += " " + str(c)
	check("cover points clear", cov_bad == "", cov_bad)
	# Child M reference element centres are occupied at cover height
	for spec in [[-19.0, -3.5], [-16.0, -1.2], [-24.5, 6.0],
			[-14.5, 7.5], [16.0, -7.5], [20.5, 1.5], [23.0, 5.0],
			[18.5, 10.5], [3.0, -12.5], [-4.5, 12.5], [-26.0, -10.5],
			[29.5, 6.0], [-12.07, -14.17]]:
		var pos := Vector3(spec[0], 1.35, spec[1])
		check("element at reference (%.1f,%.1f)" % [pos.x, pos.z],
			_blocked(pos))
	# warehouse rectangle: N/S walls at z=+-5.5, open yard beyond
	check("warehouse north wall solid", _blocked(Vector3(4, 1.55, -5.5)))
	check("yard open north of warehouse", not _blocked(Vector3(-1, 1.55, -9.0)))
	check("warehouse east wall solid", _blocked(Vector3(9.5, 1.55, 3)))
	# v3.0.0 spawn strip: small + simple wall + exactly 3 exits.
	# Wall segments solid, centre gap + both end passages clear,
	# spawns inside the 5.5 m strip, bounds match the strip.
	for sx in [1.0, -1.0]:
		for wz in [-6.25, 6.25]:
			check("spawn wall solid (%.0f,%.1f)" % [sx * 33.5, wz],
				_blocked(Vector3(sx * 33.5, 1.55, wz)))
		for ez in [-11.8, 0.0, 11.8]:
			check("spawn exit clear (%.0f,%.1f)" % [sx * 33.5, ez],
				not _blocked(Vector3(sx * 33.5, 1.55, ez)))
	for team in [0, 1]:
		var strip_ok := true
		for sp in info["spawns"][team]:
			if absf(sp.x) < 33.5 or absf(sp.x) > 39.0 or absf(sp.z) > 12.5:
				strip_ok = false
			if _blocked(Vector3(sp.x, 1.55, sp.z)):
				strip_ok = false
		check("team%d spawns in open strip" % team, strip_ok)
		var b: AABB = info["hut_bounds"][team]
		check("team%d strip bounds 5.5 deep" % team,
			absf(b.size.x - 5.5) < 0.01 and absf(b.size.z - 25.0) < 0.01,
			str(b))
	# open ground in front of the wall: no joined element within
	# 5 m of the wall on the centre line (container edge is 6.8 m)
	for sx in [1.0, -1.0]:
		check("open gap in front of spawn wall x=%.0f" % sx,
			not _blocked(Vector3(sx * 30.0, 1.55, 0.0)))
	# roof route raised tail sits over the indoor container
	var roof: Array = m._make_roof_route(0, 2)
	var tail: Vector3 = roof[roof.size() - 1]
	var q := PhysicsRayQueryParameters3D.create(
		tail + Vector3(0, 2.0, 0), tail + Vector3(0, -1.0, 0), 1)
	var hit := _space.intersect_ray(q)
	check("roof spot over container roof",
		not hit.is_empty() and hit["position"].y > 2.3,
		"hit_y=%.2f" % (hit["position"].y if not hit.is_empty() else -1.0))
	print("[V26R] SUMMARY checks=", _checks, " failures=", _failures)
	get_tree().quit(_failures)
