extends Area2D

func _on_body_entered(body):
	if body.is_in_group("player"):
		var manager = get_parent().get_parent()
		if manager:
			manager.next_room(get_parent())
