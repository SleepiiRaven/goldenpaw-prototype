extends Node2D

func _process(_delta: float) -> void:
	if !GDSync.is_gdsync_owner(self): return
	if !Input.is_action_pressed("click") and Global.holder_instance != null and Global.curr_item != null:
		var rect = Rect2(global_position, Vector2($Sprite2D.texture.get_width(), $Sprite2D.texture.get_height()) * $Sprite2D.scale)
		if rect.has_point(get_global_mouse_position()):
			if Global.is_multiplayer:
				get_tree().get_root().get_node("Main").send_item_to_merchant(Global.curr_item.item)
			Global.holder_instance.queue_free()
			Global.curr_item.queue_free()
		else:
			Global.holder_instance.queue_free()
			Global.curr_item.get_node("Item").show()
