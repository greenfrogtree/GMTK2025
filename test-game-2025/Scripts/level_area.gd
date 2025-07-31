extends Area2D


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if body.hit_box.disabled == false:
			SignalBus.get_eaten.emit(body)
			await get_tree().create_timer(2).timeout
			SignalBus.fail.emit()
