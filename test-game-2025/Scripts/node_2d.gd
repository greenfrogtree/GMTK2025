# node_2d.gd (Assuming this is your MainGame.gd or a GameController)
extends Node2D

var music_on = true

func _process(delta: float) -> void:
	pass # Keep this pass if no other _process logic is needed
	if Input.is_action_just_pressed("debug1"):
		if music_on:
			music_stop()
			music_on = false
		else:
			music_start()
			music_on = true

#region Music start and stop functions
func music_stop():
	SignalBus.emit_signal("music_stopped")
	# This loop directly interacts with Global.chairs and chair.gd's 'taken' property
	# This is allowed by the constraint.
	for chair in Global.chairs:
		chair.taken = false
		chair.sit_detector.get_child(0).disabled = false
	
		
func music_start():
	SignalBus.emit_signal("music_started")
	# This loop directly interacts with Global.chairs and chair.gd's 'eject' method
	# This is allowed by the constraint.
	for chair in Global.chairs:
		chair.eject()
