extends CharacterBody2D

var player
@onready var item_scn = preload("res://mercenary/item.tscn")
@export var speed = 100
@export var health = 5

var knockback_velocity = Vector2.ZERO
var invuln = false

func _ready() -> void:
	if Global.is_multiplayer:
		player = get_tree().get_root().get_node("Main/Mercenary/Player")
	else:
		player = get_tree().get_root().get_node("Mercenary/Player")

func _process(delta: float) -> void:
	if !player:
		return
	
	if global_position.distance_squared_to(player.global_position) > pow(620, 2):
		return
	
	var move_velocity = global_position.direction_to(player.global_position) * speed
	velocity = move_velocity + knockback_velocity
	move_and_slide()
	
	# Slowly reduce knockback over time
	knockback_velocity = lerp(knockback_velocity, Vector2.ZERO, 5 * delta)


func _on_hurt_box_body_entered(body: Node2D) -> void:
	if (body.is_in_group("damage_enemies")) and not invuln:
		damage(body.damage, body.kb, body.global_position)
		body.hit()

func _on_hurt_box_area_entered(area: Area2D) -> void:
	if (area.is_in_group("damage_enemies")) and not invuln:
		damage(area.damage, area.kb, area.global_position)
		area.hit()

func damage(amount, kb, source : Vector2):	
	var kb_dir = (global_position - source).normalized()
	knockback_velocity += kb_dir * kb
	
	health -= amount
	
	$AnimationPlayer.play("hit")
	invuln = true
	
	if (health <= 0):
		#if (randi_range(0, 2) == 0):
		var item_inst = item_scn.instantiate()
		item_inst.global_position = global_position
		player.get_parent().call_deferred("add_child", item_inst)
		
		call_deferred("queue_free")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "hit":
		invuln = false
		$AnimationPlayer.play("RESET")
