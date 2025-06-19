extends Area2D

@onready var damage = get_parent().damage
@onready var kb = get_parent().kb

func hit():
	get_parent().hit()
