extends Camera2D

var shaking = false
var shake_max_strength = 20.0
var shake_fade = shake_max_strength * 2

var curr_shake_strength = 0

func apply_shake():
	curr_shake_strength = shake_max_strength

func _process(delta: float) -> void:
	if get_parent().process_mode == Node.PROCESS_MODE_DISABLED:
		if !shaking:
			apply_shake()
			shaking = true
		else:
			shaking = false
	
	
	if curr_shake_strength > 0:
		curr_shake_strength = lerpf(curr_shake_strength, 0, shake_fade * delta)
		
		offset = rand_offset()
	
func rand_offset() -> Vector2:
	return Vector2(randf_range(-curr_shake_strength, curr_shake_strength), randf_range(-curr_shake_strength, curr_shake_strength))
