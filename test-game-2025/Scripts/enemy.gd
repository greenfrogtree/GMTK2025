extends CharacterBody2D
enum State {CIRCLE, CHAIR, SEATED}
const CENTER = Vector2(0,0)

#region Regular variables
var cur_state: State
var cur_point: Vector2
var next_point: Vector2
var nearest_chair
var relposition
var tangent = Vector2(0,0)
var perpendicular = Vector2(0,0)
var radius: int
var moveTween: Tween
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

#endregion

#region Export variables
@export var speed: int
@export var target_radius: int
#endregion

#region Overloaded functions
func _ready() -> void:
	SignalBus.music_stopped.connect(music_stopped)
	SignalBus.music_started.connect(music_started)
	

func _process(delta: float) -> void:
	#region State machine 
	match cur_state:
		#Movement State
		State.CIRCLE:
			collision_shape_2d.disabled = false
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
		
		#Pick a chair and SIT!!
		State.CHAIR:
			if nearest_chair == null or nearest_chair.taken:
				chair()
			if nearest_chair != null:
				velocity = speed/2*(nearest_chair.global_position-global_position).normalized()
			if nearest_chair == null:
				cur_state = State.CIRCLE
		State.SEATED:
			collision_shape_2d.disabled = true
			velocity = Vector2(0,0)

	#endregion
	move_and_slide()
	
#endregion

#region Chair functions

func chair():
	var cur_nearest
	var cur_nearest_length : int =10000
	for i in Global.chairs:
		if (i.global_position - self.global_position).length() <= cur_nearest_length and i.taken == false:
			cur_nearest = i
			cur_nearest_length = (i.global_position-global_position).length()
	nearest_chair = cur_nearest


func sit(chair: Chair):
	if !moveTween:
		moveTween = create_tween()
	moveTween = create_tween()
	if moveTween.is_running():
		moveTween.kill()
	
	if cur_state == State.SEATED:
		return
	#for smooth movement
	moveTween.tween_property(self, "position", chair.position, speed/100)
#	global_position = chair.global_position
	if chair.taken == true:
		return
	cur_state = State.SEATED
	chair.taken = true
	chair.occupant = self

func unsit():
	cur_state = State.CIRCLE
#endregion

#region Music functions
func music_stopped():
	cur_state = State.CHAIR
func music_started():
	cur_state = State.CIRCLE
#endregion 
