extends Node2D

@export var slow_speed: int = 30
var body_saved_speed: int = 50

func _on_area_2d_body_entered(body: CharacterBody2D) -> void:
	if "speed" in body:
		body_saved_speed = body.speed
		body.speed -= slow_speed
	elif body.get_parent() is PathFollow2D:
		var occupant = body.get_parent()
		if occupant.cur_state == occupant.State.CIRCLE:
			print(occupant.speed)
			body_saved_speed = occupant.speed
			occupant.speed -= 6
			print(occupant.speed)
		elif occupant.cur_state == occupant.State.CHAIR:
			body_saved_speed = occupant.chair_rush_speed
			occupant.chair_rush_speed -= slow_speed



func _on_area_2d_body_exited(body: Node2D) -> void:
	if "speed" in body: body.speed = body_saved_speed
	elif body.get_parent() is PathFollow2D: 
		var occupant = body.get_parent()
		if occupant.cur_state == occupant.State.CIRCLE:
			occupant.speed = body_saved_speed
		elif occupant.cur_state == occupant.State.CHAIR:
			occupant.chair_rush_speed = body_saved_speed
