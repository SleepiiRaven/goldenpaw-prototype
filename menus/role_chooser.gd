extends PanelContainer

@onready var merchant_icons = [
	$VBoxContainer/CenterContainer/HBoxContainer/VBoxContainer/HBoxContainer/TextureRect,
	$VBoxContainer/CenterContainer/HBoxContainer/VBoxContainer/HBoxContainer/TextureRect2
]

@onready var bodyguard_icons = [
	$VBoxContainer/CenterContainer/HBoxContainer/VBoxContainer2/HBoxContainer/TextureRect,
	$VBoxContainer/CenterContainer/HBoxContainer/VBoxContainer2/HBoxContainer/TextureRect2
]


@onready var nums_to_merchant_icon = {
}
@onready var nums_to_bodyguard_icon = {
}

#func _init():
#	Connect all signals for player joining and leaving. Also handle disconnects!
	#call_deferred("connect", GDSync.disconnected, disconnected)
	#call_deferred("connect", GDSync.kicked, _on_leave_pressed)
	
func disconnected():
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")

func _ready():
#	Show the start button only if this player is the host
	$VBoxContainer/HBoxContainer/Start.visible = GDSync.is_host()
	
	for node in merchant_icons:
		GDSync.expose_node(node)
		
	for node in bodyguard_icons:
		GDSync.expose_node(node)
	
	var clientID = GDSync.get_client_id()
	
	if GDSync.is_host():
		nums_to_bodyguard_icon.set(clientID, bodyguard_icons[0])
		nums_to_merchant_icon.set(clientID, merchant_icons[0])
	else:
		nums_to_bodyguard_icon.set(clientID, bodyguard_icons[1])
		nums_to_merchant_icon.set(clientID, merchant_icons[1])

func _on_start_pressed():
	
	GDSync.lobby_close()
	
	set_role(0)
		
	for clientID in GDSync.lobby_get_all_clients():
		if clientID == GDSync.get_client_id(): continue
		
		GDSync.call_func_on(clientID, set_role, [1])
		
	GDSync.change_scene("res://main.tscn")

func _on_leave_pressed():
#	Leave the current lobby and switch back to the lobby browser
	GDSync.lobby_leave()
	get_tree().change_scene_to_file("res://menus/lobby_browsing_menu.tscn")

func _on_merchant_pressed() -> void:
	var changers_id = GDSync.get_client_id()
	
	for clientID in GDSync.lobby_get_all_clients():
		GDSync.call_func_on(clientID, nums_to_merchant_icon[changers_id].show)
		GDSync.call_func_on(clientID, nums_to_bodyguard_icon[changers_id].hide)
	
		GDSync.call_func_on(clientID, changed_role)

func _on_bodyguard_pressed() -> void:
	var changers_id = GDSync.get_client_id()
	
	for clientID in GDSync.lobby_get_all_clients():
		GDSync.call_func_on(clientID, nums_to_merchant_icon[changers_id].hide)
		GDSync.call_func_on(clientID, nums_to_bodyguard_icon[changers_id].show)
		
		GDSync.call_func_on(clientID, changed_role)
	
func set_role(pos):
	if (merchant_icons[pos].visible):
		print("nh,m")
		GDSync.player_set_data("role", "merchant")
	elif (bodyguard_icons[pos].visible):
		print("nh,b")
		GDSync.player_set_data("role", "bodyguard")
	
	print(GDSync.player_get_data(GDSync.get_client_id(), "role"))

func changed_role():
	if (!GDSync.is_host()): return
	
	if ((bodyguard_icons[0].visible and bodyguard_icons[1].visible) or (merchant_icons[0].visible and merchant_icons[1].visible) or (!bodyguard_icons[0].visible and !merchant_icons[0].visible) or (!bodyguard_icons[1].visible and !merchant_icons[1].visible)):
		$VBoxContainer/HBoxContainer/Start.disabled = true
	else:
		$VBoxContainer/HBoxContainer/Start.disabled = false
	
