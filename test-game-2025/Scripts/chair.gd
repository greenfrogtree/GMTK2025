class_name Chair extends Node2D
@export var sit_detector:Area2D
@export var hit_box: CollisionShape2D
@export var ejection_point:Node2D
@export var sitting_point: Node2D
@export var tween_duration: float
var taken = false
var occupant
var moveTween: Tween
func _ready()->void:
	Global.chairs.append(self)
	
func _on_sit_range_body_entered(body: Node2D) -> void:
	if body.is_in_group("sitter"):

		if body.get_parent() == get_parent():
			occupant = body
		else:
			occupant = body.get_parent()
		if !moveTween:
			moveTween = create_tween()
		moveTween = create_tween()
		
		
		if occupant.cur_state == occupant.State.SEATED:
			return

		if taken == true:
			return
		#for smooth movement
		hit_box.disabled = true
		body.hit_box.disabled = true
		body.cur_state = body.State.SEATED
		taken = true
		occupant = body
		moveTween.tween_property(body, "global_position", sitting_point.global_position,tween_duration)
		moveTween.play()
		#body.global_position = sitting_point.global_position



func eject()->void:
	sit_detector.get_child(0).disabled = true
	hit_box.disabled = false
	if occupant == null:
		return
	occupant.hit_box.disabled = false
	occupant.global_position = ejection_point.global_position
	occupant.cur_state = occupant.State.CIRCLE
	taken = false
	occupant = null
	hit_box.disabled = false
