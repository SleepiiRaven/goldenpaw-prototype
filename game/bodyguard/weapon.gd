extends Node2D

@onready var turn_speed = 5.0 / get_child(0).weight

@export var momentum_bias = 0.4

var last_rotation_direction = 1.0

func _physics_process(delta):
	var direction = get_global_mouse_position() - global_position
	var target_angle = direction.angle()
	var angle_diff = wrapf(target_angle - rotation, -PI, PI)

	var preferred_direction = sign(last_rotation_direction)
	var same_dir_angle_diff = wrapf(target_angle - rotation + (preferred_direction * PI * 2), -PI, PI)
	
	if abs(same_dir_angle_diff) < abs(angle_diff) + momentum_bias:
		angle_diff = same_dir_angle_diff

	last_rotation_direction = sign(angle_diff)

	# Apply rotation
	rotation += angle_diff * turn_speed * delta
