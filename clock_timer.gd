extends Control


var day_time = 300
var night_time = 20
var day = true

var time = day_time

func _on_clock_timer_timeout() -> void:
	time -= 1
		
	if time <= 0:
		var root = get_tree().get_root()
		
		var owned
		if Global.is_multiplayer:
			var merchant = root.get_node("Main/Merchant")
			var mercenary = root.get_node("Main/Mercenary")
		
			if GDSync.is_gdsync_owner(merchant):
				owned = merchant
			elif GDSync.is_gdsync_owner(mercenary):
				owned = mercenary
		else:
			if root.has_node("Merchant"):
				owned = root.get_node("Merchant")
			elif root.has_node("Mercenary"):
				owned = root.get_node("Mercenary")
			else:
				push_error("At clock_timer:30, there is no root node :(")
		
		
		if day:
			owned.day_over()
			time = night_time
		else:
			owned.night_over()
			time = day_time
		day = !day
	
	var minute = floor(time / 60)
	var second = time % 60
	
	$Clock.text = str(minute) + ":"
	if second >= 10:
		$Clock.text += str(second)
	else:
		$Clock.text += "0" + str(second)
