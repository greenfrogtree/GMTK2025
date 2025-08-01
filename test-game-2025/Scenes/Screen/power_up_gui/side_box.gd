extends Control

@export var powerup : powerupres

@export var powerup_button : TextureButton
@export var uses_label : Label


func _ready() -> void:
	if powerup:
		powerup_button.texture_normal = powerup.card_preview
		uses_label.text = str(powerup.uses_left)
		uses_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		print("didn't get any powerup")
