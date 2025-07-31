extends Control



func _on_play_button_down() -> void:
	SignalBus.start.emit()

func _on_settings_button_down() -> void:
	print("settings")

func _on_quit_button_down() -> void:
	get_tree().quit(0)
