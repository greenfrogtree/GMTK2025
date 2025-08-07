extends Node

var musicTween: Tween
var music: AudioStreamPlayer2D
var SFX: AudioStreamPlayer2D
var music_on = true
var sfx_on = true
var music_time
var started = false
#region Special note to all my programmers on this team
# HEY MOTHERFUCKERS! THE NEXT TIME YOU BITCHES TELL ME TO
# MAKE IT BETTER, TELL ME *HOW* TO MAKE IT BETTER, YOU MOTHERFUCKERS ARE SO VAGUE
# AND THEN JUSTIFY IT. IMAGINE YOU'RE A FUCKING ARTIST AND SOME DUMBASS TELLS YOU
# "MAKE IT BETTER". DO YOU SEE HOW FUCKING STUPID YOU SOUND LIKE? "OHHH YOU MADE THE
# SYSTEM SO YOU NEED TO KNOW WHAT TO IMPROVE ON" NO I DONT I HAVE DIFFERENT PERSPECTIVES AND
# STANDARDS ON WHAT MAKES IT BETTER I DO NOT HAVE THE SAME FUCKING THOUGHTS AS YOU AND I DONT
# READ PEOPLES MINDS IM NOT A FUCKING GENIE WAITING TO GRANT YOUR FUCKING WISH LIKE A SLAVE
# SO PLEASE BE MORE SPECIFIC INSTEAD OF VAGUE WHEN BRINGING UP SUGGESTIIONS BECAUSE YOU 
# SOUND SO FUCKING STUPID AND WHEN YOU JUSTIFY IT IT MAKES YOU EVEN MORE FUCKING STUPID
#s

#this is my GMTK vent
# - JECHT 2025-08-02
#endregion


func _ready() -> void:
	SignalBus.music_started.connect(resume_music)
	SignalBus.music_stopped.connect(pause_music)
	SignalBus.powerup_selected.connect(reset_music)
	instance_music()


func instance_music():
	var children = get_children()
	for child in children:
		child.queue_free()
	music = AudioStreamPlayer2D.new()
	music.bus = "Music"
	add_child(music)


func set_stream(audio: AudioStream):
	music.stream = audio

func resume_music():
	music.stream_paused = false
	if music_time != null and !started:
		music.play(music_time)
		started =true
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
