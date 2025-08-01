extends Node

var chairs = []

var player_powerups = []
var passive_mults = {
	"player_speed": 1,
	"enemy_speed": 1,
	"chair_sit_range": 1
}
var round_powerups_active = {}

var level = "res://Scenes/Screen/level_test.tscn" #I guess I'll put this here for now

var cur_level_reference

func _ready() -> void:
	pass
	#SignalBus.start.connect(_on_start)

#func _on_start():
	#get_tree().change_scene_to_file(level)
