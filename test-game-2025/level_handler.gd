extends Node2D
@export var level_array: Dictionary[String, PackedScene]
@export var dialogue_base: PackedScene
var cur_level
var cur_level_name
var transitioned = false
var transitioning_forward = false
var transitioning_backward = false
var progress_tracker:= 0.0
func _ready() -> void:
	sequence1()
	SignalBus.player_lost.connect(restart_level)
func _process(delta: float) -> void:
	if transitioning_forward:
		progress_tracker += delta * 140
		if progress_tracker >= 74.0:
			transitioning_forward = false
			transitioned = true
			progress_tracker = 75.0
		$CanvasLayer/TextureRect.material.set_shader_parameter("progress",progress_tracker)
	if transitioning_backward:
		progress_tracker -= delta *140
		$CanvasLayer/TextureRect.material.set_shader_parameter("progress",progress_tracker)
		if progress_tracker <= 0.0:
			transitioning_backward = false
			transitioned = false
			progress_tracker = 0.0
func switch_to_level(new_level) -> void:
	if cur_level: cur_level.queue_free()
	var level = new_level.instantiate()
	cur_level = level
	cur_level_name = level_array.find_key(new_level)
	add_child(level)
	
func dialogue(list: Array[String]):
	print("list")
	var _dialogue = dialogue_base.instantiate()
	_dialogue.set_dialogue(list)
	cur_level.ui_layer.add_child(_dialogue)
	_dialogue.dialogue_over.connect(dialogue_over)
	get_tree().set_deferred("paused", true)
	await dialogue_over()
	
func dialogue_over():
	get_tree().paused = false

func sequence1():
	switch_to_level(level_array['tutorial'])
	transition_out()
	dialogue(["Hey there, you've found yourself in a pretty ... unfortunate circumstance. You can get out of here, but you'll have to listen closely", 
				"You and all these other sushi are trapped in a twisted game of musical chairs, designed for the entertainment of this sushi bar",
				"You're stuck on this conveyor belt at the beginning, but when the music starts, you've got to make a mad dash for the chairs in the middle",
				"If there are no chairs left and you're not in one, you're a goner",
				"You reading this? I'll explain powerups briefly.",
				"PASSIVE powerups are simple stat boosts to help you. \n ACTION powerups give you an ability, like dash or punch. \n SPAWN powerups spawn different things onto the field.",
				"Use ACTION powerups by pressing their keyboard letter. To use SPAWN powerups, click on the item in the bar to select, then click again to place.",
				"Sometimes, you will find powerup pickups on the field. These give you additional powerup charges, but can be hard to get. Rush to get them before the other sushi do.",
				"Good luck! I believe in you."])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level1'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level2'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level3'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level4'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level5'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level6'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level7'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level8'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['level9'])
	await SignalBus.powerup_selected
	switch_to_level(level_array['win_screen'])
func restart_level():
	transition_in()
	await get_tree().create_timer(0.75).timeout
	transition_out()
	switch_to_level(level_array[cur_level_name])
func transition_in():
	$AnimationPlayer.play("new_animation_2")
func transition_out():
	$AnimationPlayer.play("new_animation")
