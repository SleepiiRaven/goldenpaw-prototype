extends ProgressBar

var happiness = 0

func add_happiness(amount):
	happiness += amount
	if (happiness >= 0):
		modulate = Color("76f300")
		$Label.text = "+" + str(int(happiness))
	else:
		modulate = Color("ff0004")
		$Label.text = str(int(happiness))
	
	value = happiness
	
