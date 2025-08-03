extends Node2D

@export var slow_speed_mult: float = 3
@export var texture : Texture2D
@export var sound: AudioStream
#Do AudioStream.play_sfx(sound)
func _ready() -> void:
	$Sprite2D.texture = texture


func _on_area_2d_body_entered(body: Node2D) -> void:
	if "speed" in body:
		body.speed *= slow_speed_mult
		print(body.speed)
	elif body.get_parent() is PathFollow2D:
		var occupant = body.get_parent()
		occupant.speed *= slow_speed_mult
		occupant.chair_rush_speed *= slow_speed_mult
func _on_area_2d_body_exited(body: Node2D) -> void:
	if "speed" in body: body.speed /= slow_speed_mult
	elif body.get_parent() is PathFollow2D: 
		var occupant = body.get_parent()
		occupant.speed /= slow_speed_mult
		occupant.chair_rush_speed /= slow_speed_mult
