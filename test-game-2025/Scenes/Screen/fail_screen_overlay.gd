extends Control

func fade_in(node : Control):
	node.self_modulate = Color(1,1,1,0.5)
	node.position = node.position - Vector2(0,-10)
	var tween = create_tween()
	tween.tween_property(node,"self_modulate",Color(1,1,1,1),0.2)
	print(self_modulate)
	tween.parallel()
	tween.tween_property(node,"position",node.position + Vector2(0,-10),1)


func _on_play_again_button_pressed() -> void:
	SignalBus.start.emit()


func _on_child_entered_tree(node: Node) -> void:
	fade_in(node)
