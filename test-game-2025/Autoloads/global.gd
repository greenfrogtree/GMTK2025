extends Node

var chairs = []
var level = "res://Scenes/Screen/level_test.tscn" #I guess I'll put this here for now

func _ready() -> void:
	SignalBus.start.connect(_on_start)

func _on_start():
	get_tree().change_scene_to_file(level)
	#get_tree().reload_current_scene()
