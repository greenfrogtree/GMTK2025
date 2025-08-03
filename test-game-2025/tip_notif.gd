class_name PowerupHint extends Control

#Im so done with this shit, fuck you all
@onready var label: Label = $Label
@onready var sprite_2d: Sprite2D = $Sprite2D

var tween: Tween
var text := "OHHHH GIRLS JUST WANNA HAVE FU-UN":
	set(new_text):
		if new_text:
			text = new_text

var icon:= preload("res://Assets/Props/Speed_boost.png"):
	set(new_icon):
		if new_icon:
			icon = new_icon

func _ready() -> void:
	global_position = Vector2(180, -220)
	if tween:
		tween.kill()
	tween = create_tween()
	label.text = str(text)
	sprite_2d.texture = icon
	tween.tween_property(self, "global_position", Vector2(180, 20), 1.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(5.0).timeout
	tween.kill()
	tween = create_tween()
	tween.tween_property(self, "global_position", Vector2(180, -220), 1.5)
	await tween.finished
	tween.kill()
	queue_free()
