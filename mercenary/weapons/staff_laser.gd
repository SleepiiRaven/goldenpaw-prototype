extends Node2D

var sender : CollisionObject2D

var bounces = 0
var rot_speed = 2
var attack = false

var rot := 0.0

const MAX_LENGTH := 2000 # max length 

@onready var line : Line2D = $Line2D
@onready var laser : RayCast2D = $Laser
var max_cast_to # vector that updates based on rotation

var lasers := []

func _ready():
	sender = get_parent().get_parent()
	
	lasers.append(laser)
	for i in range(bounces):
		var raycast = laser.duplicate()
		raycast.enabled = false
		raycast.add_exception(sender)
		add_child(raycast)
		lasers.append(raycast)
	
	max_cast_to = Vector2(MAX_LENGTH, 0).rotated(rot)
	laser.add_exception(sender)
	laser.target_position = max_cast_to
	line.set_as_top_level(true)
	

func _process(delta):
	$End.emitting = true
	rot = lerp_angle(rot, get_local_mouse_position().angle(), delta * rot_speed)
	
	line.clear_points()
	line.add_point(global_position)
	
	max_cast_to = Vector2(MAX_LENGTH, 0).rotated(rot)
	
	var idx = -1
	
	print(lasers)
	for raycast in lasers:
		print("wow")
		if attack:
			if raycast.get_collider():
				var possible_enemy = raycast.get_collider()
				if possible_enemy.has_method("_on_hurt_box_body_entered"):
					print("hit")
					possible_enemy._on_hurt_box_body_entered(get_parent())
			attack = false
		
		idx += 1
		var raycastcollision = raycast.get_collision_point()
		
		raycast.target_position = max_cast_to
		if raycast.is_colliding():
			line.add_point(raycastcollision)
			
			max_cast_to = max_cast_to.bounce(raycast.get_collision_normal().rotated(-global_rotation))
			if idx < lasers.size()-1:
				lasers[idx+1].enabled = true
				lasers[idx+1].global_position = raycastcollision+(1*max_cast_to.normalized())
			if idx == lasers.size()-1:
				$End.global_position = raycastcollision
		else:
			line.add_point(global_position + max_cast_to)
			$End.emitting = false
			break
			
