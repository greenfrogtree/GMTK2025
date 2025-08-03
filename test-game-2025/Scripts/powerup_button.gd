extends TextureButton
@onready var image: TextureRect = $Image
@onready var description: RichTextLabel = $Description
@onready var item_name: RichTextLabel = $ItemName
@onready var type_rect = $TextureRect
@onready var type_label = $TextureRect/Label
@onready var funny = $Label
@onready var passive_texture = load("res://Assets/Card_red_text.png")
@onready var action_texture = load("res://Assets/Card_green_text.png")
@onready var spawn_texture = load("res://Assets/Card_blue_text.png")
@export var powerup_choose: AudioStream

var _powerup_info: Resource

func _ready():
	self.pressed.connect(_on_button_pressed)

func set_details(info: Resource):
	print("details set")
	_powerup_info = info
	image.texture = _powerup_info.card_preview
	description.text = _powerup_info.description
	item_name.text = _powerup_info.powerup_name
	match _powerup_info.powerup_type:
		_powerup_info.PowerUpType.PASSIVE:
			texture_normal = passive_texture
		_powerup_info.PowerUpType.ACTION:
			texture_normal = action_texture
		_powerup_info.PowerUpType.SPAWN:
			texture_normal = spawn_texture
	funny.text = '"' + _powerup_info.funny + '"'

func _on_button_pressed():
	print("pressed powerup")
	SignalBus.powerup_selected.emit(_powerup_info)
	SignalBus.powerup_choose_sound.emit()
	
