#tracks how many chairs are taken, how many chairs are left and if any chairs should disappear off the face of the Eart
extends Node

var chairs_dictionary = {}

func _ready() -> void:
	chairs_dictionary.clear()
	SignalBus.chair_count_changed.connect(update_chair_count)
	SignalBus.chair_destroyed.connect(remove_chair)

func update_chair_count(node: Node):
	if node is Chair:
		if node.taken == false:
			chairs_dictionary[node] = node.taken
		else:
			remove_chair(node)
		chairs_left()
func chairs_left():
	print("chairs left ",chairs_dictionary.size())
	if chairs_dictionary.size() == 0:
		print("all chairs taken")
		SignalBus.all_chairs_taken.emit()

func remove_chair(chair:Chair):
	if chair in chairs_dictionary:
		chairs_dictionary.erase(chair)

func _on_child_entered_tree(node: Node) -> void:
	update_chair_count(node)
