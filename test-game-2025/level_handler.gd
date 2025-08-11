extends Node2D
@export var level_array: Dictionary[String, PackedScene]
@export var dialogue_base: PackedScene
@export var pop: AudioStream
@export var powerup: AudioStream
var cur_level
var cur_level_name
var transitioned = false
var transitioning_forward = false
var transitioning_backward = false
var progress_tracker:= 0.0
func _ready() -> void:
	await get_tree().create_timer(0.2).timeout
	sequence1()
	SignalBus.player_lost.connect(restart_level)
	SignalBus.pop_sound.connect(pop_sound)
	SignalBus.powerup_sound.connect(powerup_sound)
	SignalBus.powerup_choose_sound.connect(powerup_choose_sound)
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
	print(get_child_count())
	add_child(level)
	print(get_child_count())
	
func dialogue(list: Array[String]):
	print("list")
	var _dialogue = dialogue_base.instantiate()
	_dialogue.set_dialogue(list)
	cur_level.ui_layer.add_child(_dialogue)
	_dialogue.dialogue_over.connect(dialogue_over)
	get_tree().set_deferred("paused", true)
	for child in Global.cur_level_reference.get_node("UILayer/EnemyArrowPath").get_children():
		child.queue_free()
	await dialogue_over()
	
func dialogue_over():
	get_tree().paused = false
	SignalBus.bar_powerup_added.emit()
	for child in Global.cur_level_reference.get_node("UILayer/EnemyArrowPath").get_children():
		child.queue_free()

func sequence1():
	switch_to_level(level_array['tutorial'])
	transition_out()
	dialogue(["Hey there, you've found yourself in a pretty ... unfortunate circumstance. You can get out of here, but you'll have to listen closely", 
"You and all these other sushi are trapped in a twisted game of musical chairs, designed for the entertainment of this sushi bar",
"You're stuck on this conveyor belt at the beginning, but when the music stops, you've got to make a mad dash for the chairs in the middle. \nUse WASD or arrow keys to move.",
"If there are no chairs left and you're not in one, you're a goner"])
	await SignalBus.player_won
	dialogue(["Hey, you survived! Let me explain powerups briefly.",
"PASSIVE powerups are stat boosts to help you. \nACTION powerups give you an ability, like dash or punch. \nSPAWN powerups spawn different things onto the field.",
"Use ACTION powerups by pressing their keyboard letter. To use SPAWN powerups, click on the item in the bar to select, then click again to place.",
"Sometimes, you will find powerup pickups on the field. These give you additional powerup charges, but can be hard to get. Rush to get them before the other sushi do.",
"Good luck! I believe in you."])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level1'])
	dialogue(["So... Do you know why you're here?", "...", "You can't remember?", "Well, it's a funny story, but I'll tell you after you win this round."])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level2'])
	dialogue(["Yep, we're back here again.", "Why?", "You see, this sushi bar was really down on their luck, business was slow.", "So, the owner decided to start this little side show, with sushi playing musical chairs.", "What does this have to do with you? Just one more round and I'll tell you."])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level3'])
	dialogue(["Wow, you're good at this game.", "Anyways, we were talking about how you got here.", "Since this show at the sushi bar was such a hit, it took off. So sentient sushi is kind of in high demand right now.", "Imagine my surprise when I found you on my plate at this very sushi bar!"])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level4'])
	dialogue(["Hey look! You were so good at this game we got transferred to the regional championships!", "Can you believe it? There's a regional competition for this freaking game.", "...", "No, I won't let you go."])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level5'])
	dialogue(["What's in it for me?", "Well you see, the winner of these games gets quite a nice reward.", "...",  "No, you don't get a cut."])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level6'])
	dialogue(["Why am I doing this?", "Oh, will it make you feel better if I seriously need the money?", "Nah, I'm just greedy"])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level7'])
	dialogue(["So uhhh, I know you're mad at me, but we made it to the world championships.", "...", "This place is just ridiculous, you'll literally be playing on a floating sushi boat.", "What more could you want?", "...", "Freedom?", "Fine."])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level8'])
	dialogue(["Alright, alright, I said you could have freedom...", "But I didn't say WHEN you'd get it!", "...", "...", "You don't seem to find this as funny as I thought you would."])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['level9'])
	dialogue(["Okay, buddy, here's the situation.", "One more game.", "Just one more.", "I promise this time."])
	await SignalBus.powerup_selected
	transition()
	switch_to_level(level_array['win_screen'])
	dialogue(["Welcome to the WORLD FINALS!!! \nWe've worked so hard to get here, so enjoy yourself a little!", "...", "What do you mean I didn't work hard?", "...", "You still want to be free? \nSeriously? ", "Well, I don't CARE that I promised!", "There's nothing after this anyway, trust me. Now Let me get you some more powerups...", "Hey! Wait, where are you going?!! \nGET BACK HERE!!!!"])
	await SignalBus.bar_powerup_added
	Global.player_powerups = []
	transition()
	switch_to_level(level_array['win_screen_test'])
func restart_level():
	transition_in()
	await get_tree().create_timer(0.75).timeout
	transition_out()
	switch_to_level(level_array[cur_level_name])
func transition():
	transition_in()
	await get_tree().create_timer(0.75).timeout
	transition_out()
func transition_in():
	$AnimationPlayer.play("new_animation_2")
func transition_out():
	$AnimationPlayer.play("new_animation")
func pop_sound():
	AudioHandler.play_sfx(pop)
func powerup_sound():
	AudioHandler.play_sfx(powerup)
func powerup_choose_sound():
	$AudioStreamPlayer2D.play()
