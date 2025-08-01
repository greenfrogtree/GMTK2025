extends Node2D

@export var slow_speed: int = 30
var body_saved_speed: int = 50

func _on_area_2d_body_entered(body: CharacterBody2D) -> void:
	if body.has_method("slow"):
		body_saved_speed = body.speed
		body.speed -= slow_speed
		print(body.speed)



func _on_area_2d_body_exited(body: Node2D) -> void:
	body.speed = body_saved_speed
