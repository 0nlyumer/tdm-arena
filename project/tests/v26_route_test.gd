extends Node3D
# v2.6.0 route/map validation: bot routes vs the exact-spot measured
# yard elements. Head-height sphere sweep (r=0.34 at y=1.35, so low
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
	MapBuilder.build(self)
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
	# measured element centres are occupied at container height
	# (reference/MEASUREMENTS.md exact spots, both rotational twins)
	for spec in [[25.3, -1.8], [15.7, -4.3], [13.9, 12.0], [5.6, -12.0],
			[14.5, -17.2]]:
		for s in [1.0, -1.0]:
			var pos := Vector3(s * spec[0], 1.35, s * spec[1])
			check("element at measured (%.1f,%.1f)" % [pos.x, pos.z],
				_blocked(pos))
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
