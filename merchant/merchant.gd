extends Node2D

var sendable = [
	"sword",
	"staff"
]

var reputation = 0

func claim_item(item):
	pass
	#var item_instance = item_scn.instantiate()
	#item_instance.item = item
	#
	#%Inbox.add_child(item_instance)

#func _on_send_button_pressed() -> void:
	#for child in %Send.get_children():
		#if sendable.has(child.item):
			#if Global.is_multiplayer:
				#get_tree().get_root().get_node("Main").send_item_to_mercenary(child.item)
			#
			#child.queue_free()

func day_over():
	$Control/Customer.day_over()

func night_over():
	$Control/Customer.night_over()

func hide_all_but(exception):
	var all = [
		$Control/Store, $Control/Bestiary, $Control/Customer, $Control/Crafting
	]
	
	for item in all:
		if item != exception:
			item.hide()
		else:
			item.show()

func _on_store_pressed() -> void:
	hide_all_but($Control/Store)

func _on_customer_pressed() -> void:
	hide_all_but($Control/Customer)

func _on_crafting_pressed() -> void:
	hide_all_but($Control/Crafting)

func _on_bestiary_pressed() -> void:
	hide_all_but($Control/Bestiary)
