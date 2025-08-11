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
var ultahint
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
	
	pickups = {}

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
		powerup.uses_from_round = powerup.uses_left
		
	#var realHint = newhint.instantiate()
	#realHint.text = chosen_powerup_dict.hint
	#realHint.icon = chosen_powerup_dict.card_preview
	#Global.cur_level_reference.ui_layer.call_deferred("add_child", realHint)

func non_passive_add(powerup, uses = 0):
	if uses == 0: uses = powerup.uses
	if powerup in Global.player_powerups:
		powerup.uses_left += uses
	else:
		powerup.uses_left = uses
		Global.player_powerups.append(powerup)
	SignalBus.bar_powerup_added.emit()
	print("Added non-passive ability to Global.player_powerups.")

func create_pickup():
	var powerup = choose_pickup_powerup()
	if not powerup: return
	print("gen", powerup.powerup_name)
	var pickup = TextureRect.new()
	pickup.size = Vector2(64, 64)
	pickup.texture = powerup.card_preview
	var pickup_collider_area = Area2D.new()
	var pickup_collider_shape = CollisionShape2D.new()
	pickup_collider_shape.shape = CircleShape2D.new()
	pickup_collider_shape.shape.radius = 32.0
	pickup_collider_shape.position = Vector2(32.0, 32.0)
	
	pickup_collider_area.add_child(pickup_collider_shape)
	pickup.add_child(pickup_collider_area)
	pickup.scale = Vector2(0.5, 0.5)
	pickup.z_index = 2
	Global.cur_level_reference.add_child(pickup)
	var random_angle = randf_range(0, 2 * PI)
	pickup.position = Vector2((130 + randi_range(-10, 10)) * cos(random_angle), (130 + randi_range(-10, 10)) * sin(random_angle))
	Global.round_powerups_active[pickup.name] = 2
	if pickups.has(pickup.name):
		pickup.name = powerup.powerup_name + "7"
	pickups[pickup.name] = powerup
	pickup_collider_area.body_entered.connect(claim_powerup.bind(powerup))

func claim_powerup(body:CharacterBody2D, powerup:Resource):
	print("claimed ", powerup.powerup_name)
	var pickup_remove
	if pickups.find_key(powerup):
		print("blaimed ", powerup.powerup_name)
		pickup_remove = Global.cur_level_reference.get_node(NodePath(pickups.find_key(powerup)))
		if not pickup_remove:
			for child in Global.cur_level_reference.get_children():
				if child is TextureRect and not pickup_remove and pickups[child.name] == powerup:
					pickup_remove = child
	if body.is_in_group("player") and pickup_remove:
		print("alaimed ", powerup.powerup_name)
		non_passive_add(powerup, 2)
		#var particles = particles_pickup_packed.instantiate()
		#await get_tree().create_timer(0.1).timeout
		#particles.one_shot = true
		#body.pixel_perfect_viewport_center.add_child(particles)
		#particles.finished.connect(func star_particles(): particles.queue_free())
		
		#some of it crashes check for optimization
		if is_instance_valid(ultahint): Global.cur_level_reference.ui_layer.remove_child(ultahint)
		ultahint = newhint.instantiate()
		ultahint.text = powerup.hint
		ultahint.icon = powerup.card_preview

		#Global.cur_level_reference.ui_layer.get_child(1).text = powerup.hint

		Global.cur_level_reference.ui_layer.add_child(ultahint)
	if pickup_remove:
		pickups.erase(pickups.find_key(powerup))
		pickup_remove.queue_free()

func choose_pickup_powerup():
	var powerup = _all_powerups.pick_random()
	var counter = 0
	while (powerup.powerup_type == powerup.PowerUpType.PASSIVE or powerup in pickups.values()) and counter <= 100:
		powerup = _all_powerups.pick_random()
		counter += 1
	if counter >= 99: powerup = null
	return powerup
