extends Control
@export var dialogues: Array = ["test", "test2", 'dnfeowjnfeoindnvlkcxnvowrnfioenfeoifnoif']
@export var noise: AudioStream
var dialogue_active = false
var active_message : String
var cur_dialogue: String
var dialogue_counter: int = 0
@onready var text = $RichTextLabel.text
@onready var cooldown_timer: Timer = $Timer
signal dialogue_over

func set_dialogue(dialogue: Array):
	dialogues = dialogue
func _ready() ->void:
	pass
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("advance_dialogue"):
		if dialogue_active:
			$RichTextLabel.text = active_message
			$AudioStreamPlayer2D.pitch_scale = randf_range(0.9,1.1)
			$AudioStreamPlayer2D.play()
			dialogue_active = false
			return
			
		elif dialogues.get(dialogue_counter) != null:
			cur_dialogue = dialogues.get(dialogue_counter)
		else:
			emit_signal("dialogue_over")
			queue_free()
		dialogue_counter += 1
		
		$RichTextLabel.text = ""
		type_dialogue(cur_dialogue, 50, dialogue_counter)




func type_dialogue(message: String,speed: float, dialogue_num):
	dialogue_active = true
	active_message = message
	for chara in message:
		if !dialogue_active:
			return
		if chara == " ":
			$AudioStreamPlayer2D.pitch_scale = randf_range(0.9,1.1)
			$AudioStreamPlayer2D.play()
		if dialogue_counter== dialogue_num:
			$RichTextLabel.text+= chara
			await get_tree().create_timer(1.0/speed).timeout		
	dialogue_active = false
