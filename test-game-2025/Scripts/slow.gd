extends Node2D

@export var slow_speed_mult: float = 0.5

func _on_area_2d_body_entered(body: CharacterBody2D) -> void:
	if "speed" in body:
		print(body.speed)
		body.speed *= slow_speed_mult
		print(body.speed)
	elif body.get_parent() is PathFollow2D:
		var occupant = body.get_parent()
		if occupant.cur_state == occupant.State.CIRCLE:
			occupant.speed *= slow_speed_mult
		elif occupant.cur_state == occupant.State.CHAIR:
			occupant.chair_rush_speed *= slow_speed_mult

func _on_area_2d_body_exited(body: Node2D) -> void:
	if "speed" in body: body.speed /= slow_speed_mult
	elif body.get_parent() is PathFollow2D: 
		var occupant = body.get_parent()
		if occupant.cur_state == occupant.State.CIRCLE:
			occupant.speed /= slow_speed_mult
		elif occupant.cur_state == occupant.State.CHAIR:
			occupant.chair_rush_speed /= slow_speed_mult
