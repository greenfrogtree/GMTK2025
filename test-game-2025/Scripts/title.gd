extends Control
@export var root_node: Node2D
@export var music: AudioStream

func _ready() ->void:
	AudioHandler.set_stream(music)
	AudioHandler.play_music()
func _on_play_button_down() -> void:
	#SignalBus.start.emit()
	get_tree().change_scene_to_file("res://level_handler.tscn")
func _on_settings_button_down() -> void:
	get_tree().change_scene_to_file("res://Scenes/Screen/settings.tscn")

func _on_quit_button_down() -> void:
	get_tree().quit(0)
