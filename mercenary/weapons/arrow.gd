extends CharacterBody2D

var target : Vector2
var speed = 500
var damage : int
var kb : float

func _ready():
	print("im alive")
	velocity = global_position.direction_to(target) * speed

func _process(delta: float) -> void:
	move_and_slide()

func hit():
	queue_free()
