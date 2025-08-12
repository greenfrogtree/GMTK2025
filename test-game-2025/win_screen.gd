extends Node2D
@export var tap: AudioStream
@onready var ui_layer = $UILayer
@export var pop: AudioStream
@export var music: AudioStream

func _ready() -> void:
	Global.player_powerups = []
	Global.passive_mults = {
	"player_speed": 1,
	"enemy_speed": 1,
	"luck": 1 }
	SignalBus.bar_powerup_added.emit()
	AudioHandler.instance_music()
	AudioHandler.set_stream(music)
	AudioHandler.play_music()

func _on_goback_button_down() -> void:
	print("okeijn")
	AudioHandler.play_sfx(pop)
	get_tree().change_scene_to_file("res://Scenes/Screen/Title.tscn")
