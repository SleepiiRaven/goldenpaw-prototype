extends Node2D

var items = {
	"potato": preload("res://game/bodyguard/items/potato.tscn")
}

func claim_item(item):
	if items.get(item) != null:
		var instance = items.get(item).instantiate()
		instance.global_position = $ItemSpawnLoc.global_position
		add_child(instance)
