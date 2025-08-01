extends Node2D

enum DIRECTION{LEFT, RIGHT, UP, DOWN}
@export var direction: DIRECTION
@export var conveyor_speed: int = 200


func _on_area_2d_body_entered(body: Node2D) -> void:
	#this shit does not work!!! - Jekuto
	match direction:
		DIRECTION.LEFT: body.velocity.x += conveyor_speed
		DIRECTION.RIGHT: body.velocity.x += conveyor_speed
		DIRECTION.UP: body.velocity.y += conveyor_speed
		DIRECTION.DOWN: body.velocity.y -= conveyor_speed
