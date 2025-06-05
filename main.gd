extends Node2D
var MERCHANT_SCENE : PackedScene = preload("res://game/merchant/merchant.tscn")
var BODYGUARD_SCENE : PackedScene = preload("res://game/bodyguard/bodyguard.tscn")

func send_item_to_merchant(item):
	for client_id in GDSync.lobby_get_all_clients():
		if GDSync.player_get_data(client_id, "role") == "merchant":
			GDSync.call_func_on(client_id, take_item_merchant, [item])
	
func send_item_to_bodyguard(item):
	for client_id in GDSync.lobby_get_all_clients():
		if GDSync.player_get_data(client_id, "role") == "bodyguard":
			GDSync.call_func_on(client_id, take_item_bodyguard, [item])

func take_item_merchant(item):
	$Merchant.claim_item(item)

func take_item_bodyguard(item):
	$Bodyguard.claim_item(item)

func _enter_tree() -> void:
	GDSync.disconnected.connect(disconnected)
	
	
	%TextChat.load_chat()
	
	for client_id in GDSync.lobby_get_all_clients():
		var instance
		
		print(GDSync.player_get_all_data(client_id))
		var role = GDSync.player_get_data(client_id, "role")
		if role == "merchant":
			instance = MERCHANT_SCENE.instantiate()
		elif role == "bodyguard":
			instance = BODYGUARD_SCENE.instantiate()
		else:
			continue
		
		add_child(instance)
		
		GDSync.set_gdsync_owner(instance, client_id)

func disconnected():
	get_tree().change_scene_to_file("res://Menus/main_menu.tscn")

func loss():
	GDSync.change_scene("res://menus/loss.tscn")
	
