extends TextureButton
@onready var image: TextureRect = $Image
@onready var description: RichTextLabel = $Description
@onready var item_name: RichTextLabel = $ItemName

var _powerup_info: Dictionary

func _ready():
	self.pressed.connect(_on_button_pressed)

func set_details(info: Dictionary):
	_powerup_info = info
	#image.texture = _powerup_info.image
	description.text = _powerup_info["description"]
	item_name.text = _powerup_info["powerup_name"]

func _on_button_pressed():
	SignalBus.powerup_selected.emit(_powerup_info)
