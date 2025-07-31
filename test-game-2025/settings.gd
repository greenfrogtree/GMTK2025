extends Control

#region Sliders and Switches
@onready var music_slider: HSlider = $music_slider
@onready var sfx_slider: HSlider = $sfx_slider
@onready var music_switch: CheckButton = $MusicSwitch
@onready var sfx_switch: CheckButton = $SFXSwitch
#endregion
var audio: AudioServer
@onready var music_bus = audio.get_bus_index("Music")
@onready var sound_effect_bus = audio.get_bus_index("SFX")

func _process(delta: float) -> void:
	AudioServer.set_bus_volume_db(0, music_slider.value)
	AudioServer.set_bus_volume_db(1, sfx_slider.value)
