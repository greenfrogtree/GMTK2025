class_name Chair extends Node2D
@export var sit_detector:Area2D
@export var hit_box: CollisionShape2D
@export var ejection_point:Node2D
@export var sitting_point: Node2D
@export var tween_duration: float
var taken = false
var occupant
var old_occupant

var moveTween: Tween

func _ready()->void:
	SignalBus.music_stopped.connect(_on_music_stopped)
	SignalBus.music_started.connect(_on_music_start)
	Global.chairs.append(self)


func eject()->void:
	print(occupant)
	sit_detector.get_child(0).disabled = true
	hit_box.disabled = false
	if occupant == null:
		return
	var body = occupant
	if occupant.get_parent() != get_parent():
		body = occupant.get_child(0)
	if moveTween and moveTween.is_valid():
		moveTween.kill()
	#moveTween = create_tween()
	occupant.hit_box.disabled = false
	
	moveTween = create_tween()
	moveTween.tween_property(body, "global_position", ejection_point.global_position,tween_duration)
	await get_tree().create_timer(tween_duration).timeout
	occupant.cur_state = occupant.State.CIRCLE
	set_taken(false)
	occupant = null
	hit_box.disabled = false
func set_taken(value : bool):
	taken = value
	SignalBus.chair_count_changed.emit(self)

func _on_music_start():
	eject()
func _on_music_stopped():
	set_taken(false)
	sit_detector.get_child(0).disabled = false

func _on_sit_range_body_entered(body: Node2D) -> void:
	if body.is_in_group("sitter"):
		old_occupant = occupant
		if body.get_parent() == get_parent():
			occupant = body
		else:
			occupant = body.get_parent()

		if occupant.cur_state == occupant.State.SEATED:
			occupant = old_occupant
			return
		if taken == true:
			occupant = old_occupant
			return

		if moveTween and moveTween.is_valid():
			moveTween.kill()
		moveTween = create_tween()
		#for smooth movement
		#hit_box.set_deferred("disabled",true)
		occupant.hit_box.set_deferred("disabled",true)
		occupant.cur_state = occupant.State.SEATED
		set_taken(true)
		moveTween.tween_property(body, "global_position", sitting_point.global_position,tween_duration)
