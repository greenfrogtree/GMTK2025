extends Control
@export var image: TextureRect
@export var description: RichTextLabel
@export var item_name: RichTextLabel
func set_details(info: Resource):
	image.texture = info.image
	description.text = info.description
	item_name.text = info.powerup_name
