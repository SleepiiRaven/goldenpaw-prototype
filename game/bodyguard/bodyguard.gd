extends Node2D

var weapon_drop = preload("res://game/bodyguard/weapon_drop.tscn")
var enemy = preload("res://game/bodyguard/enemy.tscn")

func claim_item(item):
	var instance = weapon_drop.instantiate()
	instance.weapon_type = instance.weapon_types[item]
	if instance.weapon_type == null:
		instance.queue_free()
		return
		
	instance.global_position = $Portal.global_position + Vector2(randi_range(-64, 64), randi_range(-64, 64))
	add_child(instance)


func _on_enemy_spawn_timer_timeout() -> void:
	for child in %EnemyEmitter.get_children():
		var enemy_instance = enemy.instantiate()
		enemy_instance.global_position = child.global_position
		add_child(enemy_instance)
		
