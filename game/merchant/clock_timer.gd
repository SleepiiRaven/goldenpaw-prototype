extends Timer


var day_time = 300
var night_time = 20
var day = true

var time = day_time
func _on_clock_timer_timeout() -> void:
	time -= 1
		
	if time <= 0:
		var root = get_tree().get_root()
		var merch_name = "Main/Merchant"
		#var merch_name = "Merchant"
		var body_name = "Main/Bodyguard"
		#var body_name = "Bodyguard"
		var merchant = root.has_node(merch_name)
		var bodyguard = root.has_node(body_name)
		
		if merchant:
			if day:
				root.get_node(merch_name).day_over()
				time = night_time
			else:
				root.get_node(merch_name).night_over()
				time = day_time
		elif bodyguard:
			if day:
				root.get_node(body_name).day_over()
				time = night_time
			else:
				root.get_node(body_name).night_over()
				time = day_time
		day = !day
	
	var minute = floor(time / 60)
	var second = time % 60
	
	$Clock.text = str(minute) + ":"
	if second >= 10:
		$Clock.text += str(second)
	else:
		$Clock.text += "0" + str(second)
