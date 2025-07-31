class_name Chair extends Node2D
@export var sit_detector:Area2D
@export var hit_box: CollisionShape2D
@export var ejection_point:Node2D
@export var sitting_point: Node2D
var taken = false
var occupant
var moveTween: Tween
func _ready()->void:
	Global.chairs.append(self)
	
func _on_sit_range_body_entered(body: Node2D) -> void:
	if body.is_in_group("sitter"):
		if moveTween and moveTween.is_running():
			moveTween.kill()
		if !moveTween:
			moveTween = create_tween()
		moveTween = create_tween()
		
		
		
		if body.cur_state == body.State.SEATED:
			return
		if taken == true:
			return
		#for smooth movement
		hit_box.disabled = true
		taken = true
		occupant = body
		moveTween.tween_property(body, "global_position", sitting_point.global_position,10.0/body.speed)
		body.hit_box.disabled = true
		moveTween.play()
		
	#	global_position = chair.global_position
		
		body.cur_state = body.State.SEATED




func eject()->void:
	occupant.hit_box.disabled = false
	sit_detector.get_child(0).disabled = true
	hit_box.disabled = false
	if occupant == null:
		return
	occupant.global_position = ejection_point.global_position
	occupant.cur_state = occupant.State.CIRCLE
	taken = false
	occupant = null
	
