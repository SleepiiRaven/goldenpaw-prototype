extends GridContainer

func _physics_process(delta: float) -> void:
	if !GDSync.is_gdsync_owner(self): return
	if !Input.is_action_pressed("click") and Global.holder_instance != null and Global.curr_item != null:
		if get_rect().has_point(get_local_mouse_position()):
			Global.curr_item.reparent(self)
		
		Global.curr_item.get_node("Item/ColorRect").modulate = Color.RED
		Global.curr_item.get_node("Item").show()
		Global.holder_instance.queue_free()
