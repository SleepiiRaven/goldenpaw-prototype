extends Node2D

var items = {
	
}

func claim_item(item):
	pass


func _on_button_pressed() -> void:
	get_parent().send_item_to_bodyguard("potato")
