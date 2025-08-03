extends Node2D

@export var sound: AudioStream
#Do AudioStream.play_sfx(sound)
func _on_area_2d_body_entered(body: Node2D) -> void:
	if "speed" in body:
		fling(body)
	elif body.get_parent() is PathFollow2D:
		var occupant = body.get_parent()
		if occupant.cur_state == occupant.State.CIRCLE: occupant.progress = randf_range(0, occupant.get_parent().curve.get_baked_length())
		if occupant.cur_state == occupant.State.CHAIR: fling(body)

func fling(body):
	var radius = body.global_position.length()
	var angle = randf_range(0, 2 * PI)
	body.global_position = Vector2(radius * cos(angle), radius * sin(angle))
