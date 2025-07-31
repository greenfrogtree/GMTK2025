# node_2d.gd (Assuming this is your MainGame.gd or a GameController)
extends Node2D

@export var death_animation_packed : PackedScene
@export var fail_screen_packed : PackedScene
var music_on = true

func _ready() -> void:
	SignalBus.get_eaten.connect(spawn_animation)
	SignalBus.fail.connect(spawn_fail_screen)
func _process(_delta: float) -> void:
	#pass # Keep this pass if no other _process logic is needed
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
	#hey so uuuuh I changed it since it kept crashing stuff when reloading the tree
	#Now chairs are reacting when they receive that signal - Astrolo
func music_start():
	SignalBus.emit_signal("music_started")
	# This loop directly interacts with Global.chairs and chair.gd's 'eject' method
	# This is allowed by the constraint.


##spawn in death for enemies and player animations
func spawn_animation(target):
	print(target)
	var death_animation = death_animation_packed.instantiate()
	death_animation.target = target
	death_animation.camera = $Camera2D
	add_child(death_animation)

##Makes the game over screen appear
func spawn_fail_screen():
	var fail_screen = fail_screen_packed.instantiate()
	$Camera2D.add_child(fail_screen)
	print("SPAWNING IN FAIL SCREEN")
