extends Area2D

var weight = 1
var durability = 40
var bullet = preload("res://game/bodyguard/player_bullet.tscn")
var holding = false

func hold():
	holding = true

func _physics_process(delta: float) -> void:
	if !GDSync.is_gdsync_owner(self):
		return
	
	if Input.is_action_just_pressed("click") and holding:
		if !$BulletTimer.is_stopped():
			return
		
		var bullet_instance = bullet.instantiate()
		bullet_instance.global_position = $BulletEmitter.global_position
		bullet_instance.rotation = get_parent().rotation
		get_parent().get_parent().get_parent().add_child(bullet_instance)
		$BulletTimer.start()
		
		durability -= 1
		if durability == 0:
			queue_free()
