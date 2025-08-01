extends Camera2D
@export var bg: Sprite2D
@export var player: CharacterBody2D
func _ready()->void:
	limit_bottom = bg.texture.get_height()/2
	limit_top = -bg.texture.get_height()/2
	limit_left = -bg.texture.get_width()/2
	limit_right = bg.texture.get_width()/2
	
func _process(delta: float) -> void:
	if player != null:	
		global_position = player.global_position
