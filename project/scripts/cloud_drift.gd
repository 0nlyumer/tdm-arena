extends Node3D
# Slowly orbits the cloud billboards around the arena for a living sky.
var speed := 0.0045  # rad/s

func _process(delta: float) -> void:
    rotation.y += speed * delta
