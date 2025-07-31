# enemy.gd
extends PathFollow2D # IMPORTANT: Change base class to PathFollow2D

@export var speed: float = 100.0 # Speed when following the path
@export var chair_rush_speed: float = 150.0 # Speed when rushing for a chair
@export var chair_arrival_threshold: float = 5.0 # How close to chair to be considered "arrived"

@onready var enemy_character_body: CharacterBody2D = $CharacterBody2D # Reference to the actual CharacterBody2D child
@onready var collision_shape_2d: CollisionShape2D = $CharacterBody2D/CollisionShape2D # Reference to its collision shape

enum State {CIRCLE, CHAIR, SEATED} # Keep original states
var cur_state: State = State.CIRCLE # Initial state

# Variables for chair seeking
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
			# Enemy is sitting, no movement
			enemy_character_body.velocity = Vector2.ZERO
			enemy_character_body.move_and_slide() # Still call for physics updates
			collision_shape_2d.disabled = true # Disable collision while seated

# --- State Handlers ---

func _handle_circling(delta: float):
	collision_shape_2d.disabled = false # Ensure collision is enabled
	is_targeting_chair = false # Ensure no chair is targeted in this state
	nearest_chair_target = null

	# Move along the Path2D
	progress += speed * delta
	# Ensure progress wraps around for continuous circling
	progress = fmod(progress, get_parent().curve.get_baked_length())

	# Update the actual CharacterBody2D's global position to match PathFollow2D's global position
	enemy_character_body.global_position = global_position

	# Optional: Make enemy sprite face direction of movement
	# This requires calculating the direction based on path progression
	# Get the point slightly ahead on the path
	#var future_progress = progress + 1.0 # Look 1 unit ahead on the path
	#var future_global_pos = get_parent()._get_point_at_progress(future_progress) # Custom helper needed for Path2D
	#var direction = (future_global_pos - global_position).normalized()
	#if direction.length_squared() > 0:
		#enemy_character_body.rotation = direction.angle()

func _handle_chair_seeking(delta: float):
	collision_shape_2d.disabled = false # Ensure collision is enabled

	# If no chair is currently targeted or the targeted chair is taken/invalid
	if nearest_chair_target == null or nearest_chair_target.taken:
		_find_nearest_available_chair() # Try to find a new chair

	if nearest_chair_target != null: # Have a target, move towards it
		var direction_to_chair = (nearest_chair_target.global_position - enemy_character_body.global_position).normalized()
		enemy_character_body.velocity = direction_to_chair * chair_rush_speed
		enemy_character_body.move_and_slide()

		# Optional: Make enemy sprite face direction of movement
		if enemy_character_body.velocity.length_squared() > 0:
			enemy_character_body.rotation = enemy_character_body.velocity.angle()

		# Check if arrived at chair (within threshold)
		if enemy_character_body.global_position.distance_to(nearest_chair_target.global_position) < chair_arrival_threshold:
			# Arrived! Call the sit method on the enemy_character_body
			# The chair's _on_sit_range_body_entered will then call this enemy's sit() method
			enemy_character_body.velocity = Vector2.ZERO # Stop movement immediately
			# The actual sitting state change will happen when chair.gd calls sit()
	else:
		# No available chair found, revert to circling
		cur_state = State.CIRCLE
		is_targeting_chair = false
		print("Enemy: No chair found, reverting to circling.")

# --- Chair Finding Logic (Adapting from old 'chair' func) ---
func _find_nearest_available_chair():
	var cur_nearest_chair: Chair = null
	var cur_nearest_length: float = INF # Use float for distance

	for chair in Global.chairs:
		# Check if chair is valid, not taken, and not already targeted by another enemy
		if is_instance_valid(chair) and not chair.taken and not _is_chair_being_targeted_by_another_enemy(chair):
			var dist = (chair.global_position - enemy_character_body.global_position).length()
			if dist < cur_nearest_length:
				cur_nearest_chair = chair
				cur_nearest_length = dist
	
	if cur_nearest_chair != null:
		nearest_chair_target = cur_nearest_chair
		is_targeting_chair = true # Mark that this enemy is now targeting this chair
		print("Enemy targeting chair at %s" % nearest_chair_target.global_position)
	else:
		nearest_chair_target = null
		is_targeting_chair = false

# Helper to check if a chair is being targeted by another enemy
# This is a simple workaround without a central manager.
# It assumes other enemies also set their 'is_targeting_chair' and 'nearest_chair_target' flags.
func _is_chair_being_targeted_by_another_enemy(chair: Chair) -> bool:
	var enemies_in_scene = get_tree().get_nodes_in_group("sitter") # Assuming enemies are in "sitter" group
	for enemy_node in enemies_in_scene:
		if enemy_node != self and enemy_node.has_method("get_is_targeting_chair") and enemy_node.has_method("get_nearest_chair_target"):
			if enemy_node.get_is_targeting_chair() and enemy_node.get_nearest_chair_target() == chair:
				return true
	return false

# --- Public methods for other scripts to query this enemy's state ---
func get_is_targeting_chair() -> bool:
	return is_targeting_chair

func get_nearest_chair_target() -> Chair:
	return nearest_chair_target

# --- sit/unsit methods ---
#func sit(chair: Chair):
	#print("called")
	# The CharacterBody2D child needs to be positioned
	#enemy_character_body.global_position = chair.global_position
	#enemy_character_body.cur_state = State.SEATED
	#cur_state = State.SEATED # Set state on this PathFollow2D parent
	#chair.taken = true
	#chair.occupant = self
	#nearest_chair_target = null # Clear target
	#is_targeting_chair = false # Clear targeting flag
	#print("Enemy sat on chair at %s" % chair.global_position)

#func unsit():
	#enemy_character_body.cur_state = State.CIRCLE # Set state on the child
	#cur_state = State.CIRCLE # Set state on this PathFollow2D parent
	#collision_shape_2d.disabled = false # Re-enable collision
	#print("Enemy unsat, returning to circling.")

# --- Music functions ---
func music_stopped():
	cur_state = State.CHAIR
	is_targeting_chair = false
	nearest_chair_target = null
	enemy_character_body.velocity = Vector2.ZERO
	print("Music stopped, Enemy %s switching to CHAIR state." % name)

func music_started():
	cur_state = State.CIRCLE
	is_targeting_chair = false
	nearest_chair_target = null
	enemy_character_body.velocity = Vector2.ZERO # Reset velocity for circling
	print("Music started, Enemy %s switching to CIRCLE state." % name)

# Helper function to get point on Path2D (Path2D.get_point_position uses index, not progress)
# This is a simple way to get a point slightly ahead for direction calculation
# For more accurate look_at, you might use Path2D.get_baked_points()
func _get_point_at_progress(p_progress: float) -> Vector2:
	var path_curve = get_parent().curve
	var baked_length = path_curve.get_baked_length()
	var clamped_progress = fmod(p_progress, baked_length)
	return path_curve.interpolate_baked(clamped_progress)
