extends Area2D

var weapon_types = {
	"staff": preload("res://game/bodyguard/staff.tscn"),
	"sword": preload("res://game/bodyguard/sword.tscn")
}
@export var weapon_type : PackedScene

func _ready():
	add_child(weapon_type.instantiate())
 
