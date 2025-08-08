extends Node

var musicTween: Tween
var music: AudioStreamPlayer2D
var SFX: AudioStreamPlayer2D
var music_on = true
var sfx_on = true
var music_time
var started = false
#region Special note to all my programmers on this team
# Chi~yo chiyo chiyo chiyono o!
# Doki doki doki doki do-kimi?
# Chi~yo chiyo chiyo chiyono o!
# Suki suki suki sugi chiyono o!
# - Sakura Chiyono O
#endregion


func _ready() -> void:
	SignalBus.music_started.connect(resume_music)
	SignalBus.music_stopped.connect(pause_music)
	SignalBus.powerup_selected.connect(reset_music)
	instance_music()

func _process(delta: float) -> void:
	if music.get_playback_position() + 0.1 > music.stream.get_length():
		music.play()

func instance_music():
	var children = get_children()
	for child in children:
		child.queue_free()
	music = AudioStreamPlayer2D.new()
	music.bus = "Music"
	add_child(music)
	music


func set_stream(audio: AudioStream):
	music.stream = audio

func resume_music():
	#print(music.stream.get_length(), " gk " ,music_time, music.get_playback_position())
	if music_time != null and !started:
		music.play(music_time)
		started =true
	music.stream_paused = false
	musicTween = create_tween()
	musicTween.tween_property(music, "volume_db", 1.0, 1.0)



func pause_music():
	var music_bus_index = AudioServer.get_bus_index("Music")
	musicTween = create_tween()
	musicTween.tween_property(music, "volume_db", -31.0, 1.0)
	print(music.volume_db, "volume")
	await musicTween.finished
	music.stream_paused = true
	music_time = music.get_playback_position()
	started = false


func play_music():
	if !music_on:
		return
	print("Playing ", music.stream)
	music.play()

func play_sfx(stream: AudioStream, pitch: float = 1.0, loudness_adjustment:float = 0.0):
	if !sfx_on:
		return
	SFX = AudioStreamPlayer2D.new()
	print("playing ",  stream)
#	if !SFX.is_playing():
	SFX.stream = stream
	SFX.pitch_scale = pitch
	SFX.volume_db += loudness_adjustment
	add_child(SFX)
	SFX.play()
	await SFX.finished
	if SFX: SFX.queue_free()
func reset_music():
	music_time = null
