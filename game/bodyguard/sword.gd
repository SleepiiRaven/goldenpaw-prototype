extends Area2D

var weight = 0.5
var durability = 40
var damage = 1
var kb = 1000

func hold():
	$CollisionShape2D.disabled = false

func hit():
	durability -= 1
	if durability == 0:
		queue_free()
