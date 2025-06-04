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

var curr_customer = []

var next = []

func value(item) -> float:
	var last_name = curr_customer[1]
	var name_class = curr_customer[2]
	
	var price = 20
	if (likes[last_name].has(item)):
		price *= 1.5
	if (likes[name_class].has(item)):
		price *= 1.5
	if (dislikes[last_name].has(item)):
		price *= 0.5
	if (dislikes[name_class].has(item)):
		price *= 0.5
	
	return price

func _ready() -> void:
	next = [first_names.pick_random(), last_names.pick_random(), classes.pick_random()]
	
	next_customer()
	
	for i in range(0, 3):
		var item = items.pick_random()
		var item_instance = item_scn.instantiate()
		item_instance.item = item
		%Inventory.add_child(item_instance)

func next_customer() -> void:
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


func claim_item(item):
	var item_instance = item_scn.instantiate()
	item_instance.item = item
	%Inbox.add_child(item_instance)


func _on_send_button_pressed() -> void:
	for child in %Send.get_children():
		if sendable.has(child.item):
			get_tree().get_root().get_node("Main").send_item_to_bodyguard(child.item)
			child.queue_free()

func _on_slider_value_changed(amount: float) -> void:
	%CoinSelection/Amount.text = str(int(amount)) + "/" + str(int(%CoinSelection/Slider.max_value))


func _on_confirm_trade_pressed() -> void:
	if %HappinessLevel.happiness <= -1:
		return
	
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
	
	%HappinessLevel.add_happiness(-%HappinessLevel.happiness)
	
	next_customer()
