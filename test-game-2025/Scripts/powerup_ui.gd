extends Control

@export var vertical_box_packed : PackedScene
@export var corner_box_packed : PackedScene
@export var powerups_packed : Dictionary[String,PackedScene]

func _ready():
	print("Powerup bar ready.") 
	_update_powerup_bar()
	SignalBus.bar_powerup_added.connect(_update_powerup_bar)

func _update_powerup_bar():
	#deleting all of the boxes in vbox
	for child in $VBoxContainer.get_children():
		child.queue_free()

	#placing back containers for all of the powerups
	for powerup in Global.player_powerups:
		
		if powerup.ui_button == 0: #does the ui need to be on the side
			if not powerup.target: #if the powerup isn't applied directly to a target
				var vertical_box = vertical_box_packed.instantiate()
				vertical_box.powerup = powerup
				$VBoxContainer.add_child(vertical_box)
	
				vertical_box.powerup_button.pressed.connect(_on_powerup_clicked.bind(powerup))
		elif powerup.ui_button == 1: #if not appear in the corner
			print("dash!")
			var corner_box = corner_box_packed.instantiate()
			corner_box.powerup = powerup
			$HBoxContainer.add_child(corner_box)

#powers being used on the scene
func _on_powerup_clicked(powerup: Resource):
	print("Clicked on powerup: ", powerup.powerup_name)
	# assuming all powerups here will be mouse directed
	powerup.uses_left -= 1
	if powerup.uses_left <= 0:
		Global.player_powerups.erase(powerup)
	_update_powerup_bar()
	
	var mouse_clicked = false
	var click_position = Vector2.ZERO
	while not mouse_clicked:
		await get_tree().create_timer(0.01).timeout
		mouse_clicked = Input.is_action_just_pressed("click")
		click_position = Global.cur_level_reference.get_global_mouse_position() +Vector2(-32, -32)
	
	var powerup_img = TextureRect.new()
	powerup_img.texture = powerup.image
	powerup_img.size = Vector2(64, 64)
	
	var instance_powerup = powerups_packed[powerup.active_ability].instantiate()
	powerup_img.add_child(instance_powerup)
	
		# here is where you add collision stuff and whatever
		# to get the abilities working n all
	
	Global.cur_level_reference.add_child(powerup_img)
	powerup_img.global_position = click_position
	if powerup.PowerUpType.LIMITED_USE == powerup.powerup_type:
		await get_tree().create_timer(powerup.duration).timeout
		Global.cur_level_reference.remove_child(powerup_img)
		powerup_img.queue_free()
	elif powerup.PowerUpType.ROUND_START == powerup.powerup_type:
		Global.round_powerups_active[powerup_img.name] = powerup.duration
