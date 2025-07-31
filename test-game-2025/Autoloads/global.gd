extends Node

var chairs = []
@export var abilities: Dictionary
var target: String
var impacted_value: String
var impact: float

var powerups: Array[powerupres]

var level = "res://Scenes/Screen/level_test.tscn" #I guess I'll put this here for now

func _ready() -> void:
	SignalBus.start.connect(_on_start)

func _on_start():
	get_tree().change_scene_to_file(level)
	#get_tree().reload_current_scene()
