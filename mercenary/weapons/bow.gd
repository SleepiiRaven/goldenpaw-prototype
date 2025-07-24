extends Node2D

var damage = 1
var kb = 1000
var durability = 50
var impact_time = 0.1

@onready var bullet = preload("res://mercenary/weapons/arrow.tscn")

func primary():
	var bullet_instance = bullet.instantiate()
	bullet_instance.global_position = $ShootLoc.global_position
	bullet_instance.damage = damage
	bullet_instance.kb = kb
	bullet_instance.target = get_global_mouse_position()
	get_parent().get_parent().add_child(bullet_instance)
	
	durability -= 1
		
	get_parent().durability_changed(durability)
	
	if durability <= 0:
		queue_free()

func secondary():
	pass

func flip(dir):
	pass
		
