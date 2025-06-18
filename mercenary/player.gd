extends CharacterBody2D

@onready var item_scn = preload("res://mercenary/draggable_item.tscn")

@export var max_speed = 300
@export var roll_speed = 600
@export var roll_duration = 0.2
@export var roll_cooldown = 1.0
@export var jump_velocity = -800.0
@export var gravity_force = 1200.0
@export var coyote_time = 0.1
@export var jump_buffer_time = 0.1
@export var acceleration = 4000.0
@export var friction = 3000.0
@export var air_friction = 300.0

var dying = false

var last_safe_pos = Vector2.ZERO
var is_rolling = false
var roll_timer = 0.0
var roll_cooldown_timer = 0.0
var roll_direction = Vector2.ZERO
var invulnerability_ticks = 0.0
var gravity = 0.0

var max_health = 10
var health = max_health

var is_jumping = false
var coyote_timer = 0.0
var jump_buffer_timer = 0.0

var direction = Vector2.DOWN
var current_velocity = Vector2.ZERO

var paused = false

func pause_player():
	paused = true
	velocity = Vector2.ZERO

func unpause_player():
	paused = false

func _ready() -> void:
	if !GDSync.is_gdsync_owner(self): return
	
	$Camera2D.enabled = true
	$Camera2D.make_current()
	$Camera2D/UI/Control/Label.text = "Health: " + str(health) + "/" + str(max_health)
	
	$Weapon/Sword.hold()

func _physics_process(delta: float) -> void:
	if !GDSync.is_gdsync_owner(self) or paused or dying: return

	handle_timers(delta)

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time

	if Input.is_action_just_pressed("dash") and roll_cooldown_timer <= 0 and not is_rolling:
		start_roll()

	move(delta)

func start_roll():
	is_rolling = true
	roll_timer = roll_duration
	roll_cooldown_timer = roll_cooldown
	roll_direction = Vector2(Input.get_axis("left", "right"), 0).normalized()
	current_velocity = roll_direction * roll_speed

func handle_timers(delta: float) -> void: 	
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

	if roll_cooldown_timer > 0:
		roll_cooldown_timer -= delta

	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

	if jump_buffer_timer > 0:
		jump_buffer_timer -= delta

func move(delta: float) -> void:
	var input_vector = Vector2(Input.get_axis("left", "right"), 0)
	var target_speed = input_vector.x * max_speed

	if not is_rolling:
		if input_vector.x != 0:
			current_velocity.x = move_toward(current_velocity.x, target_speed, acceleration * delta)
		else:
			var friction_to_use = friction if is_on_floor() else air_friction
			current_velocity.x = move_toward(current_velocity.x, 0, friction_to_use * delta)
#
	
	if not is_on_floor():
		current_velocity.y += gravity_force * delta
	else:
		current_velocity.y = 0
		if is_on_floor_only():
			last_safe_pos = global_position

	if jump_buffer_timer > 0 and coyote_timer > 0:
		current_velocity.y = jump_velocity
		jump_buffer_timer = 0
		coyote_timer = 0
		is_jumping = true
	
	animate()

	if is_on_ceiling():
		current_velocity.y = gravity_force * delta
	velocity = current_velocity
	
	move_and_slide()
 	
func animate():
	if Input.is_action_pressed("right"):
		$AnimatedSprite2D.play("walk")
		$AnimatedSprite2D.flip_h = false
	elif Input.is_action_pressed("left"):
		$AnimatedSprite2D.play("walk")
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.play("idle")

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

		$Camera2D/UI/Control/InventoryHolder/VBoxContainer/InventoryHover/Inventory.add_child(item_instance)

func reset_to_last_pos():
	global_position = last_safe_pos
	velocity = Vector2.ZERO
	damage(1)

func damage(number):
	if paused:
		return
	
	if (invulnerability_ticks <= 0):
		invulnerability_ticks = 1
		$AnimationPlayer.play("invuln")
		health -= number
		
		if health <= 0:
			$AnimatedSprite2D.play("die")
			dying = true
		
		$Camera2D/UI/Control/Label.text = "Health: " + str(health) + "/" + str(max_health)


func _on_animated_sprite_2d_animation_finished() -> void:
	if $AnimatedSprite2D.animation != "die":
		return
	
	if Global.is_multiplayer:
		get_tree().get_root().get_node("Main").loss()
	else:
		get_tree().change_scene_to_file("res://menus/loss.tscn")
