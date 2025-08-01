extends CharacterBody2D
@export var speed = 50
@export var hit_box: CollisionShape2D
@export var dash_effect:= 2.0
@export var dash_length := 1.0
enum State{CIRCLE, SEATED}
@export var squash_frequency:= 0.2
var cur_state: State
var dash_timer
var dashing := false
var dash_direction: Vector2
var dash_charges = 0
var squashing = false
@onready var sprite:= $Sprite2D
func _ready()->void:
	speed *= Global.passive_mults["player_speed"]
	SignalBus.all_chairs_taken.connect(am_i_going_to_die)
	for upgrade in Global.player_powerups:
		if upgrade.powerup_name == "Dash":
			dash_charges += upgrade.uses_left
	stretch_and_squash()
func _process(_delta)-> void:
	match cur_state:
		State.CIRCLE:
			hit_box.disabled = false
			velocity = Vector2.ZERO
			if dashing:
				velocity = dash_direction *speed*dash_effect
				dash_timer-=_delta
				if dash_timer <= 0:
					dashing = false
			if Input.is_action_pressed("right"):
				velocity += Vector2.RIGHT * speed
			if Input.is_action_pressed("left"):
				velocity += Vector2.LEFT * speed
			if Input.is_action_pressed("up"):
				velocity += Vector2.UP * speed
			if Input.is_action_pressed("down"):
				velocity += Vector2.DOWN * speed
			if Input.is_action_pressed("dash") and !dashing and dash_charges > 0:
				dashing= true
				dash_timer = dash_length
				dash_direction = velocity.normalized()
				dash_charges-=1

			hit_box.disabled = false
		State.SEATED:
			hit_box.disabled = true
			velocity = Vector2.ZERO
	if velocity.length() >0 and !squashing:
		stretch_and_squash()
	elif velocity.length()<=0:
		var squash_tween= create_tween()
		squash_tween.tween_property(sprite,"scale", Vector2(1.0,1.0), squash_frequency/4)
		await get_tree().create_timer(squash_frequency/4).timeout
		squash_tween.kill()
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
func stretch_and_squash():
	squashing = true
	var squash_tween = create_tween()
	var jump_tween= create_tween()
	jump_tween.tween_property(sprite, "position", Vector2(0,0),squash_frequency)
	squash_tween.tween_property(sprite,"scale", Vector2(0.9,1.2), squash_frequency)
	await get_tree().create_timer(squash_frequency).timeout
	squash_tween = create_tween()
	jump_tween= create_tween()
	jump_tween.tween_property(sprite, "position", Vector2(0,0),squash_frequency)
	squash_tween.tween_property(sprite,"scale", Vector2(1.2,0.9), squash_frequency)
	await get_tree().create_timer(squash_frequency).timeout
	squash_tween.kill()
	squashing = false
		
	
