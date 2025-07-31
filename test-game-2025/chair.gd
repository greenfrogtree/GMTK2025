#chair.gd
extends Node2D
@export var sit_detector:Area2D
@export var ejection_point:Node2D
var taken = false
var occupant
func _ready()->void:
	Global.chairs.append(self)
	
func _on_sit_range_body_entered(body: Node2D) -> void:
	if body.is_in_group("sitter"):
		body.sit(self)
	pass # Replace with function body.
func eject()->void:
	sit_detector.get_child(0).disabled = true
	if occupant == null:
		return
	occupant.global_position = ejection_point.global_position
	occupant.unsit()
	taken = false
	occupant = null
	
