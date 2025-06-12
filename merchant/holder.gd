extends Control

var offset = Vector2.ZERO

@onready var item : Node

func _ready() -> void:
	add_child(item)

func _process(_delta):
	if !GDSync.is_gdsync_owner(self): return
	self.global_position = get_global_mouse_position() - offset
