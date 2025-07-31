extends CharacterBody2D
@export var speed = 10
@export var hit_box: CollisionShape2D
enum State{CIRCLE, SEATED}
var cur_state: State
func _ready()->void:
	pass
	
func _process(delta)-> void:
	pass
	print(global_position)
	match cur_state:
		State.CIRCLE:	
			velocity = Vector2.ZERO
			if Input.is_key_pressed(KEY_D):
				velocity += Vector2.RIGHT * speed
			if Input.is_key_pressed(KEY_A):
				velocity += Vector2.LEFT * speed
			if Input.is_key_pressed(KEY_W):
				velocity += Vector2.UP * speed
			if Input.is_key_pressed(KEY_S):
				velocity += Vector2.DOWN * speed
		State.SEATED:
			hit_box.disabled = true
			velocity = Vector2.ZERO
	move_and_slide()


#func sit(chair):
	#if chair.taken == true:
		#return
	#if cur_state == State.SEATED:
		#return
	#global_position = chair.global_position
	#cur_state = State.SEATED
	#chair.taken = true
	#chair.occupant = self
	#print('sat')
#func unsit():
	#cur_state = State.CIRCLE
