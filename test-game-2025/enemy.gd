extends CharacterBody2D
enum State {CIRCLE, CHAIR, SEATED}
const CENTER = Vector2(0,0)
var cur_state: State
var cur_point: Vector2
var next_point: Vector2
var nearest_chair
var relposition
var tangent = Vector2(0,0)
var perpendicular = Vector2(0,0)
var radius: int
@export var speed: int
@export var target_radius: int
func _ready() -> void:
	pass
	SignalBus.music_stopped.connect(music_stopped)
	SignalBus.music_started.connect(music_started)
func _process(delta: float) -> void:
	pass
	
	match cur_state:
		State.CIRCLE:
			relposition = CENTER - global_position
			radius = relposition.length()
			tangent.y = -relposition.x
			tangent.x= relposition.y 
			perpendicular = Vector2(-tangent.y, tangent.x)
			velocity = tangent.normalized()* speed
			if radius < target_radius:
				velocity -= relposition.normalized()*speed/10
			elif radius > target_radius:
				velocity += relposition.normalized()*speed/10
		State.CHAIR:
			if nearest_chair == null or nearest_chair.taken:
				chair()
			if nearest_chair != null:
				velocity = speed/2*(nearest_chair.global_position-global_position).normalized()
			if nearest_chair == null:
				cur_state = State.CIRCLE
		State.SEATED:
			velocity = Vector2(0,0)
	move_and_slide()
func chair():
	var cur_nearest
	var cur_nearest_length : int =10000
	for i in Global.chairs:
		if (i.global_position-global_position).length() <= cur_nearest_length and i.taken == false:
			cur_nearest = i
			cur_nearest_length = (i.global_position-global_position).length()
	nearest_chair = cur_nearest
func sit(chair):
	if cur_state == State.SEATED:
		return
	if chair.taken == true:
		return
	global_position = chair.global_position
	cur_state = State.SEATED
	chair.taken = true
	chair.occupant = self
func unsit():
	cur_state = State.CIRCLE

func music_stopped():
	cur_state = State.CHAIR
func music_started():
	cur_state = State.CIRCLE
