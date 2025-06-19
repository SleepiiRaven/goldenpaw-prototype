extends CharacterBody2D

@export var player : CharacterBody2D

var uses = 3
var speed = 250
var follow_point

func _process(delta):
	if !GDSync.is_gdsync_owner(self): return
	if !Input.is_action_pressed("click") and Global.holder_instance != null and Global.curr_item != null:
		var rect = Rect2(global_position, Vector2($Sprite2D.texture.get_width(), $Sprite2D.texture.get_height()) * 5)
		print(rect.abs())
		
		print(uses)
		if rect.abs().has_point(get_global_mouse_position()) and uses > 0:
			print("hi")
			uses -= 1
			
			if Global.is_multiplayer:
				get_tree().get_root().get_node("Main").send_item_to_merchant(Global.curr_item.item)
			Global.holder_instance.queue_free()
			Global.curr_item.queue_free()
		else:
			Global.holder_instance.queue_free()
			Global.curr_item.get_node("Item").show()
	
	if not follow_point:
		if player:
			follow_point = player.get_node("PortalFollowPoint")
	else:
		var target = follow_point.global_position
		velocity = Vector2.ZERO
		if position.distance_to(target) > 5:
			velocity = position.direction_to(target) * speed

		if velocity.x != 0:
			$Sprite2D.scale.x = sign(velocity.x)

		move_and_slide()
		
