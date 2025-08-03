extends Control

@export var powerup : powerupres

func _ready() -> void:
	if powerup:
		print(get_parent().name)
		$TextureRect.texture = powerup.card_preview
		$Label.text = str(powerup.uses_left)
	else:
		print("didn't get powerup")
