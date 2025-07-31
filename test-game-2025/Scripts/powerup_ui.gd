extends Control


@export var powerup_resource: powerupres
@onready var button: Button = $Button


func setup_powerup():
	button.icon = powerup_resource.image



#region use powerup
func _on_button_button_down() -> void:
	if powerup_resource.isOneUse and powerup_resource.isused: return

	
#endregion
