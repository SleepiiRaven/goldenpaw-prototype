extends "res://game/merchant/item_container.gd"

@onready var level = %HappinessLevel

func _add_coins(amount):
	level.add_happiness(amount)

func _add_item(item):
	var amount = get_tree().get_root().get_node("Main/Merchant").value(item)
	level.add_happiness(amount)
	
func _remove_coins(amount):
	level.add_happiness(-amount)

func _remove_item(item):
	var amount = get_tree().get_root().get_node("Main/Merchant").value(item)
	level.add_happiness(-amount)
