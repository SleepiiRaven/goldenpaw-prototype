extends Node2D

var damage = 1
var kb = 1000
var durability = 50
var impact_time = 0.1

func _process(delta):
	if Input.is_action_pressed("click") and !$StaffLaser.visible:
		$StaffLaser.show()
		_on_timer_timeout()
	elif !Input.is_action_pressed("click"):
		$StaffLaser.rot = get_local_mouse_position().angle()
		$StaffLaser.hide()
		$Timer.stop()

func _on_timer_timeout() -> void:
	$Timer.start()
	$StaffLaser.attack = true
	print("wow")
	durability -= 1
	
	get_parent().durability_changed(durability)
	
	if durability <= 0:
		queue_free()

func primary():
	pass

func secondary():
	pass

func flip(dir):
	pass

func hit():
	pass
