extends VBoxContainer

@onready var slow_scene = preload("res://Scenes/Entity/slow.tscn")

func _ready():
	print("Powerup bar ready.") 
	_update_powerup_bar()
	SignalBus.bar_powerup_added.connect(_update_powerup_bar)

func _update_powerup_bar():
	for child in get_children():
		child.queue_free()
	
	for powerup in Global.player_powerups:
		if not powerup.target:
			var powerup_container = VBoxContainer.new()
			var powerup_button = TextureButton.new()
			var uses_label = Label.new()
			
			powerup_button.texture_normal = powerup.image
			powerup_button.pressed.connect(_on_powerup_clicked.bind(powerup))
			
			uses_label.text = str(powerup.uses_left)
			# You will not understand how hard I tried to make the scale automatic
			# I just hgave up in the endsa
			uses_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			powerup_container.add_child(powerup_button)
			powerup_container.add_child(uses_label)
			add_child(powerup_container)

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
	match powerup.active_ability:
		"fast":
			var fast_area = slow_scene.instantiate()
			fast_area.slow_speed_mult = 3
			fast_area.get_node("Area2D/CollisionShape2D").shape = CircleShape2D.new()
			fast_area.get_node("Area2D/CollisionShape2D").shape.radius = 32
			fast_area.get_node("Sprite2D").visible = false
			powerup_img.z_index = -2
			powerup_img.add_child(fast_area)
			fast_area.position = Vector2(32, 32)
			print("godot icon")
		"slow":
			var slow_area = slow_scene.instantiate()
			slow_area.get_node("Area2D/CollisionShape2D").shape = CircleShape2D.new()
			slow_area.get_node("Area2D/CollisionShape2D").shape.radius = 32
			slow_area.get_node("Sprite2D").visible = false
			powerup_img.z_index = -2
			powerup_img.add_child(slow_area)
			slow_area.position = Vector2(32, 32)
			print("cat pic")
		"freeze":
			var slow_area = slow_scene.instantiate()
			slow_area.slow_speed_mult = 0.01
			slow_area.get_node("Area2D/CollisionShape2D").shape = CircleShape2D.new()
			slow_area.get_node("Area2D/CollisionShape2D").shape.radius = 32
			slow_area.get_node("Sprite2D").visible = false
			powerup_img.z_index = -2
			powerup_img.add_child(slow_area)
			slow_area.position = Vector2(32, 32)
			print("freeeeeze")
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
