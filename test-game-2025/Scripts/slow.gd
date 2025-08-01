extends Node2D

@export var slow_speed: int = 30
var body_saved_speed: int = 50

func _on_area_2d_body_entered(body: CharacterBody2D) -> void:
	if "speed" in body:
		body_saved_speed = body.speed
		body.speed -= slow_speed
	else:
		var occupant = body.get_parent()
		if occupant.State.CIRCLE:
			body_saved_speed = occupant.speed
			occupant.speed -= slow_speed
		elif occupant.State.CHAIR:
			body_saved_speed = occupant.chair_rush_speed
			occupant.chair_rush_speed -= slow_speed



func _on_area_2d_body_exited(body: Node2D) -> void:
	if "speed" in body: body.speed = body_saved_speed
	else: 
		var occupant = body.get_parent()
		if occupant.State.CIRCLE:
			occupant.speed = body_saved_speed
		elif occupant.State.CHAIR:
			occupant.chair_rush_speed = body_saved_speed
