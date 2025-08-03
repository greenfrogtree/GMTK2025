extends Node

var three_button_menu_scene: PackedScene = preload("res://Scenes/Screen/three_button_menu.tscn")
var particles_pickup_packed: PackedScene = preload("uid://gqt436jh8m8l")

@export var _all_powerups: Array[powerupres] =[
	preload("uid://cjnw8fwkmymsl"),#passive_speed.tres
	preload("uid://nn620afebpcg"),#teriyaki_sauce.tres
	preload("uid://dfu4g8ldrdlrb"),#dash.tres
	preload("uid://df8mlk2ukfl47"),#plate.tres
	preload("uid://b1015ukwf0oou"),#freeze.tres
	preload("uid://cdwl83s81bxm0"), #chair_sit_areas.tres
	preload("uid://bvp4xb2g2dbuu"), #enemy_slowdown.tres
	preload("uid://bea5qeg61q3c8"), #punch.tres
	preload("uid://g2d1dduv8hjs"), #fling.tres
	preload("uid://d1xg3ay5fa2wf") #pick_up.tres
]

var _current_menu_instance: Control = null

var pickups = {}
var newhint
func _ready():
	SignalBus.player_won.connect(_on_player_won)
	SignalBus.powerup_pickup.connect(create_pickup)
	newhint = preload("res://powerup_hint.tscn")
	randomize() # Initialize random number generator for powerup selection
	print("PowerupManager ready. Defined %d powerups." % _all_powerups.size())

func _on_player_won():
	if _all_powerups.size() < 3:
		return

	var available_powerups = _all_powerups.duplicate()
	available_powerups.shuffle()

	var chosen_powerups: Array = []
	for i in range(3):
		chosen_powerups.append(available_powerups.pop_front())

	_display_powerup_menu(chosen_powerups)

func _display_powerup_menu(powerups: Array):
	print("displaying menu")
	if three_button_menu_scene:
		if is_instance_valid(_current_menu_instance):
			_current_menu_instance.queue_free()
		
		_current_menu_instance = three_button_menu_scene.instantiate()
		Global.cur_level_reference.ui_layer.add_child(_current_menu_instance)
		#_current_menu_instance.global_position = Vector2(-240, -135)
		_current_menu_instance.set_variables(powerups)
		_current_menu_instance.show()
	else:
		printerr("three_button_menu_scene is not assigned in PowerupManager.")

# This function is called when a powerup button is clicked.
func _on_powerup_chosen(chosen_powerup_dict: Resource):
	if not is_instance_valid(_current_menu_instance):
		return

	_current_menu_instance.hide()
	_current_menu_instance.queue_free()
	_current_menu_instance = null
	
	print("Powerup chosen: ", chosen_powerup_dict.powerup_name)
	var ability_type = chosen_powerup_dict.powerup_type
	if ability_type == chosen_powerup_dict.PowerUpType.PASSIVE:
		var target = chosen_powerup_dict.target
		Global.passive_mults[target] *= chosen_powerup_dict.impact
	elif ability_type == chosen_powerup_dict.PowerUpType.ACTION:
		non_passive_add(chosen_powerup_dict)
	elif ability_type == chosen_powerup_dict.PowerUpType.SPAWN:
		non_passive_add(chosen_powerup_dict)
	
	for powerup in Global.player_powerups:
		if powerup != chosen_powerup_dict: powerup.uses_from_round = powerup.uses_left
		
	@warning_ignore("standalone_expression")
	SignalBus.next_level.emit
	
	var realHint = newhint.instantiate()
	realHint.text = chosen_powerup_dict.hint
	realHint.icon = chosen_powerup_dict.card_preview
	Global.cur_level_reference.ui_layer.call_deferred("add_child", realHint)

func non_passive_add(powerup, uses = 0):
	if uses == 0: uses = powerup.uses
	if powerup in Global.player_powerups:
		powerup.uses_left += uses
	else:
		powerup.uses_left = uses
		Global.player_powerups.append(powerup)
	powerup.uses_from_round = powerup.uses_left
	SignalBus.bar_powerup_added.emit()
	print("Added non-passive ability to Global.player_powerups.")

func create_pickup():
	var powerup = _all_powerups.pick_random()
	while powerup.powerup_type == powerup.PowerUpType.PASSIVE:
		powerup = _all_powerups.pick_random()
	print("gen", powerup.powerup_name)
	var pickup = TextureRect.new()
	pickup.size = Vector2(64, 64)
	pickup.texture = powerup.card_preview
	var pickup_collider_area = Area2D.new()
	var pickup_collider_shape = CollisionShape2D.new()
	pickup_collider_shape.shape = CircleShape2D.new()
	pickup_collider_shape.shape.radius = 64.0
	pickup_collider_shape.position = Vector2(32.0, 32.0)
	
	pickup_collider_area.add_child(pickup_collider_shape)
	pickup.add_child(pickup_collider_area)
	pickup.scale = Vector2(0.5, 0.5)
	pickup.z_index = 2
	Global.cur_level_reference.add_child(pickup)
	var random_angle = randf_range(0, 2 * PI)
	pickup.position = Vector2(140 * cos(random_angle), 140 * sin(random_angle))
	Global.round_powerups_active[pickup.name] = 2
	if pickups.has(pickup.name):
		pickups[pickup.name + "2"] = powerup
	else:
		pickups[pickup.name] = powerup
	pickup_collider_area.body_entered.connect(claim_powerup.bind(powerup))

func claim_powerup(body:CharacterBody2D, powerup:Resource):
	print("claimed")
	var pickup_remove
	if pickups.find_key(powerup):
		pickup_remove = Global.cur_level_reference.get_node(NodePath(pickups.find_key(powerup)))
	if body.is_in_group("player") and pickup_remove:
		non_passive_add(powerup, 2)
		var particles = particles_pickup_packed.instantiate()
		await get_tree().create_timer(0.1).timeout
		particles.one_shot = true
		body.pixel_perfect_viewport_center.add_child(particles)
		particles.finished.connect(func star_particles(): particles.queue_free())
		
		#some of it crashes check for optimization
		var ultahint = newhint.instantiate()
		ultahint.text = powerup.hint
		ultahint.icon = powerup.image
	#	Global.cur_level_reference.ui_layer.add_child(ultahint)
		Global.cur_level_reference.ui_layer.call_deferred("add_child", ultahint)
	if pickup_remove:
		pickups.erase(pickups.find_key(powerup))
		Global.cur_level_reference.remove_child.call_deferred(pickup_remove)
		pickup_remove.queue_free()
