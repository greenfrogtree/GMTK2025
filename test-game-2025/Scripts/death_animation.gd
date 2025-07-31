extends Node2D

var camera : Camera2D
var target : Node2D
var holding := false

#gets the basic parameters needed for the animation
func death_animation_1(target_anim : Node2D):
	var target_pos = target_anim.global_position
	#why is the enemy's tree so weird ToTTT
	if "enemy_character_body" in target_anim:
		target_pos = target_anim.enemy_character_body.global_position
	target = target_anim
	
	#gets a random position on the sides of the camera
	var pathFollow : PathFollow2D
	if target_pos > camera.get_target_position():
		pathFollow = camera.get_node("Left/PathFollow2D")
		flip_hand(true)
	else :
		pathFollow = camera.get_node("Right/PathFollow2D")
		flip_hand(false)
	
	pathFollow.progress_ratio = randf_range(0,1)
	var start_position = pathFollow.get_node("Marker2D").global_position
	
	global_position = start_position

	#tweens to the target pos then grabs the enemy
	var tween = create_tween()
	tween.tween_property(self,"position",target_pos,1.5)
	await tween.step_finished
	holding = true
	tween.kill()
	
	#tweens back to the void
	tween = create_tween()
	tween.tween_property(self,"position",start_position,1.5)
	await tween.step_finished
	target.queue_free()
	self.queue_free()

func _ready():
	death_animation_1(target)

#enemy sticks to the Marker2D's position
func _process(_delta: float) -> void:
	if holding:
		if "enemy_character_body" in target:
			target.enemy_character_body.global_position = %Marker2D.global_position
		else:
			target.global_position = %Marker2D.global_position
#flips the Sprite2D, but also the position of the marker that indicates where the enemy will be taken away
func flip_hand(value : bool):
	if value == true:
		$Sprite2D.flip_h = true
		$Sprite2D.position.x = -abs($Sprite2D.position.x)
	else:
		$Sprite2D.flip_h = false
		$Sprite2D.position.x = abs($Sprite2D.position.x)
