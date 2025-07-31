extends Control
@export var buttons: Array[Control]



#Call this with array of the 3 resources' powerups
func set_variables(resources: Array):
	for num in range(resources.size()):
		buttons[num].set_details(resources[num])
