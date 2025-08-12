extends Control

@export var vertical_box_packed : PackedScene
@export var corner_box_packed : PackedScene
@export var powerups_packed : Dictionary[String,PackedScene]

func _ready():
	print("Powerup bar ready.") 
	_update_powerup_bar()
	SignalBus.bar_powerup_added.connect(_update_powerup_bar)

func _update_powerup_bar():
	clear_children($VBoxContainer)
	clear_children($HBoxContainer)
	
	#placing back containers for all of the powerups
	for powerup in Global.player_powerups:
		if powerup.uses_left <= 0:
			print("tungoti ", powerup.powerup_name)
			if powerup.uses_from_round == 0: 
				print("tungito")
				Global.player_powerups.erase(powerup)

		elif powerup.powerup_type == powerup.PowerUpType.SPAWN: #if the powerup isn't applied directly to a target
			var vertical_box = vertical_box_packed.instantiate()
			vertical_box.powerup = powerup
			$VBoxContainer.add_child(vertical_box)
	
			vertical_box.powerup_button.pressed.connect(place_down_power.bind(powerup))
		elif powerup.powerup_type == powerup.PowerUpType.ACTION: #if not appear in the corner
			var corner_box = corner_box_packed.instantiate()
			corner_box.powerup = powerup
			$HBoxContainer.add_child(corner_box)


func place_down_power(powerup : powerupres):
	print("Clicked on powerup: ", powerup.powerup_name)

	var mouse_clicked = false
	var click_position = Vector2.ZERO
	#when the sidebar is clicked get the position to place down the power
	while not mouse_clicked:
		await get_tree().create_timer(0.01).timeout
		mouse_clicked = Input.is_action_just_pressed("click")
		click_position = Global.cur_level_reference.get_global_mouse_position() +Vector2(-32, -32)
	
	#create a rect with an area2D that'll affect the player's movement
	PowerupManager.selected_powerup = null
	if PowerupManager.hint: PowerupManager.hint.kill()
	
	var powerup_img = TextureRect.new()
	powerup_img.texture = powerup.image
	powerup_img.size = Vector2(64, 64)
	powerup_img.z_index = -1
	
	var instance_powerup = powerups_packed[powerup.active_ability].instantiate()
	powerup_img.add_child(instance_powerup)
	
	Global.cur_level_reference.add_child(powerup_img)
	powerup_img.global_position = click_position
	SignalBus.powerup_sound.emit()
	_update_powerup_bar()
	if powerup.duration_type == 0: #if the duration type is in seconds
		await get_tree().create_timer(powerup.duration).timeout
		Global.cur_level_reference.remove_child(powerup_img)
		powerup_img.queue_free()
	elif powerup.duration_type == 1:#if the duration type is in rounds
		Global.round_powerups_active[powerup_img.name] = powerup.duration

func clear_children(node: Control):
	var children = node.get_children()
	for child in children:
		child.queue_free()
