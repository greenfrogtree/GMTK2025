class_name Chair extends Node2D
@export var sit_detector:Area2D
@export var hit_box: CollisionShape2D
@export var ejection_point:Node2D
@export var sitting_point: Node2D
@export var tween_duration: float
@export var sprite: Sprite2D
var taken = false
var occupant
var old_occupant
enum OccupantType {ENEMY, PLAYER}
var occupant_type

var moveTween: Tween

func _ready()->void:
	sit_detector.get_child(0).shape.radius = 25.0 * Global.passive_mults["chair_sit_range"]
	print(sit_detector.get_child(0).shape.radius, "wonaa")
	SignalBus.music_stopped.connect(_on_music_stopped)
	SignalBus.music_started.connect(_on_music_start)
	SignalBus.chairs_swapped.connect(_on_chairs_swapped)
	Global.chairs.append(self)
	ejection_point.position.y = -Global.cur_level_reference.chairs_to_wall
	
func eject()->void:
	sit_detector.get_child(0).disabled = true
	#hit_box.disabled = false
	if occupant == null:
		return
	var _body = occupant
	if occupant.get_parent() != get_parent():
		_body = occupant.get_child(1)
	if moveTween and moveTween.is_valid():
		moveTween.kill()
	occupant.hit_box.disabled = false
	
	moveTween = create_tween()
	#moveTween.tween_property(body, "global_position", ejection_point.global_position,tween_duration)
	#await get_tree().create_timer(tween_duration).timeout
	occupant.cur_state = occupant.State.CIRCLE
	set_taken(false)
	occupant = null
	#hit_box.disabled = false
func set_taken(value : bool):
	taken = value
	SignalBus.chair_count_changed.emit(self)

func _on_music_start():
	eject()
func _on_music_stopped():
	set_taken(false)
	sit_detector.get_child(0).disabled = false

func _on_chairs_swapped():
	if occupant == null:
		return
	var body = occupant
	if occupant.get_parent() != get_parent():
		body = occupant.get_child(1)
		occupant_type = OccupantType.ENEMY
	else:
		occupant_type = OccupantType.PLAYER
	
	occupant.hit_box.disabled = false
	
	if moveTween and moveTween.is_valid():
		moveTween.kill()
	moveTween = create_tween()
	if occupant_type == OccupantType.PLAYER:
		moveTween = create_tween()
		print("tween the player")
		print(body)
		print(body.global_position)
		print(ejection_point.global_position)
		moveTween.tween_property(body, "global_position", ejection_point.global_position,tween_duration)
	else:
		moveTween = create_tween()
		occupant.progress = occupant.get_parent().curve.get_closest_offset(get_parent().to_local(occupant.enemy_character_body.global_position))
		occupant.progress_ratio = (rotation+PI/2)/TAU
		moveTween.tween_property(body, "global_position", occupant.global_position,tween_duration)
	await get_tree().create_timer(tween_duration).timeout

func _on_sit_range_body_entered(body: Node2D) -> void:
	sit_detector.get_child(0).disabled = true
	if body.is_in_group("sitter"):
		old_occupant = occupant
		if body.get_parent() == get_parent():
			occupant = body
			if Global.chairs.size()<=1:
				print("Won won")
				SignalBus.player_won.emit()
			else:
				print(Global.chairs.size(), " wonooo")

		else:
			occupant = body.get_parent()
		hit_box.disabled = true	
		print(hit_box.disabled)
		if occupant.cur_state == occupant.State.SEATED:
			occupant = old_occupant
			return
		if taken == true:
			occupant = old_occupant
			return

		if moveTween and moveTween.is_valid():
			moveTween.kill()
		moveTween = create_tween()
		moveTween.tween_property(body, "global_position", sitting_point.global_position,tween_duration)
		#for smooth movement
		occupant.hit_box.set_deferred("disabled",true)
		occupant.cur_state = occupant.State.SEATED
		set_taken(true)
		if occupant and occupant.is_in_group("player"):
			var stars_particle = occupant.seated_particles.instantiate()
			await get_tree().create_timer(0.1).timeout
			stars_particle.one_shot = true
			occupant.pixel_perfect_viewport_center.add_child(stars_particle)
			stars_particle.finished.connect(func star_particles(): stars_particle.queue_free())
		print(taken, occupant)
func remove():
	visible = false
	hit_box.disabled = true
	await SignalBus.music_started
	eject()
	SignalBus.emit_signal("chair_destroyed", self)
	queue_free()
