extends PathFollow2D

var icon := preload("res://icon.svg"):
	set(new_icon):
		icon = new_icon
@onready var sprite_2d: Sprite2D = $Sprite2D

@export var enemy: PathFollow2D

func _ready() -> void:
	sprite_2d.texture = icon
	SignalBus.remove_detector.connect(remove_enemy_pointer)

func _process(delta: float) -> void:
	if enemy:
		self.progress_ratio = enemy.progress_ratio

func remove_enemy_pointer():
	queue_free()
