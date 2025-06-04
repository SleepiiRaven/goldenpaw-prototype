extends Control

func _physics_process(delta: float) -> void:
	if !GDSync.is_gdsync_owner(self): return
	if !Input.is_action_pressed("click") and Global.holder_instance != null and Global.curr_item != null:
		print(get_rect(), get_global_mouse_position())
		if get_rect().has_point(get_global_mouse_position()):
			get_tree().get_root().get_node("Main").send_item_to_merchant(Global.curr_item.get_node("Item").item)
			Global.holder_instance.queue_free()
			Global.curr_item.queue_free()
		else:
			Global.holder_instance.queue_free()
			Global.curr_item.get_node("Item").show()
