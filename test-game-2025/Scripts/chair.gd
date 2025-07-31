class_name Chair extends Node2D
@export var sit_detector:Area2D
@export var hit_box: CollisionShape2D
@export var ejection_point:Node2D
@export var sitting_point: Node2D
@export var tween_duration: float
var taken = false
var occupant
var old_occupant
var stored_body
var moveTween: Tween
func _ready()->void:
	Global.chairs.append(self)

func _on_sit_range_body_entered(body: Node2D) -> void:
	old_occupant = occupant
	if body.is_in_group("sitter"):	
		if body.is_in_group("player"):
			occupant = body
		else:
			occupant = body.get_parent()
		stored_body = body	
		if occupant.cur_state == occupant.State.SEATED:
			occupant = old_occupant
			return
		if taken == true:
			occupant = old_occupant
			return
		if !moveTween:
			moveTween = create_tween()
		moveTween = create_tween()
		#for smooth movement
		hit_box.disabled = true
		#occupant.hit_box.disabled = true
		occupant.cur_state = occupant.State.SEATED
		taken = true
		moveTween.tween_property(body, "global_position", sitting_point.global_position,tween_duration)
		moveTween.play()
		#body.global_position = sitting_point.global_position



func eject()->void:
	sit_detector.get_child(0).disabled = true
	hit_box.disabled = false
	if occupant == null:
		return
	moveTween = create_tween()
	moveTween.tween_property(stored_body, "global_position", occupant.global_position,tween_duration)
	moveTween.play()
	await get_tree().create_timer(tween_duration).timeout
	occupant.cur_state = occupant.State.CIRCLE
	occupant.global_position = ejection_point.global_position
	
	
	
	taken = false
	occupant = null
	hit_box.disabled = false
