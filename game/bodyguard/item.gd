extends Area2D

var items = [
	"blue_gem",
	"red_gem",
	"yellow_gem",
	"purple_gem",
	#"staff",
	#"sword",
	"blue_potion",
	"red_potion",
	"yellow_potion",
	"purple_potion"
]

var item = items.pick_random()

func _ready() -> void:
	$Item.load_texture(item)
