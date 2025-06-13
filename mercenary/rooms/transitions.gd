extends Node2D

func _on_door_enable_timer_timeout() -> void:
	for child in get_children():
		for child2 in child.get_children():
			if child2 is CollisionShape2D:
				child2.disabled = false 
				print(child2)
