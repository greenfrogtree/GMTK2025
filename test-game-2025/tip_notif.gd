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
	#print("won tween")
	#if tween:
	#	tween.kill()
	#print("won tween2")
	#label.text = str(text)
	#sprite_2d.texture = icon
	#print("won tween3")

func play_animation():
	tween = create_tween()
	tween.tween_property(self, "global_position", Vector2(180, 20), 1.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(5.0).timeout
	print("won tween4")
	tween.kill()
	tween = create_tween()
	print("won tween5")
	tween.tween_property(self, "global_position", Vector2(180, -220), 1.5)
	await tween.finished
	print("won tween6")
	tween.kill()
	queue_free()
