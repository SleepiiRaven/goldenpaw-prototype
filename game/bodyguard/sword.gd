extends Area2D

var weight = 0.5
var durability = 50
var damage = 1

func hold():
	$CollisionShape2D.disabled = false

func hit():
	durability -= 1
	if durability == 0:
		queue_free()
