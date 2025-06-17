extends Node2D

var weapon_drop = preload("res://mercenary/weapon_drop.tscn")

func claim_item(item):
	var instance = weapon_drop.instantiate()
	instance.weapon_type = instance.weapon_types[item]
	if instance.weapon_type == null:
		instance.queue_free()
		return
		
	instance.global_position = $Portal.global_position + Vector2(randi_range(-64, 64), randi_range(-64, 64))
	add_child(instance)

func day_over():
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if GDSync.is_gdsync_owner(enemy):
			enemy.queue_free()
	
	%Player.health = %Player.max_health

func night_over():
	pass
		
func _on_world_boundaries_body_entered(body: Node2D) -> void:
	if body == $Player:
		body.reset_to_last_pos()
