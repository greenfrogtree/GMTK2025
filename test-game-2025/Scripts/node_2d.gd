extends Node2D
var music_on = true
func _process(delta: float) -> void:
	pass
	if Input.is_action_just_pressed("debug1"):
		if music_on:
			music_stop()
			music_on = false
		else:
			music_start()
			music_on = true

#region Music start and stop functio n s
func music_stop():
	SignalBus.emit_signal("music_stopped")
	for chair in Global.chairs:
		chair.taken = false
		chair.sit_detector.get_child(0).disabled = false
	
		
func music_start():
	for chair in Global.chairs:
		chair.eject()
	SignalBus.emit_signal("music_started")
