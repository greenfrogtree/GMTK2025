extends Node2D

var placed := false

func _ready() -> void:
	drop()
	self_modulate = Color(1,1,1,0)
	global_rotation_degrees = 0
	SignalBus.music_started.connect(drop)
	SignalBus.music_stopped.connect(lift)
	SignalBus.all_chairs_taken.connect(drop)

func drop():
	global_rotation_degrees = 0
	if placed == false:
		$AnimationPlayer.play("drop")
		placed = true

func lift():
	global_rotation_degrees = 0
	if placed == true:
		$AnimationPlayer.play("lift")
		placed = false
