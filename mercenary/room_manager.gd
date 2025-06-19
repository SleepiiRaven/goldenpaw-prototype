extends Node2D

const RADIUS = 6
const ROOM_SIZE = Vector2i(1024, 1024)

const ROOM_TYPES = {
	"green": [
		preload("res://mercenary/rooms/template.tscn")
	],
	"red": [
		preload("res://mercenary/rooms/template.tscn")
	],
	"blue": [
		preload("res://mercenary/rooms/template.tscn")
	],
	"yellow": [
		preload("res://mercenary/rooms/template.tscn")
	],
	
	#"green": [
		#preload("res://mercenary/rooms/green1.tscn"),
		#preload("res://mercenary/rooms/green2.tscn")
	#],
	#"red": [
		#preload("res://mercenary/rooms/red1.tscn"),
		#preload("res://mercenary/rooms/red2.tscn")
	#],
	#"blue": [
		#preload("res://mercenary/rooms/blue1.tscn"),
		#preload("res://mercenary/rooms/blue2.tscn")
	#],
	#"yellow": [
		#preload("res://mercenary/rooms/yellow1.tscn"),
		#preload("res://mercenary/rooms/yellow2.tscn")
	#]
}

var loaded_rooms = {}
var saved_rooms = {}
var x : int = 0
var y : int = 0
var current_room

func _ready():
	current_room = load_room_at(Vector2i.ZERO)
	load_adjacent_rooms(Vector2i.ZERO)

func next_room(room: Node2D) -> void:
	
	var previous_room = current_room
	
	var dir_x = clamp(previous_room.global_position.direction_to(room.global_position).x, -1, 1)
	var dir_y = clamp(previous_room.global_position.direction_to(room.global_position).y, -1, 1)
	
	x += dir_x
	y += dir_y
	
	current_room = room
	unload_distant_rooms(Vector2i(x, y))
	load_adjacent_rooms(Vector2i(x, y))

func can_move_to(_x, _y) -> bool:
	#var val = abs(_x) + abs(_y) <= RADIUS
	return true

func load_room_at(coord) -> Node2D:
	if loaded_rooms.get(coord) != null:
		return loaded_rooms.get(coord)

	var scene = get_room_for_coords(coord)
	if scene == null:
		print("No room scene found for", coord)
		return null

	var room_instance = scene.instantiate()
	room_instance.position = coord * ROOM_SIZE
	call_deferred("add_child", room_instance)
	loaded_rooms.set(coord, room_instance)
	
	var label = Label.new()
	label.text = str(coord)
	room_instance.add_child(label)
	
	room_instance.coords = coord
	
	return room_instance

func unload_room_at(coord):	
	
	if loaded_rooms.get(coord) == null:
		return
	
	loaded_rooms.get(coord).queue_free()
	loaded_rooms.erase(coord)

func load_adjacent_rooms(coord):
	if can_move_to(coord.x, coord.y):
		load_room_at(coord)
	
	for offset in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var new_coord = coord + offset
		if can_move_to(new_coord.x, new_coord.y):
			load_room_at(new_coord)

func unload_distant_rooms(coord):
	var saving_rooms = []
	
	for offset in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN, Vector2i.ZERO, Vector2i(1, 1), Vector2i(-1, 1),
		Vector2i(-1, -1), Vector2i(1, -1)]:
		var new_coord = coord + offset
		saving_rooms.append(new_coord)
	
	for room in get_children():
		if !("coords" in room):
			continue
		
		if !saving_rooms.has(room.coords):
			unload_room_at(room.coords)


func get_room_for_coords(coord: Vector2i) -> PackedScene:
	if saved_rooms.has(coord):
		return saved_rooms.get(coord)
	
	if coord == Vector2i.ZERO:
		return preload("res://mercenary/rooms/template.tscn")
	
	var room_pool = []
	
	if coord.x > 0:
		room_pool.append_array(ROOM_TYPES["green"])
	
	if coord.x < 0:
		room_pool.append_array(ROOM_TYPES["red"])
	
	if coord.y > 0:
		room_pool.append_array(ROOM_TYPES["blue"])
	
	if coord.y < 0:
		room_pool.append_array(ROOM_TYPES["yellow"])
		
	if room_pool.is_empty():
		return null
	
	var room = room_pool.pick_random()
	saved_rooms.set(coord, room)

	return room
