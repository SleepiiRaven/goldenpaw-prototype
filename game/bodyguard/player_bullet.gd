extends RigidBody2D

@export var max_speed = 1000

var damage = 1
var kb = 200
# General variables.
var current_velocity = Vector2.ZERO

func _ready() -> void:
	var input_vector = Vector2.from_angle(rotation)
	linear_velocity = input_vector.normalized() * max_speed
func hit():
	queue_free()


func _on_life_timer_timeout() -> void:
	queue_free()
