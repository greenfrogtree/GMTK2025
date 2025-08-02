extends Node2D
@export var level_array: Dictionary[String, PackedScene]
@export var dialogue_base: PackedScene
var cur_level
var cur_level_name
func _ready() -> void:
	sequence1()
	SignalBus.player_lost.connect(restart_level)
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
	dialogue(["Hey there, you've found yourself in a pretty ... unfortunate circumstance. You can get out of here, but you'll have to listen closely", 
				"You and all these other sushi are trapped in a twisted game of musical chairs, designed for the entertainment of this sushi bar",
				"You're stuck on this conveyor belt at the beginning, but when the music starts, you've got to make a mad dash for the chairs in the middle",
				"If there are no chairs left and you're not in one, you're a goner",
				"You reading this? I'll explain powerups briefly.",
				"PASSIVE powerups are simple stat boosts to help you. \n ACTION powerups give you an ability, like dash or punch. \n SPAWN powerups spawn different things onto the field.",
				"Use ACTION powerups by pressing their keyboard letter. To use SPAWN powerups, click on the item in the bar to select, then click again to place.",
				"Sometimes, you will find powerup pickups on the field. These give you additional powerup charges, but can be hard to get. Rush to get them before the other sushi do.",
				"Good luck! I believe in you."] )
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
	switch_to_level(level_array[cur_level_name])
