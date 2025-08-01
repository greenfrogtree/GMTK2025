extends Control
@export var dialogues: Array = ["test", "test2", 'dnfeowjnfeoindnvlkcxnvowrnfioenfeoifnoif']
var cur_dialogue: String
var dialogue_counter: int = 0
@onready var text = $RichTextLabel.text
@onready var cooldown_timer: Timer = $Timer
func set_dialogue(dialogue: Array):
	dialogues = dialogue
func _ready() ->void:
	pass
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("advance_dialogue"):
		
		if dialogues.get(dialogue_counter) != null:
			cur_dialogue = dialogues.get(dialogue_counter)
		else:
			queue_free()
		print(cur_dialogue)
		dialogue_counter += 1
		
			
		$RichTextLabel.text = ""
		type_dialogue(cur_dialogue, 50)

func type_dialogue(message: String,speed: float):
	for char in message:
		$RichTextLabel.text+= char
		await get_tree().create_timer(1.0/speed).timeout
		print(char)
		
		
		
