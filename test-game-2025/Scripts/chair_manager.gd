#is this really a manager? meh
#manages how many chairs are taken, how many chairs are left, if any chairs should disappear off the face of the Eart
extends Node

var chairs_dictionary = {}

func update_chair_count(node: Node):
	if node is Chair:
		chairs_dictionary[node] = node.taken
		chairs_left()
func chairs_left():
	if chairs_dictionary.size() == 0:
		SignalBus.all_chairs_taken.emit()
func remove_chair(chair:Chair):
	if chair in chairs_dictionary:
		chairs_dictionary.erase(chair)


func _on_child_entered_tree(node: Node) -> void:
	update_chair_count(node)
