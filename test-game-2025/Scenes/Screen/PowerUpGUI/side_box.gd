extends Control

@export var powerup : powerupres

@export var powerup_button : TextureButton
@export var uses_label : Label

@export var outline_shader : Material
var mouse_position : Vector2
var selected = false

func _ready() -> void:
	$FreeMovementTextureButton/CenterTexture.position = Vector2(20, 20)
	if powerup:
		powerup_button.pressed.connect(update_uses)
		powerup_button.texture_normal = powerup.card_preview
		uses_label.text = str(powerup.uses_left)
		$AnimationPlayer.play("appear_right")
		selected = powerup == PowerupManager.selected_powerup
		if selected:
			await $AnimationPlayer.animation_finished
			_on_texture_button_mouse_entered()
	else:
		print("didn't get any powerup")

func update_uses():
	powerup.uses_left -= 1
	uses_label.text = str(powerup.uses_left)
	selected = true
	PowerupManager.selected_powerup = powerup
	if powerup.uses_left <= 0:
		self.queue_free()

func _on_texture_button_mouse_entered() -> void:
	powerup_button.material = outline_shader
	powerup_button.material.set_shader_parameter("shader_parameter/width", float(1.0))
	var tween = create_tween()
	tween.tween_property(powerup_button.get_parent(),"scale",Vector2(1.2,1.2),0.1)
	PowerupManager.create_powerup_hint(powerup, false)

func _on_texture_button_mouse_exited() -> void:
	if not selected:
		powerup_button.material = null
		var tween = create_tween()
		tween.tween_property(powerup_button.get_parent(),"scale",Vector2(1.0,1.0),0.1)
		PowerupManager.hint.kill()
		if PowerupManager.selected_powerup: PowerupManager.create_powerup_hint(PowerupManager.selected_powerup, false)
