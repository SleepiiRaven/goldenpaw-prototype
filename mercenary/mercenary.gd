extends Node2D

var weapon_drop = preload("res://mercenary/weapon_drop.tscn")
@onready var current_room = $Room001

func next_room(node_name: String, entry_name: String):

	$AnimationPlayer.connect("animation_finished", load_room.bind(node_name, entry_name), CONNECT_ONE_SHOT)
	$AnimationPlayer.play("fade_to_black")

func load_room(a: String, node_name: String, entry_name: String):
	$Player.pause_player()
	var node = load(node_name)
	
	if current_room:
		current_room.queue_free()
	
	var room = node.instantiate()
	
	var entry_point = room.get_node(entry_name)
	$Player.global_position = entry_point.global_position
	call_deferred("add_child", room)
	current_room = room
	
	
	room.connect("ready", done_transing, CONNECT_ONE_SHOT)

func done_transing():
	$TransitionTimer.start()
		
func _on_transition_timer_timeout() -> void:
	$AnimationPlayer.play("fade_out")
	$Player.unpause_player()
	
	
	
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
