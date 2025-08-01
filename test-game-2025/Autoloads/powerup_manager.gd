extends Node

var three_button_menu_scene: PackedScene = preload("res://Scenes/Screen/three_button_menu.tscn")


@export var _all_powerups: Array[powerupres] =[
	preload("uid://cjnw8fwkmymsl"),
	preload("uid://nn620afebpcg"),
	preload("uid://dfu4g8ldrdlrb"),
	preload("uid://df8mlk2ukfl47")
]
#var _all_powerups: Array = [as
	#{
		#"powerup_name": "Speedy boi",
		#"powerup_type": "Passive",
		#"description": "Speed so fast it breaks the game.",
		#"image": load("res://icon.png"),
		#"ability": {
			#"target": "player_speed",
			#"impact": 3
		#}
	#},
	#{
		#"powerup_name": "Sleepyhead",
		#"powerup_type": "Limited use",
		#"description": "Fixes the code in your dreams.",
		#"image": load("res://icon.png"),
		#"ability": {
			#"target": "code",
			#"impact": 0 # never sleep everyone
		#}
	#},
	#{
		#"powerup_name": "Not implemented",
		#"powerup_type": "Start of round",
		#"description": "Does literally nothing.",
		#"image": load("res://icon.png"),
		#"ability": {
			#"target": "nothing",
			#"impact": 0 # idk not passive
		#}
	#},
	#{
		#"powerup_name": "Test",
		#"powerup_type": "Passive",
		#"description": "Turns enemies into babies.",
		#"image": load("res://icon.png"),
		#"ability": {
			#"target": "enemy_size",
			#"impact": 0.2
		#}
	#}
#]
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
