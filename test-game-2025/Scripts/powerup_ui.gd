extends Control


@export var powerup_resource: powerupres


func setup_powerup():
	$Button.text = powerup_resource.description


#region use powerup
func _on_button_button_down() -> void:
	if !powerup_resource.isOneUse: return
	
#endregion
