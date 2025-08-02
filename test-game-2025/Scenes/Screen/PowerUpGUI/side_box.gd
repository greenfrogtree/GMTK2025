extends Control

@export var powerup : powerupres

@export var powerup_button : TextureButton
@export var uses_label : Label

var mouse_position : Vector2

func _ready() -> void:
	if powerup:
		powerup_button.pressed.connect(update_uses)
		powerup_button.texture_normal = powerup.card_preview
		uses_label.text = str(powerup.uses_left)
		$AnimationPlayer.play("appear_right")
	else:
		print("didn't get any powerup")

func update_uses():
	powerup.uses_left -= 1
	uses_label.text = str(powerup.uses_left)
	if powerup.uses_left <= 0:
		Global.player_powerups.erase(powerup)
		self.queue_free()

func _on_texture_button_mouse_entered() -> void:
	powerup_button.set_instance_shader_parameter("shader_parameter/width", float(1.0))

func _on_texture_button_mouse_exited() -> void:
	powerup_button.set_instance_shader_parameter("shader_parameter/width", float(0.0))
