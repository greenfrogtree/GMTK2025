extends Node2D

var camera : Camera2D
var target : Node2D
var target_pos : Vector2
var start_position : Vector2
var holding := false
var played:= false
@onready var sprite_2d: Sprite2D = $Sprite2D
@export var textures: Array[Texture2D]
@export var screams: Array[AudioStream]
@export var chopstick: AudioStream
func _ready():
	#await get_tree().create_timer(0.01).timeout 
	
	death_animation_1(target)
	
	
##enemy sticks to the Marker2D's position
##search's for the current target's position even if it's moving
func _process(delta: float) -> void:
	if holding:
		if target:
			if "enemy_character_body" in target: #if character is an enemy
				sprite_2d.set_texture(textures[1])
				target.enemy_character_body.global_position = %Marker2D.global_position
				target.enemy_character_body.set_collision_layer_value(1, false)
			else: #if character is the player
				sprite_2d.set_texture(textures[1]) #open hand
				var tween = Tween.new()
				tween = create_tween()
				tween.tween_property(target, "global_position", lerp(target.global_position,%Marker2D.global_position,delta*10), 0.02)
				await tween.finished
				tween.kill()
		
			global_position = lerp(global_position, start_position, delta*2)
			await get_tree().create_timer(1).timeout
			
			if target and target.arrow: target.arrow.queue_free()
			if target: target.queue_free()
			self.queue_free()
	else:
		if target:
			target_pos = target.global_position
		
		if "enemy_character_body" in target:
			target_pos = target.enemy_character_body.global_position
		
		global_position = lerp(global_position, target_pos, delta*5)
		
		await get_tree().create_timer(1).timeout
		
		holding = true
		if !played:
			AudioHandler.play_sfx(chopstick,1.0,-5)
			played = true

##gets the basic parameters needed for the animation
func death_animation_1(target_anim : Node2D):
	target = target_anim
	target_pos = target.global_position
	#gets a random position on the sides of the camera
	var pathFollow : PathFollow2D
	if target_pos < camera.get_target_position():
		pathFollow = camera.get_node("Left/PathFollow2D")
		flip_hand(true)
	else :
		pathFollow = camera.get_node("Right/PathFollow2D")
		flip_hand(false)
	
	pathFollow.progress_ratio = randf_range(0,1)
	start_position = pathFollow.get_node("Marker2D").global_position
	
	global_position = start_position
	AudioHandler.play_sfx(screams[0],1.0,-20.0)

##flips the Sprite2D, but also the position of the marker that indicates where the enemy will be taken away
func flip_hand(value : bool):
	if value == true:
		$Sprite2D.flip_h = true
		$Sprite2D.position.x = -abs($Sprite2D.position.x)
		%Marker2D.position.x = -abs(%Marker2D.position.x)
	else:
		$Sprite2D.flip_h = false
		$Sprite2D.position.x = abs($Sprite2D.position.x)
		%Marker2D.position.x = abs(%Marker2D.position.x)
