extends CharacterBody2D
@export var speed = 10
func _ready()->void:
	pass
	
func _process(delta)-> void:
	pass
	velocity = Vector2.ZERO
	if Input.is_key_pressed(KEY_D):
		velocity += Vector2.RIGHT * speed
	if Input.is_key_pressed(KEY_A):
		velocity += Vector2.LEFT * speed
	if Input.is_key_pressed(KEY_W):
		velocity += Vector2.UP * speed
	if Input.is_key_pressed(KEY_S):
		velocity += Vector2.DOWN * speed
	move_and_slide()
