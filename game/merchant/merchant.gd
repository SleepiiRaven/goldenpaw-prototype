extends Node2D

@onready var item_scn = preload("res://game/merchant/draggable_item.tscn")
@onready var coins_scn = preload("res://game/merchant/coins.tscn")

var items = [
	"blue_gem",
	"red_gem",
	"yellow_gem",
	"purple_gem",
	"staff",
	"sword",
	"blue_potion",
	"red_potion",
	"yellow_potion",
	"purple_potion"
]

var first_names = [ # first name, last name, class, stock, image (NOT RN THO)
	"Jess",
	"Amanda",
	"Adam",
	"Elise",
	"Alice",
	"Eleanor",
	"Manny",
	"Jeffrey",
	"Penny",
]

var last_names = [
	"Huntington",
	"Jetterson",
	"Dumbson"
]

var classes = [
	"Rogue",
	"Wizard",
	"Hunter",
	"Cleric"
]

var likes = {
	"Huntington": ["sword", "yellow_gem", "blue_gem"],
	"Jetterson": ["staff", "red_gem", "blue_gem"],
	"Dumbson": ["yellow_gem", "red_gem", "blue_gem"],
	"Wizard": ["staff", "yellow_gem", "blue_potion"],
	"Rogue": ["blue_gem", "purple_gem", "yellow_potion"],
	"Hunter": ["sword", "purple_potion", "red_potion"],
	"Cleric": ["staff", "red_potion", "blue_gem"]
}

var dislikes = {
	"Huntington": ["staff"],
	"Jetterson": ["blue_potion"],
	"Dumbson": ["yellow_potion"],
	"Wizard": ["sword"],
	"Rogue": ["red_potion"],
	"Hunter": ["yellow_gem"],
	"Cleric": ["purple_potion"]
}

var translation = {
	"sword": "Sword",
	"staff": "Staff",
	"red_gem": "Red Gem",
	"blue_gem": "Blue Gem",
	"yellow_gem": "Yellow Gem",
	"purple_gem": "Purple Gem",
	"blue_potion": "Blue Potion",
	"red_potion": "Red Potion",
	"yellow_potion": "Yellow Potion",
	"purple_potion": "Purple Potion"
}

var sendable = [
	"sword",
	"staff"
]

var favored_to_sell
var favored_to_buy

var curr_customer = []

var next = []

func value(item) -> float:
	var item_name = item.item
	
	var last_name = curr_customer[1]
	var name_class = curr_customer[2]
	
	var price
	if (item_name != "coins"):
		price = 100
	else:
		price = item.amount
	
	if (likes[last_name].has(item_name)):
		price *= 1.5
	if (likes[name_class].has(item_name)):
		price *= 1.5
	#if (favored_to_buy == item_name):
		#price *= 1.5
	if (dislikes[last_name].has(item_name)):
		price *= 0.5
	if (dislikes[name_class].has(item_name)):
		price *= 0.5
	#if (favored_to_sell == item_name):
		#price *= 0.5
	return price

func _ready() -> void:
	next = [first_names.pick_random(), last_names.pick_random(), classes.pick_random()]
	
	for i in range(0, 3):
		var item = items.pick_random()
		var item_instance = item_scn.instantiate()
		item_instance.item = item
		%Inventory.add_child(item_instance)
	
	next_customer()

func next_customer() -> void:
	for child in %Inventory.get_children():
		child.get_node("Item/Shiny").hide()
	
	curr_customer = next
	var customer = curr_customer
	next = [first_names.pick_random(), last_names.pick_random(), classes.pick_random()]
	
	%Customer/Name.text = customer[0] + " " + customer[1]
	%Customer/Class.text = customer[2]
	%Customer/Next.text = "Next: " + next[0] + " " + next[1] + ", " + next[2]
	# %Customer/Portrait.texture = customer[4]
	for i in range(0, randi_range(2, 3)):
		var item = items.pick_random()
		var item_instance = item_scn.instantiate()
		item_instance.item = item
		%Stock.add_child(item_instance)
	
	var coins_instance = coins_scn.instantiate()
	coins_instance.amount = 100
	%Stock.add_child(coins_instance)
	
	#if %Stock.get_child_count() >= 1:
		#favored_to_sell = %Stock.get_children().pick_random().item
	#if %Inventory.get_child_count() >= 1:
		#favored_to_buy = %Inventory.get_children().pick_random().item
	#
	#for child in %Stock.get_children():
		#if child.item == favored_to_sell:
			#child.get_node("Item/Shiny").show()
	#
	#for child in %Inventory.get_children():
		#if child.item == favored_to_buy:
			#child.get_node("Item/Shiny").show()


func claim_item(item):
	var item_instance = item_scn.instantiate()
	item_instance.item = item
	if item == favored_to_buy:
		item_instance.get_node("Item/Shiny").show()
	
	%Inbox.add_child(item_instance)


func _on_send_button_pressed() -> void:
	for child in %Send.get_children():
		if sendable.has(child.item):
			get_tree().get_root().get_node("Main").send_item_to_bodyguard(child.item)
			child.queue_free()

func _on_slider_value_changed(amount: float) -> void:
	%CoinSelection/Amount.text = str(int(amount)) + "/" + str(int(%CoinSelection/Slider.max_value))


func _on_confirm_trade_pressed() -> void:
	var offer_value = get_value_items_in_container(%Offer)
	var request_value = get_value_items_in_container(%Request)
	
	if (request_value <= offer_value):
		trade()
	else:
		%PatienceBar.value -= (request_value - offer_value) / 3
		
		if (%PatienceBar.value < 1):
			%PatienceBar.value = 100
			$Background/GUI/TopRow/TradingHolder/Trading/ConfirmTrade.disabled = true
			for child in %Stock.get_children():
				child.queue_free()
			for child in %Offer.get_children():
				if child.is_in_group("coins"):
					%Inventory.add_coins(child.amount)
					child.queue_free()
				else:
					child.reparent(%Inventory)
			for child in %Request.get_children():
				child.queue_free()
			next_customer()
		else:
			counteroffer()

func counteroffer():
	$Background/GUI/TopRow/TradingHolder/Trading/ConfirmTrade.disabled = true
	var request = %Request
	
	var offer_value = get_value_items_in_container(%Offer)
	var request_value = get_value_items_in_container(request)
	
	for child in request.get_children():
		if child.is_in_group("coins"):
			remove_coins(child)
			break
	
	if (request_value > offer_value):
		%PatienceBar/Timer.start()
		

func remove_coins(child):
	var amount_remove = randi_range(1, child.amount)
	child.change_size(child.amount - amount_remove)
	if (child.amount == 0):
		child.queue_free()
	add_coins(amount_remove, %Stock)

func trade():
	%PatienceBar.value = 100
	
	for child in %Stock.get_children():
		child.queue_free()
	for child in %Offer.get_children():
		child.queue_free()
	for child in %Request.get_children():
		if child.is_in_group("coins"):
			%Inventory.add_coins(child.amount)
			child.queue_free()
		else:
			child.reparent(%Inventory)
	next_customer()

func get_value_items_in_container(container : GridContainer) -> int:
	var total_value = 0
	
	for item in container.get_children():
		total_value += value(item)
	
	return total_value
	
func add_coins(value, scene):
	var coin
	for child in scene.get_children():
		if child.is_in_group("coins"):
			coin = child
			break
	
	if coin == null:
		var new_coins = coins_scn.instantiate()
		new_coins.amount = value
		scene.add_child(new_coins)
	else:
		coin.change_size(coin.amount + value)
		
func _on_timer_timeout() -> void: # counteroffer timer
	var request = %Request
	
	var offer_value = get_value_items_in_container(%Offer)
	var request_value = get_value_items_in_container(request)
	
	var item = request.get_children().pick_random()
	if item.is_in_group("coins"):
		remove_coins(item)
	else:
		item.reparent(%Stock)
		
	request_value = get_value_items_in_container(request)
	
	if (request_value > offer_value):
		%PatienceBar/Timer.start()
	else:
		$Background/GUI/TopRow/TradingHolder/Trading/ConfirmTrade.disabled = false

func day_over():
	%PatienceBar.value = 100
	$Background/GUI/TopRow/TradingHolder/Trading/ConfirmTrade.disabled = true
	for child in %Stock.get_children():
		child.queue_free()
	for child in %Offer.get_children():
		if child.is_in_group("coins"):
			%Inventory.add_coins(child.amount)
			child.queue_free()
		else:
			child.reparent(%Inventory)
	for child in %Request.get_children():
		child.queue_free()

func night_over():
	$Background/GUI/TopRow/TradingHolder/Trading/ConfirmTrade.disabled = false
	next_customer()
