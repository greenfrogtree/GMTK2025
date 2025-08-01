extends Node

var three_button_menu_scene: PackedScene = preload("res://Scenes/Screen/three_button_menu.tscn")


@export var _all_powerups: Array[powerupres] =[
	preload("uid://cjnw8fwkmymsl"),#passive_speed.tres
	preload("uid://nn620afebpcg"),#teriyaki_sauce.tres
	preload("uid://dfu4g8ldrdlrb"),#dash.tres
	preload("uid://df8mlk2ukfl47"),#plate.tres
	preload("uid://b1015ukwf0oou"),#freeze.tres
	preload("uid://cdwl83s81bxm0") #chair_sit_area.tres
]

var _current_menu_instance: Control = null

func _ready():
	SignalBus.player_won.connect(_on_player_won)
	randomize() # Initialize random number generator for powerup selection
	print("PowerupManager ready. Defined %d powerups." % _all_powerups.size())

func _on_player_won():
	print("triggererdaa")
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
		get_tree().get_root().add_child(_current_menu_instance)
		_current_menu_instance.global_position = Vector2(-240, -140)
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
	elif ability_type == chosen_powerup_dict.PowerUpType.LIMITED_USE:
		non_passive_add(chosen_powerup_dict)
	elif ability_type == chosen_powerup_dict.PowerUpType.ROUND_START:
		non_passive_add(chosen_powerup_dict)
		
	SignalBus.start.emit()

func non_passive_add(powerup):
	if powerup in Global.player_powerups:
		powerup.uses_left += powerup.uses
	else:
		powerup.uses_left = powerup.uses
		Global.player_powerups.append(powerup)
	if not powerup.target: SignalBus.bar_powerup_added.emit()
	print("Added non-passive ability to Global.player_powerups.")
