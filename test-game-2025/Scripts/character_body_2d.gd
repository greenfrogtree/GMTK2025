extends CharacterBody2D
@export var speed = 50
@export var hit_box: CollisionShape2D
enum State{CIRCLE, SEATED}
var cur_state: State
func _ready()->void:
	speed *= Global.passive_mults["player_speed"]
	SignalBus.all_chairs_taken.connect(am_i_going_to_die)
	
func _process(_delta)-> void:
	match cur_state:
		State.CIRCLE:
			hit_box.disabled = false
			velocity = Vector2.ZERO
			if Input.is_action_pressed("right"):
				velocity += Vector2.RIGHT * speed
			if Input.is_action_pressed("left"):
				velocity += Vector2.LEFT * speed
			if Input.is_action_pressed("up"):
				velocity += Vector2.UP * speed
			if Input.is_action_pressed("down"):
				velocity += Vector2.DOWN * speed
			hit_box.disabled = false
		State.SEATED:
			hit_box.disabled = true
			velocity = Vector2.ZERO
	move_and_slide()

func am_i_going_to_die():
	print("CUR STATE",cur_state)
	if cur_state == State.CIRCLE:
		print("am I going to die?")
		SignalBus.get_eaten.emit(self)
		await get_tree().create_timer(2).timeout
		SignalBus.fail.emit()
	#if the player is dying from going out of the Area,
	#the animation and fail.emit() is done by the Area
