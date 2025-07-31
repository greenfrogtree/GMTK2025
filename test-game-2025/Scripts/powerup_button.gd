extends Control
@export var image: TextureRect
@export var description: RichTextLabel
@export var item_name: RichTextLabel


func set_details(info: Resource):
	image.texture = info.image
	description.text = info.description
	item_name.text = info.powerup_name


func add_powerup(powerup: powerupres):
	if Global.powerups.has(powerup):
		powerup.count += 1
	else:
		Global.powerups.append(powerup)
	
