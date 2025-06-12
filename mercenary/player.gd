extends CharacterBody2D

@onready var item_scn = preload("res://mercenary/draggable_item.tscn")

@export var max_speed = 300
@export var roll_speed = 1200
@export var roll_duration = 0.2
@export var roll_cooldown = 1.0

var is_rolling = false
var roll_timer = 0.0
var roll_cooldown_timer = 0.0
var roll_direction = Vector2.ZERO
var invulnerability_ticks = 0.0

var max_health = 10
var health = max_health

# General variables.
var direction = Vector2.DOWN
var current_velocity = Vector2.ZERO

func _ready() -> void:
	if !GDSync.is_gdsync_owner(self): return
	
	$Camera2D.make_current()
	$UI/Label.text = "Health: " + str(health) + "/" + str(max_health)
	
	$Weapon/Sword.hold()

func _process(delta: float):
	if !GDSync.is_gdsync_owner(self): return
	
	if invulnerability_ticks > 0:
		invulnerability_ticks -= delta
		if invulnerability_ticks < 0:
			invulnerability_ticks = 0
			$AnimationPlayer.play("RESET")
			for area in $HurtBox.get_overlapping_areas():
				_on_hurt_box_area_entered(area)
			for body in $HurtBox.get_overlapping_bodies():
				_on_hurt_box_body_entered(body)
	
	if is_rolling:
		roll_timer -= delta
		
	if roll_timer <= 0:
		is_rolling = false
	
	move(delta)

	if roll_cooldown_timer > 0:
		roll_cooldown_timer -= delta

	if Input.is_action_just_pressed("dash") and roll_cooldown_timer <= 0 and not is_rolling:
		start_roll()

func start_roll():
	is_rolling = true
	roll_timer = roll_duration
	roll_cooldown_timer = roll_cooldown
	var input_vector = Input.get_vector("left", "right", "up", "down")
	if input_vector != Vector2.ZERO:
		roll_direction = direction.normalized()
	else:
		roll_direction = global_position.direction_to(get_global_mouse_position())
	current_velocity = roll_direction * roll_speed

func move(_delta: float):
	var input_vector = Input.get_vector("left", "right", "up", "down")
	if input_vector != Vector2.ZERO:
		direction = input_vector.normalized()
		if not is_rolling:
			current_velocity = direction * max_speed
	elif not is_rolling:
		current_velocity = Vector2.ZERO

	velocity = current_velocity
	#look_at(get_global_mouse_position())
	move_and_slide()

func _on_hurt_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("damage_player") and not is_rolling:
		damage(1)

func _on_hurt_box_area_entered(area: Area2D) -> void:
	if area.is_in_group("damage_player") and not is_rolling:
		damage(1)
	
	if area.name.contains("WeaponDrop"):
		for child in $Weapon.get_children():
			child.queue_free()
		
		var weapon = area.weapon_type.instantiate()
		weapon.position = Vector2(128, 0)
		weapon.hold()
		$Weapon.call_deferred("add_child", weapon)
		
		area.queue_free()
	
	if area.is_in_group("item_pickup"):
		var item_instance = item_scn.instantiate()
		item_instance.item = area.item
		area.queue_free()

		$UI/InventoryHolder/VBoxContainer/InventoryHover/Inventory.add_child(item_instance)

func damage(number):
	if (invulnerability_ticks <= 0):
		invulnerability_ticks = 1
		$AnimationPlayer.play("invuln")
		health -= 1
		
		if health < 0:
			if Global.is_multiplayer:
				get_tree().get_root().get_node("Main").loss()
			else:
				get_tree().change_scene_to_file("res://menus/loss.tscn")
		
		$UI/Label.text = "Health: " + str(health) + "/" + str(max_health)
