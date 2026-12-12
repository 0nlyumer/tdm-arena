extends Node3D
# Slowly orbits the cloud billboards around the arena for a living sky.
# v0.6.0: gentle vertical bob per cloud so the layer does not read as a
# rigid ring; phase from index, no per-cloud script needed.
var speed := 0.0045  # rad/s
var _t := 0.0
var _base_y: Array = []
var _kids: Array = []  # Child AO: get_children() har frame allocate tha

func _ready() -> void:
    _kids = get_children()
    for c in _kids:
        _base_y.append((c as Node3D).position.y)

func _process(delta: float) -> void:
    rotation.y += speed * delta
    _t += delta
    for i in range(mini(_kids.size(), _base_y.size())):
        var c := _kids[i] as Node3D
        c.position.y = _base_y[i] + sin(_t * 0.05 + i * 1.7) * 1.6
