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
	SignalBus.instantiate_hint.connect(add_powerup_hint)
	pass

func add_powerup_hint(powerup: PowerupHint):
	get_parent().add_child(powerup)
