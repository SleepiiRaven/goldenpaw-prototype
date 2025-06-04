extends GridContainer

@onready var coins_scn = preload("res://game/merchant/coins.tscn")

@export var can_move_to : Array[Node] = [
	
]

func add_coins(value):
	var coin
	for child in get_children():
		if child.is_in_group("coins"):
			coin = child
			break
	
	if coin == null:
		var new_coins = coins_scn.instantiate()
		new_coins.amount = value
		add_child(new_coins)
	else:
		coin.change_size(coin.amount + value)

func coins_chosen():
	%CoinSelection/CoinsChosen.disconnect("pressed", coins_chosen)
	
	var value = %CoinSelection/Slider.value
	
	if (value <= 0):
		%GreyOut.hide()
		%GreyOut/CoinSelectionBG.hide()
		return
	
	Global.curr_item.get_parent()._remove_coins(value)
	
	_add_coins(value)
	
	
	Global.curr_item.get_node("Item").show()	
	
	if value == Global.curr_item.amount:
		Global.curr_item.queue_free()
	else:
		Global.curr_item.change_size(Global.curr_item.amount - value)
	
	add_coins(value)
		
	%GreyOut.hide()
	%GreyOut/CoinSelectionBG.hide()
	%CoinSelection/Slider.value = 0

func _physics_process(_delta: float) -> void:
	if !GDSync.is_gdsync_owner(self): return
	if Global.holder_instance != null and Global.curr_item != null:
	
		var can_move_here = Global.curr_item.get_parent().can_move_to.has(self)
		if can_move_here:
			get_parent().color = Color("d68163")
		if !Input.is_action_pressed("click"):
			
			if Global.curr_item.is_in_group("coins"):
				if get_rect().has_point(get_local_mouse_position()) and Global.curr_item.get_parent() != self and can_move_here:
					%GreyOut.show()
					%GreyOut/CoinSelectionBG.show()
					%CoinSelection/Amount.text = "0/" + str(Global.curr_item.amount)
					%CoinSelection/Slider.max_value = Global.curr_item.amount
					%CoinSelection/CoinsChosen.connect("pressed", coins_chosen)
				else:
					Global.curr_item.get_node("Item/ColorRect").modulate = Color.RED
					Global.curr_item.get_node("Item").show()
					Global.holder_instance.queue_free()
			else:
				if get_rect().has_point(get_local_mouse_position()) and Global.curr_item.get_parent() != self and can_move_here:
					Global.curr_item.get_parent()._remove_item(Global.curr_item.item)
					Global.curr_item.reparent(self)
						
					_add_item(Global.curr_item.item)
				
				Global.curr_item.get_node("Item/ColorRect").modulate = Color.RED
				Global.curr_item.get_node("Item").show()
				Global.holder_instance.queue_free()
	else:
		get_parent().color = Color("944e36")

func _add_coins(_amount):
	pass

func _add_item(_item):
	pass
	
func _remove_coins(_amount):
	pass

func _remove_item(_item):
	pass
