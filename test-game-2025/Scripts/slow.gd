extends Node2D

@export var slow_speed: int = 30
var body_saved_speed: int = 50

func _on_area_2d_body_entered(body: CharacterBody2D) -> void:
	if body.has_method("slow"):
		body_saved_speed = body.speed
		body.speed -= slow_speed
		print(body.speed)
	if body.get_parent().has_method("slow"):
		body_saved_speed = body.get_parent().speed
		body.get_parent().speed -= slow_speed
		body.get_parent().chair_rush_speed -= slow_speed
		print(body.get_parent().speed)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.has_method("slow"):
		body.speed += slow_speed
	if body.get_parent().has_method("slow"):
		body.get_parent().speed += slow_speed
		body.get_parent().chair_rush_speed += slow_speed
