extends Node2D

@export var slow_speed: int = 3

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("slow"):
		body.slow(slow_speed)
