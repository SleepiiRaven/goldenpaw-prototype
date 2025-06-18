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
		var role = GDSync.player_get_data(client_id, "role")
		if role == "merchant":
			GDSync.set_gdsync_owner($Merchant, client_id)
			GDSync.call_func_on(client_id, $Merchant.show)
		elif role == "mercenary":
			GDSync.set_gdsync_owner($Mercenary, client_id)
			GDSync.call_func_on(client_id, $Mercenary.show)
			GDSync.call_func_on(client_id, $Mercenary/ParallaxBackground.show)
		else:
			continue

func disconnected():
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")

func loss():
	GDSync.change_scene("res://menus/loss.tscn")
	
