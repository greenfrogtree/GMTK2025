extends Node


var music: AudioStreamPlayer2D
func _ready() -> void:
	SignalBus.music_started.connect(resume_music)
	SignalBus.music_stopped.connect(pause_music)
	instance_music()


func instance_music():
	var children = get_children()
	for child in children:
		child.queue_free()

	music = AudioStreamPlayer2D.new()
	add_child(music)
func set_stream(audio: AudioStream):
	music.stream = audio

func resume_music():
	music.stream_paused = false

func pause_music():
	music.stream_paused = true

func play_music():
	print("Playing ", music.stream)
	music.play()

func play_sfx(stream: AudioStream, pitch: float = 0.0):
	var SFX = AudioStreamPlayer2D.new()
	SFX.stream = stream
	SFX.pitch_scale = pitch
	SFX.play()
	await SFX.finished
	SFX.queue_free()
