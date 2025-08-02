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


func _on_texture_button_mouse_entered() -> void:
	powerup_button.set_instance_shader_parameter("shader_parameter/width", float(1.0))


func _on_texture_button_mouse_exited() -> void:
	powerup_button.set_instance_shader_parameter("shader_parameter/width", float(0.0))
