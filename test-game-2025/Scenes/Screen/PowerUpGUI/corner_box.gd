extends Control

@export var powerup : powerupres
@export var outline_shader : Material

func _ready() -> void:
	if powerup:
		print(get_parent().name)
		$TextureRect.texture = powerup.card_preview
		$Label.text = str(powerup.uses_left)
	else:
		print("didn't get powerup")

func _on_mouse_entered() -> void:
	PowerupManager.create_powerup_hint(powerup, false)

func _on_mouse_exited() -> void:
	PowerupManager.hint.kill()
	if PowerupManager.selected_powerup: PowerupManager.create_powerup_hint(PowerupManager.selected_powerup, false)
