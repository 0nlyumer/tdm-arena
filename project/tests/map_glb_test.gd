extends Node3D
# GLB-rebuild measurement/collision proof: raycast heights and
# sphere clearances vs MEASUREMENTS-GLB.md targets.
# Run: tools/godot --headless --path project res://tests/map_glb_test.tscn
var _failures := 0
var _checks := 0
var _space: PhysicsDirectSpaceState3D
var _sphere := SphereShape3D.new()

func check(name: String, ok: bool, detail := "") -> void:
	_checks += 1
	if ok:
		print("[MAPGLB] PASS ", name, " ", detail)
	else:
		_failures += 1
		print("[MAPGLB] FAIL ", name, " ", detail)

func _top_y(x: float, z: float, from_y := 14.0) -> float:
	var q := PhysicsRayQueryParameters3D.create(
		Vector3(x, from_y, z), Vector3(x, -1.0, z), 1)
	var hit := _space.intersect_ray(q)
	return hit["position"].y if not hit.is_empty() else -99.0

func _height(name: String, x: float, z: float, target: float,
		tol := 0.22, from_y := 14.0) -> void:
	var y := _top_y(x, z, from_y)
	check(name, absf(y - target) <= tol,
		"built=%.2f target=%.2f" % [y, target])

func _blocked(pos: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _sphere
	q.transform = Transform3D(Basis.IDENTITY, pos)
	q.collision_mask = 1
	return not _space.intersect_shape(q, 1).is_empty()

func _ready() -> void:
	_sphere.radius = 0.34
	var info: Dictionary = MapBuilder.build(self)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_space = get_world_3d().direct_space_state
	# warehouse heights: ridge 10.54 (+cap), eaves wall 6.93, slope
	_height("warehouse ridge", 0, 0, 10.54, 0.25)
	_height("warehouse slope mid", 0, 6.01, 8.62, 0.30)
	_height("warehouse indoor block", 1.62, 2.76, 3.31, 0.25, 6.0)
	_height("warehouse corner stack out", -13.50, 8.25, 4.18, 0.15)
	_height("warehouse corner stack in", -10.70, 9.00, 3.82, 0.15, 6.0)
	_height("warehouse side fin", -5.20, -13.64, 4.60, 0.25)
	_height("warehouse end wall", -13.72, -5.16, 2.31, 0.20)
	_height("warehouse apron", -13.60, 0, 0.30, 0.22)
	_height("warehouse floor", -9.0, 0, 0.38, 0.12, 3.0)
	# spawn buildings 6.29 roof, upper floor 3.05
	_height("spawn west roof", -44.38, -4.89, 6.29, 0.35)
	_height("spawn east roof", 48.37, 1.74, 6.29, 0.35)
	_height("spawn west upper floor", -48.2, -4.89, 3.05, 0.45, 5.5)
	# containers / trains / pergola / sign / block
	_height("L bar container", -27.98, -10.05, 3.20, 0.18)
	_height("spawn-exit container", -32.63, 6.18, 2.71, 0.18)
	_height("diagonal 0616", -5.73, 18.92, 2.54, 0.18)
	_height("diagonal 0267 roof crate", -13.03, -26.46, 3.78, 0.30)
	_height("train west roof", -22.86, 6.76, 3.58, 0.45)
	_height("train east roof", 25.34, -8.03, 3.58, 0.45)
	_height("pergola NW post/beam", -4.83, -32.18, 4.72, 0.35)
	_height("sign panel", 26.98, 10.59, 5.79, 0.15)
	_height("block east", 37.22, 16.02, 3.73, 0.35)
	_height("crate box", -27.70, -4.22, 1.72, 0.15)
	_height("single box", -19.57, 26.00, 2.39, 0.15)
	_height("flank fin", -1.34, 26.74, 2.31, 0.20)
	_height("border wall+lip", -3.0, 28.8, 3.83, 0.20)
	# ramp tops land on container roofs
	_height("ramp west L top", -29.70, -6.14, 3.20, 0.45)
	_height("ramp east flank top", 21.60, 20.45, 3.20, 0.45)
	# doors clear at head height, walls beside them solid
	for spec in [[-11.885, 0.0], [11.885, 0.0], [0.0, -10.555],
			[0.0, 10.555], [-11.885, -7.49], [11.885, 7.48]]:
		check("door clear (%.1f,%.1f)" % [spec[0], spec[1]],
			not _blocked(Vector3(spec[0], 1.55, spec[1])))
	for spec in [[-11.885, 5.0], [11.885, -5.0], [6.0, -10.555],
			[-6.0, 10.555]]:
		check("wall solid (%.1f,%.1f)" % [spec[0], spec[1]],
			_blocked(Vector3(spec[0], 1.55, spec[1])))
	# no old-map elements at their old spots (open ground now)
	for spec in [[-26.0, -10.5], [-10.5, -17.5]]:
		check("old element gone (%.1f,%.1f)" % [spec[0], spec[1]],
			not _blocked(Vector3(spec[0], 1.55, spec[1])))
	print("[MAPGLB] SUMMARY checks=", _checks, " failures=", _failures)
	get_tree().quit(_failures)
