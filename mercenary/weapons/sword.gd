extends Node2D

var damage = 1
var kb = 1000
var durability = 50
var impact_time = 0.1

func primary():
	if get_parent().get_node("AnimatedSprite2D").flip_h and not $AnimatedSprite2D.flip_h:
		flip("left")
	
	if not get_parent().get_node("AnimatedSprite2D").flip_h and $AnimatedSprite2D.flip_h:
		flip("right")
	
	if !$AnimationPlayer.is_playing():
		$AnimationPlayer.play("slash")

func secondary():
	pass

func hit():
	durability -= 1
		
	get_parent().durability_changed(durability)
	
	var mercenary
	
	if Global.is_multiplayer:
		mercenary = get_tree().get_root().get_node("Main/Mercenary")
	else:
		mercenary = get_tree().get_root().get_node("Mercenary")
	
	mercenary.impact_frames(impact_time)
	
	if durability <= 0:
		queue_free()

func flip(dir):
	if dir == "right":
		if !$AnimatedSprite2D.is_playing():
			$AnimatedSprite2D.flip_h = false
			$Area2D.scale = Vector2(1, 1)
	else:
		if !$AnimatedSprite2D.is_playing():
			$AnimatedSprite2D.flip_h = true
			$Area2D.scale = Vector2(-1, -1)
		
