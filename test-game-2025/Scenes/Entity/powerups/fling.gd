extends Node2D

func _on_area_2d_body_entered(body: Node2D) -> void:
	if "speed" in body:
		var radius = body.global_position.length()
		var angle = randf_range(0, 2 * PI)
		body.global_position = Vector2(radius * cos(angle), radius * sin(angle))
	elif body.get_parent() is PathFollow2D:
		var occupant = body.get_parent()
		occupant.progress = randf_range(0, occupant.get_parent().curve.get_baked_length())
