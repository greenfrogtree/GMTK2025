# node_2d.gd (Assuming this is your MainGame.gd or a GameController)
extends Node2D

@export var death_animation_packed : PackedScene
@export var fail_screen_packed : PackedScene
@export var chairs_radius: int
@export var chairs_num: int
@export var chairs_to_wall: int = 130
@export var chairs_center: Vector2
@export var player: CharacterBody2D
@export var starting_player_location: Vector2
@export var inner_wall: StaticBody2D
@export var timer: Timer
@export var music: AudioStream
@export var is_tutorial: bool = false

var music_on = true
var chair = preload("res://Scenes/Chair.tscn")
var theta = 0
var chair_tween: Tween
@onready var ui_layer= $UILayer
func _ready() -> void:
	timer.one_shot = false
	chairs_to_wall = 130
	AudioHandler.instance_music()
	AudioHandler.set_stream(music)
	Global.cur_level_reference= self
	SignalBus.get_eaten.connect(spawn_animation)
	SignalBus.player_lost.connect(reset_field)
	SignalBus.player_won.connect(player_won)
	music_start()
	AudioHandler.play_music()
	$"Place your obstacles under here".bake_navigation_polygon(true)
	for child in get_node("UILayer/EnemyArrowPath").get_children():
		child.queue_free()
	
	theta = randf_range(-PI / chairs_num, PI / chairs_num)
	for i in range(chairs_num):
		var new_chair = chair.instantiate()
		new_chair.global_position = chairs_center +Vector2(cos(theta)*chairs_radius, sin(theta)*chairs_radius)
		new_chair.rotation = theta+PI/2
		new_chair.sprite.global_rotation = 0
		theta += TAU/chairs_num
		add_child(new_chair)
		await get_tree().create_timer(0.01).timeout
		
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug1"):
		SignalBus.player_lost.emit()

#region Music start and stop functions
func music_stop():
	if music_on:
		inner_wall.get_child(0).disabled = true
		inner_wall.visible = false
		music_on = false
		print("music stopped")
		SignalBus.emit_signal("music_stopped")
		await SignalBus.all_chairs_taken
		await get_tree().create_timer(2).timeout
		chairs_swap()
		await get_tree().create_timer(0.1).timeout
		music_start()



func music_start():
	if !music_on:
		print("music started")
		music_on = true
		SignalBus.emit_signal('music_started')
		inner_wall.get_child(0).disabled = false
		inner_wall.visible = true
		var powerups_to_remove = []
		for powerup in Global.round_powerups_active:
			if Global.round_powerups_active[powerup] <= 1:
				powerups_to_remove.append(powerup)
			else:
				Global.round_powerups_active[powerup] -= 1
		for powerup in powerups_to_remove:
			Global.round_powerups_active.erase(powerup)
			var node_removed = Global.cur_level_reference.get_node(NodePath(powerup))
			if node_removed:
				Global.cur_level_reference.remove_child(node_removed)
				node_removed.queue_free()
	
	if randf() < 0.6 * Global.passive_mults["luck"] and not is_tutorial:
		SignalBus.powerup_pickup.emit()
	timer.wait_time =randi_range(5,10)
	timer.start()
	SignalBus.emit_signal("music_started")
	for child in get_node("UILayer/EnemyArrowPath").get_children():
		child.queue_free()

func chairs_swap():
	print("chair kill" + str(chairs_num))
	SignalBus.emit_signal("chairs_swapped")
	if Global.chairs.size()>=1:
		Global.chairs.pop_back().remove()	
		chairs_num -= 1
		
	print(Global.chairs.size())
	if chair_tween and chair_tween.is_valid():
		chair_tween.kill()
	theta = randf_range(-PI / chairs_num, PI / chairs_num)
	for chairs in Global.chairs:
		if chairs != null:
			chair_tween = create_tween()
			chair_tween.tween_property(chairs, "global_position", chairs_center+Vector2(cos(theta)*chairs_radius, sin(theta)*chairs_radius),0.1)
			chairs.rotation = theta+PI/2
			chairs.sprite.global_rotation = 0
			theta+=TAU/chairs_num

##spawn in death for enemies and player animations
func spawn_animation(target):
	var death_animation = death_animation_packed.instantiate()
	death_animation.target = target
	death_animation.camera = $Camera2D
	add_child(death_animation)


##Makes the game over screen appear
func reset_field():
	for powerup in Global.player_powerups:
		powerup.uses_left = powerup.uses_from_round
	Global.round_powerups_active = {}
	for chairs in Global.chairs:
		if chairs: chairs.queue_free()
	Global.chairs=[]

func player_won():
	for chairs in Global.chairs:
		chairs.queue_free()
	Global.chairs=[]
	chairs_num = 0


func _on_timer_timeout() -> void:
	music_stop()
	pass # Replace with function body.
	
