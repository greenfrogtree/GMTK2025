extends Node2D
@export var tap: AudioStream
@onready var ui_layer = $UILayer


func _on_texture_button_2_button_down() -> void:
	AudioHandler.play_sfx(tap)
	get_tree().change_scene_to_file("res://Scenes/Screen/Title.tscn")
	pass # Replace with function body.
