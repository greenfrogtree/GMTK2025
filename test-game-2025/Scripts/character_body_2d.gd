extends CharacterBody2D

var speed = 70 #dashing and powerups I guess?
var friction := 300 #the lower the number the more the ground feels like ice
var accel = 600
var input_dir := Vector2.ZERO

@export var enemy_followw:= true
@export var seated_particles : PackedScene
@export var hit_box: CollisionShape2D
@export var dash_effect:= 2.0
@export var dash_length := 0.1
enum State{CIRCLE, SEATED}
@export var squash_frequency:= 0.2
@export var pixel_perfect_viewport_center: Node2D
@export var soundfx: Array[AudioStream] #Sound effects go here
@export var walking_noise: AudioStream
@export var powerup_sound: AudioStream
#region NOTE FOR SOUNDS


#I could've used a dictionary for this but my ass is lazy!!!
#simply call the index by doing Audio
#AudioHandler.play_sfx(soundfx[index], pitch (or u can have no pitch at all and leave it blank)


#endregion

var cur_state: State
var dash_timer
var dashing := false
var dash_direction: Vector2
var squashing = false
var punchTween: Tween
var moveTween: Tween
var punch_queued = false
var walking = false
@onready var hitbox: CollisionShape2D = $hitbox_area/hitbox
@onready var sprite:= $Sprite2D
func _ready()->void:
	set_collision_layer_value(1, true)
	SignalBus.all_chairs_taken.connect(am_i_going_to_die)
	speed *= Global.passive_mults["player_speed"]

	hit_box.shape.radius *= (Global.passive_mults["chair_sit_range"] - 1) / 5 + 1

	stretch_and_squash()

func _process(delta)-> void:
	input_dir = get_movement_input()
	if input_dir == Vector2.ZERO:
		$AudioStreamPlayer2D.stop()
		walking = false
	else: 
		if !walking and cur_state == State.CIRCLE:
			walking = true
			$AudioStreamPlayer2D.play()
	match cur_state:
		State.CIRCLE:
			hit_box.disabled = false
			
			if dashing:
				velocity = dash_direction * speed * dash_effect
				print("velocity dash", dash_direction, speed, dash_effect)
				dash_timer -= delta
				if dash_timer <= 0:
					dashing = false
			
			#Player movement
			input_dir = get_movement_input()
			
			#flipping the picture depending on the direction
			if input_dir.x > 0:
				$Sprite2D.flip_h = true
			elif input_dir.x < 0:
				$Sprite2D.flip_h = false
			#if the player stopped pressing a key, add friction to the velocity
			if input_dir == Vector2.ZERO:
				if velocity.length() > (friction * delta):
					velocity -= velocity.normalized() * (delta * friction)
				else:
					velocity = Vector2.ZERO
			
			#if they are pressing a accelerate with a max velocity
			#except when dashing, so we don't limit speed
			elif !dashing:
				velocity += (input_dir*accel*delta)
				velocity = velocity.limit_length(speed*Global.passive_mults["player_speed"])
			
			if Input.is_action_just_pressed("dash") and !dashing:
				AudioHandler.play_sfx(powerup_sound)
				print("action pressed dash")
				var powerup_ref
				for powerup in Global.player_powerups:
					print("POWEREUP ",powerup.powerup_name )
					if powerup.powerup_name == "Dash":
						powerup_ref = powerup
				if powerup_ref and powerup_ref.uses_left > 0:
					SignalBus.player_dash.emit()
					dashing= true
					dash_timer = dash_length
					dash_direction = velocity.normalized()
					powerup_ref.uses_left -= 1
					SignalBus.bar_powerup_added.emit()
			
			if Input.is_action_just_pressed("teleport"):
				var powerup_ref
				for powerup in Global.player_powerups:
					if powerup.powerup_name == "Pick-up":
						powerup_ref = powerup
				if powerup_ref and powerup_ref.uses_left > 0:
					powerup_ref.uses_left -= 1
					SignalBus.bar_powerup_added.emit()
					if moveTween and moveTween.is_valid():
						moveTween.kill()
					moveTween = create_tween()
					set_collision_layer_value(1, false)
					moveTween.tween_property(self, "global_position", Global.cur_level_reference.get_global_mouse_position(), 2)
					await moveTween.finished
					set_collision_layer_value(1, true)
			
			if Input.is_action_just_pressed("punch") and not punch_queued:
				var powerup_ref
				for powerup in Global.player_powerups:
					if powerup.powerup_name == "Ginger":
						powerup_ref = powerup
				if powerup_ref and powerup_ref.uses_left > 0:
					powerup_ref.uses_left -= 1
					punch_queued = true
					punchTween = create_tween()
					moveTween = create_tween()
					var last_saved_pos = self.position
					moveTween.parallel().tween_property(self, "position.x", position.x + 600, 0.25)
					punchTween.parallel().tween_property(hitbox, "disabled", false, 0.55)
					moveTween.tween_property(self, "position", last_saved_pos, 0.25)
					SignalBus.bar_powerup_added.emit()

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

func get_movement_input():
	input_dir.x = int(Input.is_action_pressed("right")) - int(Input.is_action_pressed("left"))
	input_dir.y = int(Input.is_action_pressed("down")) - int(Input.is_action_pressed("up"))
	return input_dir.normalized()

func am_i_going_to_die():
	print("ami I going to die")
	if cur_state == State.CIRCLE:
		SignalBus.get_eaten.emit(self)
		hit_box.disabled = true
		await get_tree().create_timer(1.5).timeout
		SignalBus.player_lost.emit()
		print("fail emitted")
		hit_box.disabled = false
		for powerup in Global.player_powerups:
			powerup.uses_left = powerup.uses_from_round
		Global.round_powerups_active = {}
		for chairs in Global.chairs:
			chairs.queue_free()
		Global.chairs=[]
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

func _on_hitbox_area_body_entered(body: Node2D) -> void:
	if body.get_parent() is PathFollow2D and punch_queued:
		AudioHandler.play_sfx(powerup_sound)
		punch_queued = false
		body.get_parent().enemy_knockback((body.global_position - global_position)* 30)

func _on_hitbox_area_body_exited(body: Node2D) -> void:
	_on_hitbox_area_body_entered(body)
