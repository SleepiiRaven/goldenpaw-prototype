extends Node2D
var MERCHANT_SCENE : PackedScene = preload("res://merchant/merchant.tscn")
var MERCENARY_SCENE : PackedScene = preload("res://mercenary/mercenary.tscn")

func send_item_to_merchant(item):
	for client_id in GDSync.lobby_get_all_clients():
		if GDSync.player_get_data(client_id, "role") == "merchant":
			GDSync.call_func_on(client_id, take_item_merchant, [item])
	
func send_item_to_mercenary(item):
	for client_id in GDSync.lobby_get_all_clients():
		if GDSync.player_get_data(client_id, "role") == "mercenary":
			GDSync.call_func_on(client_id, take_item_mercenary, [item])

func take_item_merchant(item):
	$Merchant.claim_item(item)

func take_item_mercenary(item):
	$Mercenary.claim_item(item)

func _enter_tree() -> void:
	GDSync.disconnected.connect(disconnected)
	
	%TextChat.load_chat()
	
	for client_id in GDSync.lobby_get_all_clients():
		var instance
		
		var role = GDSync.player_get_data(client_id, "role")
		if role == "merchant":
			instance = MERCHANT_SCENE.instantiate()
		elif role == "mercenary":
			instance = MERCENARY_SCENE.instantiate()
		else:
			continue
		
		add_child(instance)
		
		GDSync.set_gdsync_owner(instance, client_id)
			

func disconnected():
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")

func loss():
	GDSync.change_scene("res://menus/loss.tscn")
	
