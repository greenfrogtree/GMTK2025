extends Node

var chairs = []

func _ready() -> void:
	SignalBus.start.connect(_on_start)

func _on_start():
	print(get_tree().get_current_scene())
