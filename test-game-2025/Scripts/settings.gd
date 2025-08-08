extends Control
var audio: AudioServer
#region Sliders and Switches
@onready var music_slider: HSlider = $VBoxContainer2/music_slider
@onready var sfx_slider: HSlider = $VBoxContainer3/sfx_slider
@onready var music_switch: CheckButton = $VBoxContainer/MusicSwitch
@onready var sfx_switch: CheckButton =  $VBoxContainer/SFXSwitch
@export var pop: AudioStream
#endregion


var musicOn: bool = true
var SFXOn: bool = true
@onready var music_bus = AudioServer.get_bus_index("Music")
@onready var sound_effect_bus = AudioServer.get_bus_index("SFX")

func _ready():
	music_switch.button_pressed = !AudioServer.is_bus_mute(0)
	music_slider.value = AudioServer.get_bus_volume_db(0)

func _process(delta: float) -> void:
	AudioServer.set_bus_volume_db(0, music_slider.value)
	#AudioServer.set_bus_volume_db(1, sfx_slider.value)
	

func _on_music_switch_button_down() -> void:
	AudioHandler.play_sfx(pop)
	musicOn = !AudioServer.is_bus_mute(0)
	if musicOn:
		AudioServer.set_bus_mute(0, true)
	else:
		AudioServer.set_bus_mute(0, false)

func _on_sfx_switch_button_down() -> void:
	AudioHandler.play_sfx(pop)
	if SFXOn:
		SFXOn = false
		AudioServer.set_bus_mute(1, true)
		#AudioHandler.sfx_on = false
		#AudioServer.set_bus_volume_db(1, -10.0)
		print("tung")
	else:
		SFXOn = true
		#AudioHandler.sfx_on = true
		AudioServer.set_bus_mute(0, false)
		AudioServer.set_bus_volume_db(1, sfx_slider.value)


func _on_goback_button_down() -> void:
	AudioHandler.play_sfx(pop)
	get_tree().change_scene_to_file("res://Scenes/Screen/Title.tscn")
