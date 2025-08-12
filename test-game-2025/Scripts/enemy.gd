# enemy.gd
extends PathFollow2D # IMPORTANT: Change base class to PathFollow2D

@export var speed: float = 100.0 # Speed when following the path
@export var chair_rush_speed: float = 150.0 # Speed when rushing for a chair
@export var max_reaction_speed: float = 0.1
@export var chair_arrival_threshold: float = 5.0 # How close to chair to be considered "arrived"

@onready var enemy_character_body: CharacterBody2D = $CharacterBody2D # Reference to the actual CharacterBody2D child
@onready var hit_box: CollisionShape2D = $CharacterBody2D/CollisionShape2D # Reference to its collision shape
@onready var arrow_scene = preload("res://Scenes/enemy_arrow.tscn")

enum State {CIRCLE, CHAIR, SEATED} # Keep original states
var cur_state: State = State.CIRCLE # Initial state

#region SFX
@export var sound_list: Array[AudioStream]


#O 
#1
#2
#3
#4
#5

#LIST ALL SFX HERE. LEAVE 0 ENMPTY
#endregion

#region Variables for chair seeking
@export var navigation_agent_2d: NavigationAgent2D
var nearest_chair_target: Chair = null # The actual Chair node instance
var is_targeting_chair: bool = false # Flag to prevent multiple enemies from targeting the same chair
var moveTween: Tween
#endregion

var is_dead := false #the space to emit the animation's signal is repeating every frame ToT

var knockback: Vector2 #for knockback

#variables for animation/sprite
var squashing:= false
@export var sprite: Sprite2D
@export var squash_frequency: float
@export var possible_sprites: Array[Texture2D]

var nav_check:= 0.0
@export var debug := false
var direction_to_chair= Vector2(0,0)
var even:= false
var arrow = null

func _ready() -> void:
	
	speed *= Global.passive_mults["enemy_speed"]
	chair_rush_speed *= Global.passive_mults["enemy_speed"]
	var rng = RandomNumberGenerator.new()
	sprite.texture = possible_sprites[rng.randi_range(0,possible_sprites.size()-1)]
	#enemy_character_body.scale *= Global.passive_mults["enemy_size"]
	SignalBus.music_stopped.connect(music_stopped)
	SignalBus.music_started.connect(music_started)
	SignalBus.get_eaten.connect(freeze)
	squashing = true
	await get_tree().create_timer(rng.randf_range(0.0,0.2)).timeout
	squashing = false

func _process(_delta:float) -> void:
	pass
func _physics_process(delta: float) -> void:
	handle_arrow()
	match cur_state:
		State.CIRCLE:
			_handle_circling(delta)
			if !squashing:
				stretch_and_squash()
			
		State.CHAIR:
			#navigation_agent_2d.global_position = enemy_character_body.global_position
			hit_box.disabled = false
			if nearest_chair_target == null or nearest_chair_target.taken:
				_find_nearest_available_chair()
			if nearest_chair_target != null:
				
				direction_to_chair = (navigation_agent_2d.get_next_path_position() - enemy_character_body.global_position).normalized()
			#	var direction_to_chair = (nearest_chair_target.global_position - enemy_character_body.global_position).normalized()
				
				if debug:
					pass
				#	print("Position:", enemy_character_body.global_position)
				#	print("Target:", navigation_agent_2d.target_position)
				#	print("Next Path Pos:", navigation_agent_2d.get_next_path_position())
				#	print("Next Point", navigation_agent_2d.get_current_navigation_path_index())
				#	print("Direction:",(navigation_agent_2d.get_next_path_position() - enemy_character_body.global_position).normalized())
					
				#	print("Is finished:", navigation_agent_2d.is_navigation_finished())
				#	print(enemy_character_body.velocity, nearest_chair_target.global_position, navigation_agent_2d.get_next_path_position())
				enemy_character_body.velocity = direction_to_chair * chair_rush_speed + knockback
				
				enemy_character_body.move_and_slide()
				
				if enemy_character_body.velocity.length_squared() > 0:
					enemy_character_body.rotation = enemy_character_body.velocity.angle()
			else:
				#start death animation
				if is_dead == false:
					is_dead = true
					hit_box.disabled = true
					SignalBus.get_eaten.emit(self)
			#_handle_chair_seeking(delta)
			if !squashing:
				stretch_and_squash()
			
		State.SEATED:
			enemy_character_body.velocity = Vector2.ZERO
			enemy_character_body.move_and_slide() 
			hit_box.disabled = true
			
			#region animation
			var squash_tween= create_tween()
			squash_tween.tween_property(sprite,"scale", Vector2(1.0,1.0), squash_frequency/4)
			await get_tree().create_timer(squash_frequency/4).timeout
			squash_tween.kill()
			#endregion
			
	enemy_character_body.rotation = 0
	sprite.global_rotation = 0
		
func freeze(body):
	if body != self:
		cur_state = State.SEATED

# --- State Handlers ---

func _handle_circling(delta: float):
	hit_box.disabled = false 
	is_targeting_chair = false
	nearest_chair_target = null

	if not (moveTween and moveTween.is_running()):
		progress += speed * delta
		progress = fmod(progress, get_parent().curve.get_baked_length())

	enemy_character_body.global_position = global_position
	sprite.global_rotation = 0
	
	sprite.flip_h = !(progress > get_parent().curve.get_baked_length() * 0.25 && progress < get_parent().curve.get_baked_length() * 0.75)

func _handle_chair_seeking(_delta: float):
	pass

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
		#navigation_agent_2d.target_position = nearest_chair_target.global_position
		
		make_path_to_chair()

		is_targeting_chair = true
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
	await get_tree().create_timer(randf_range(max_reaction_speed / 3.0, max_reaction_speed)).timeout
	cur_state = State.CHAIR
	is_targeting_chair = false
	nearest_chair_target = null
	enemy_character_body.velocity = Vector2.ZERO
	#print("Music stopped, Enemy %s switching to CHAIR state." % name)

func music_started():
	speed *= 1.04
	chair_rush_speed *= 1.04
	progress = get_parent().curve.get_closest_offset(get_parent().to_local(enemy_character_body.global_position))
	enemy_character_body.velocity = Vector2.ZERO
	#cur_state = State.CIRCLE
	is_targeting_chair = false
	nearest_chair_target = null
	#print("Music started, Enemy %s switching to CIRCLE state." % name)

##---Animations
func stretch_and_squash():
	
	squashing = true
	var squash_tween = create_tween()
	var jump_tween= create_tween()
	jump_tween.tween_property(sprite, "position", Vector2(0,0),squash_frequency)
	squash_tween.tween_property(sprite,"scale", Vector2(0.9,1.15), squash_frequency)
	await get_tree().create_timer(squash_frequency).timeout
	squash_tween = create_tween()
	jump_tween= create_tween()
	jump_tween.tween_property(sprite, "position", Vector2(0,0),squash_frequency)
	squash_tween.tween_property(sprite,"scale", Vector2(1.2,0.9), squash_frequency)
	await get_tree().create_timer(squash_frequency).timeout
	squash_tween.kill()
	squashing = false
	
#region Knockback
##--Knockback
func enemy_knockback(knockback_strength: Vector2, duration: float = 0.25):
#	if moveTween.is_running() and moveTween.is_valid(): moveTween.kill()
	moveTween = create_tween()
	if cur_state == State.CHAIR:
		knockback = knockback_strength
		moveTween.tween_property(self, "knockback", Vector2.ZERO, duration)
	elif cur_state == State.CIRCLE:
		var dist = get_parent().curve.get_closest_offset(get_parent().to_local(Global.cur_level_reference.player.position)) - progress
		if abs(dist) > 300: dist = -dist
		print(dist)
		var push = sign(dist) * 200
		moveTween.tween_property(self, "progress", progress - push, duration * 1.5)
	await moveTween.finished
	moveTween.kill()

#region navagent things
func _on_timer_timeout() -> void:
	make_path_to_chair()

func make_path_to_chair():
	if nearest_chair_target:
		navigation_agent_2d.target_position = nearest_chair_target.global_position
	if not cur_state == State.SEATED: sprite.flip_h = nearest_chair_target.global_position.x - sprite.global_position.x > 0
#endregion

func handle_arrow():
	
	if not visible_by_player() and arrow:
		update_arrow()
	elif not visible_by_player() and not arrow:
		arrow = arrow_scene.instantiate()
		arrow.scale = Vector2(1.2, 1.2)
		arrow.get_node("Sprite2D").texture = sprite.texture
		Global.cur_level_reference.get_node("UILayer/EnemyArrowPath").add_child(arrow)
		update_arrow()
		print("enemy just not visible")
	elif visible_by_player() and arrow:
		print("enemy just visible")
		arrow.queue_free()
		arrow = null

func visible_by_player():
	var distance = distance_from_player()
	if distance: return abs(distance.x) < 255 and abs(distance.y) < 150
	
func distance_from_player():
	var player = Global.cur_level_reference.player
	if sprite and player: return Vector2(sprite.global_position.x - player.position.x, sprite.global_position.y - clamp(player.position.y, -105, 105))
	
func update_arrow():
	if distance_from_player(): 
		arrow.get_node("Sprite2D").global_rotation = 0
		arrow.get_node("Sprite2D").flip_h = sprite.flip_h 
		var angle = atan2(arrow.position.y - 135, arrow.position.x - 240)
		arrow.progress = arrow.get_parent().curve.get_closest_offset(distance_from_player() + Vector2(240, 135) - 16 * Vector2(1.5 * cos(angle), sin(angle)))
		arrow.get_node("TextureRect").rotation = angle - arrow.rotation - PI / 2
