extends Node


var Audio
var newAudio
func play_audio():
	var stream = preload("res://AUD-20250801-WA0018.mp3")
	newAudio = AudioStreamPlayer2D.new()
	newAudio.stream = stream
	newAudio.play()

func stop_audio(other: String):
	Audio.stream_paused = true

func resume_audio(other: String):
	if newAudio.stream == other:
		newAudio.stream_paused = false
