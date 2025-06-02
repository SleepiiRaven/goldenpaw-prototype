extends Node2D

var items = {
	
}



func claim_item(item):
	pass


func _on_send_button_pressed() -> void:
	for child in %Send.get_children():
		get_tree().get_root().get_node("Main").send_item_to_bodyguard(child.item)
		child.queue_free()
