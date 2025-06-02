extends CharacterBody2D

@export var max_speed = 300
@export var roll_speed = 1200
@export var roll_duration = 0.2
@export var roll_cooldown = 1.0

var is_rolling = false
var roll_timer = 0.0
var roll_cooldown_timer = 0.0
var roll_direction = Vector2.ZERO
var invulnerability_ticks = 0.0

var health = 10

# General variables.
var direction = Vector2.DOWN
var current_velocity = Vector2.ZERO

func _ready() -> void:
	if !GDSync.is_gdsync_owner(self): return
	
	$Camera2D.make_current()

func _physics_process(delta: float):
	if !GDSync.is_gdsync_owner(self): return
	
	if invulnerability_ticks > 0:
		invulnerability_ticks -= delta
		if invulnerability_ticks < 0:
			invulnerability_ticks = 0
	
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

func move(delta: float):
	var input_vector = Input.get_vector("left", "right", "up", "down")
	if input_vector != Vector2.ZERO:
		direction = input_vector.normalized()
		if not is_rolling:
			current_velocity = direction * max_speed
	elif not is_rolling:
		current_velocity = Vector2.ZERO

	velocity = current_velocity
	look_at(get_global_mouse_position())
	move_and_slide()
