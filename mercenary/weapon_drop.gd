extends Area2D

var weapon_types = {
	"staff": preload("res://mercenary/staff.tscn"),
	"sword": preload("res://mercenary/sword.tscn")
}
@export var weapon_type : PackedScene

func _ready():
	add_child(weapon_type.instantiate())
 
