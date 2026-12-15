extends Node3D
# Route/map validation (GLB rebuild 15 Dec): bot routes vs the
# measured yard elements, spawn buildings and warehouse doors. Head-height sphere sweep (r=0.34 at y=1.35, so low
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
			_sweep(m._route_pts(team, m._lane_xz(team, lane), false),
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
			for p in m._route_pts(team, m._lane_xz(team, lane), false):
				if _blocked(Vector3(p.x, 1.55, p.z)):
					wp_bad = "team%d lane%d %s" % [team, lane, str(p)]
	check("all waypoints clear", wp_bad == "", wp_bad)
	# cover points reachable (not inside geometry)
	var cov_bad := ""
	for c in m.COVER_POINTS:
		if _blocked(Vector3(c.x, 1.55, c.z)):
			cov_bad += " " + str(c)
	check("cover points clear", cov_bad == "", cov_bad)
	# GLB element centres are occupied at cover height
	for spec in [[-22.86, 6.76], [25.34, -8.03], [-27.98, -10.05],
			[28.49, 7.53], [-17.61, -19.18], [19.90, 18.14],
			[-24.27, -6.25], [24.64, 3.85], [-32.63, 6.18],
			[36.57, -7.13], [-11.78, -25.73], [14.51, 25.10],
			[-5.73, 18.92], [8.09, -19.27], [37.22, 16.02],
			[-13.50, 8.25], [13.35, -7.85], [-5.20, -13.64],
			[5.79, 13.62]]:
		var pos := Vector3(spec[0], 1.35, spec[1])
		check("element at GLB (%.1f,%.1f)" % [pos.x, pos.z],
			_blocked(pos))
	# warehouse 24.11x21.46: walls solid, 6 doors clear, centre open
	check("warehouse north wall solid", _blocked(Vector3(4, 1.55, -10.555)))
	check("yard open north of warehouse", not _blocked(Vector3(-1, 1.55, -14.0)))
	check("warehouse east wall solid", _blocked(Vector3(11.885, 1.55, 3)))
	check("warehouse east door clear", not _blocked(Vector3(11.885, 1.55, 0)))
	check("warehouse west side door clear",
		not _blocked(Vector3(-11.885, 1.55, -7.49)))
	check("warehouse east side door clear",
		not _blocked(Vector3(11.885, 1.55, 7.48)))
	check("warehouse side doors clear",
		not _blocked(Vector3(0, 1.55, -10.555))
		and not _blocked(Vector3(0, 1.55, 10.555)))
	check("indoor block solid", _blocked(Vector3(1.62, 1.55, 2.76)))
	check("centre LMG head clear", not _blocked(Vector3(0, 1.55, 0)))
	# spawn buildings: front wall solid between 3 exits each
	check("west spawn wall solid", _blocked(Vector3(-41.2, 1.55, -9.39)))
	check("east spawn wall solid", _blocked(Vector3(45.19, 1.55, 6.24)))
	for ez in [-13.89, -4.89, 4.11]:
		check("west spawn exit clear z=%.2f" % ez,
			not _blocked(Vector3(-41.2, 1.55, ez)))
	for ez in [-7.26, 1.74, 10.74]:
		check("east spawn exit clear z=%.2f" % ez,
			not _blocked(Vector3(45.19, 1.55, ez)))
	for team in [0, 1]:
		var inside_ok := true
		for sp in info["spawns"][team]:
			if not info["hut_bounds"][team].has_point(sp):
				inside_ok = false
			if _blocked(Vector3(sp.x, 1.55, sp.z)):
				inside_ok = false
		check("team%d spawns inside building" % team, inside_ok)
		var b: AABB = info["hut_bounds"][team]
		check("team%d building bounds 11.48x28.48" % team,
			absf(b.size.x - 11.48) < 0.01
			and absf(b.size.z - 28.48) < 0.01, str(b))
	# solid border on the measured fence polygon
	check("border wall solid north", _blocked(Vector3(-3, 1.55, 28.8)))
	check("border wall solid south", _blocked(Vector3(4, 1.55, -31.0)))
	# roof route raised tail sits over the indoor container
	var roof: Array = m._make_roof_route(0, 2)
	var tail: Vector3 = roof[roof.size() - 1]
	var q := PhysicsRayQueryParameters3D.create(
		tail + Vector3(0, 2.0, 0), tail + Vector3(0, -1.0, 0), 1)
	var hit := _space.intersect_ray(q)
	check("roof spot over indoor block roof",
		not hit.is_empty() and hit["position"].y > 2.3,
		"hit_y=%.2f" % (hit["position"].y if not hit.is_empty() else -1.0))
	print("[V26R] SUMMARY checks=", _checks, " failures=", _failures)
	get_tree().quit(_failures)
