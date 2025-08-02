extends TextureButton
@onready var image: TextureRect = $Image
@onready var description: RichTextLabel = $Description
@onready var item_name: RichTextLabel = $ItemName
@onready var type_rect = $TextureRect
@onready var type_label = $TextureRect/Label
@onready var funny = $Label

var _powerup_info: Resource

func _ready():
	self.pressed.connect(_on_button_pressed)

func set_details(info: Resource):
	_powerup_info = info
	image.texture = _powerup_info.card_preview
	description.text = _powerup_info.description
	item_name.text = _powerup_info.powerup_name
	match _powerup_info.powerup_type:
		_powerup_info.PowerUpType.PASSIVE:
			type_rect.self_modulate = Color(1.0, 0.78, 0.00)
			type_label.self_modulate = Color(0.51, 0.44, 0.0)
			type_label.text = "Passive"
		_powerup_info.PowerUpType.ACTION:
			type_rect.self_modulate = Color(0.39, 0.78, 1.0)
			type_label.self_modulate = Color(0.09, 0.29, 0.58)
			type_label.text = "Action"
		_powerup_info.PowerUpType.SPAWN:
			type_rect.self_modulate = Color(0.21, 0.85, 0.2)
			type_label.self_modulate = Color(0.0, 0.43, 0.0)
			type_label.text = "Spawn"
	funny.text = '"' + _powerup_info.funny + '"'

func _on_button_pressed():
	SignalBus.powerup_selected.emit(_powerup_info)
