extends Area2D
@export var target_room_path: String
@export var entry_point_name: String

func _on_body_entered(body):
	print("entered body")
	
	if body.is_in_group("player"):
		print("body is player")
		var merc
		if Global.is_multiplayer:
			merc = get_tree().get_root().get_node("Main/Mercenary")
		else:
			merc = get_tree().get_root().get_node("Mercenary")
		print("next room")
		merc.next_room(target_room_path, entry_point_name)
