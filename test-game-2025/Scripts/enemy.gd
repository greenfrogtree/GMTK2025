# enemy.gd
extends PathFollow2D # IMPORTANT: Change base class to PathFollow2D

@export var speed: float = 100.0 # Speed when following the path
@export var chair_rush_speed: float = 150.0 # Speed when rushing for a chair
@export var chair_arrival_threshold: float = 5.0 # How close to chair to be considered "arrived"

@onready var enemy_character_body: CharacterBody2D = $CharacterBody2D # Reference to the actual CharacterBody2D child
@onready var collision_shape_2d: CollisionShape2D = $CharacterBody2D/CollisionShape2D # Reference to its collision shape

enum State {CIRCLE, CHAIR, SEATED} # Keep original states
var cur_state: State = State.CIRCLE # Initial state


# Variables fdor chair seeking/leaving
var nearest_chair_target: Chair = null # The actual Chair node instance
var is_targeting_chair: bool = false # Flag to prevent multiple enemies from targeting the same chair

# Remove old unused variables
# const CENTER = Vector2(0,0)
# var cur_point: Vector2
# var next_point: Vector2
# var relposition
# var tangent = Vector2(0,0)
# var perpendicular = Vector2(0,0)
# var radius: int
var moveTween: Tween


func _ready() -> void:
	SignalBus.music_stopped.connect(music_stopped)
	SignalBus.music_started.connect(music_started)
	print("Enemy ready with state: %s" % State.keys()[cur_state])

func _physics_process(delta: float) -> void:
	match cur_state:
		State.CIRCLE:
			_handle_circling(delta)
		State.CHAIR:
			_handle_chair_seeking(delta)
		State.SEATED:
			enemy_character_body.velocity = Vector2.ZERO
			enemy_character_body.move_and_slide() 
			collision_shape_2d.disabled = true

# --- State Handlers ---

func _handle_circling(delta: float):
	collision_shape_2d.disabled = false 
	is_targeting_chair = false
	nearest_chair_target = null

	progress += speed * delta
	progress = fmod(progress, get_parent().curve.get_baked_length())

	enemy_character_body.global_position = global_position

func _handle_chair_seeking(delta: float):
	collision_shape_2d.disabled = false

	if nearest_chair_target == null or nearest_chair_target.taken:
		_find_nearest_available_chair()

	if nearest_chair_target != null:
		var direction_to_chair = (nearest_chair_target.global_position - enemy_character_body.global_position).normalized()
		enemy_character_body.velocity = direction_to_chair * chair_rush_speed
		enemy_character_body.move_and_slide()

		if enemy_character_body.velocity.length_squared() > 0:
			enemy_character_body.rotation = enemy_character_body.velocity.angle()

	else:
		cur_state = State.CIRCLE
		is_targeting_chair = false
		print("Enemy: No chair found, reverting to circling.")

func _find_nearest_available_chair():
	var cur_nearest_chair: Chair = null
	var cur_nearest_length: float = INF

	for chair in Global.chairs:
		if is_instance_valid(chair) and not chair.taken and not _is_chair_being_targeted_by_another_enemy(chair):
			var dist = (chair.global_position - enemy_character_body.global_position).length()
			if dist < cur_nearest_length:
				cur_nearest_chair = chair
				cur_nearest_length = dist
	
	if cur_nearest_chair != null:
		nearest_chair_target = cur_nearest_chair
		is_targeting_chair = true
		print("Enemy targeting chair at %s" % nearest_chair_target.global_position)
	else:
		nearest_chair_target = null
		is_targeting_chair = false

func _is_chair_being_targeted_by_another_enemy(chair: Chair) -> bool:
	var enemies_in_scene = get_tree().get_nodes_in_group("sitter")
	for enemy_node in enemies_in_scene:
		if enemy_node != self and enemy_node.has_method("get_is_targeting_chair") and enemy_node.has_method("get_nearest_chair_target"):
			if enemy_node.get_is_targeting_chair() and enemy_node.get_nearest_chair_target() == chair:
				return true
	return false

func get_is_targeting_chair() -> bool:
	return is_targeting_chair

func get_nearest_chair_target() -> Chair:
	return nearest_chair_target

# --- Music functions ---
func music_stopped():
	cur_state = State.CHAIR
	is_targeting_chair = false
	nearest_chair_target = null
	enemy_character_body.velocity = Vector2.ZERO
	print("Music stopped, Enemy %s switching to CHAIR state." % name)

func music_started():
	#cur_state = State.CIRCLE
	is_targeting_chair = false
	nearest_chair_target = null
	enemy_character_body.velocity = Vector2.ZERO
	print("Music started, Enemy %s switching to CIRCLE state." % name)
