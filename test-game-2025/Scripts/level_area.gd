extends Area2D


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.hit_box.disabled == false:
			SignalBus.get_eaten.emit(body)
			body.cur_state = body.State.SEATED
			print(body.cur_state)
			await get_tree().create_timer(2).timeout
			SignalBus.player_lost.emit()
