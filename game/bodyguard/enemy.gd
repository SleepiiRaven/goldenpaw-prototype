extends CharacterBody2D

@onready var player = get_tree().get_root().get_node("Main/Bodyguard/%Player")
@onready var item_scn = preload("res://game/bodyguard/item.tscn")
@export var speed = 100
@export var health = 5

func _physics_process(delta: float) -> void:
	if (global_position.distance_squared_to(player.global_position) > pow(620,2)):
		return
	
	velocity = lerp(velocity, global_position.direction_to(player.global_position) * speed, 1)
	move_and_slide()


func _on_hurt_box_body_entered(body: Node2D) -> void:
	if (body.is_in_group("damage_enemies")):
		damage(body.damage)
		body.hit()
		

func _on_hurt_box_area_entered(area: Area2D) -> void:
	if (area.is_in_group("damage_enemies")):
		damage(area.damage)
		area.hit()

func damage(amount):
	health -= amount
	if (health <= 0):
		if (randi_range(0, 2) == 0):
			var item_inst = item_scn.instantiate()
			item_inst.global_position = global_position
			get_parent().call_deferred("add_child", item_inst)
		queue_free()
