extends Control

@export var powerup : powerupres

func _ready() -> void:
	SignalBus.player_dash.connect(countdown)
	if powerup:
		print(get_parent().name)
		$TextureRect.texture = powerup.card_preview
		$Label.text = str(powerup.uses_left)
	else:
		print("didn't get powerup")

func countdown():
	print("countdown")
	powerup.uses_left -= 1
	if powerup.uses_left <= 0:
		Global.player_powerups.erase(powerup)
		self.queue_free()
	$Label.text = str(powerup.uses_left)
