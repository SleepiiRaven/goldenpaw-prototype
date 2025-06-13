extends Control

func _ready():
#	Connect all signals related to connecting to the servers
	GDSync.connected.connect(connected)
	GDSync.connection_failed.connect(connection_failed)
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	Global.is_multiplayer = true
	
func _on_connect_pressed() -> void:
	if Global.is_multiplayer:
		%Connect.disabled = true
		
		GDSync.start_multiplayer()
	else:
		get_tree().change_scene_to_file("res://menus/dev_mode_menu.tscn")

func connected():
	get_tree().change_scene_to_file("res://menus/lobby_browsing_menu.tscn")

func connection_failed(error : int):
	%Connect.disabled = false
	%Message.modulate = Color.INDIAN_RED
	match(error):
		ENUMS.CONNECTION_FAILED.INVALID_PUBLIC_KEY:
			%Message.text = "The public or private key you entered were invalid."
		ENUMS.CONNECTION_FAILED.TIMEOUT:
			%Message.text = "Unable to connect, please check your internet connection."


func _on_check_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		Global.is_multiplayer = false
	else:
		Global.is_multiplayer = true
