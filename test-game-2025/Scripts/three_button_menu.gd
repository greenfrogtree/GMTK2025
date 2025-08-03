# three_button_menu.gd
extends Control
@export var buttons: Array[Control]

#Call this with array of the 3 powerup dictionaries
func set_variables(resources: Array):
	for num in range(resources.size()):
		print("variables being set")
		var powerup_button_instance = buttons[num].get_child(0)
		if powerup_button_instance:
			powerup_button_instance.set_details(resources[num])
			SignalBus.powerup_selected.connect(PowerupManager._on_powerup_chosen)
