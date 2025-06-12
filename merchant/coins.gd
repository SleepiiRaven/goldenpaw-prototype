extends Control

@onready var holder = preload("res://merchant/holder.tscn")

var item = "coins"
var amount : int = 0
var item_hover = false

func _on_item_mouse_entered() -> void:	
	if !GDSync.is_gdsync_owner(self): return
	
	item_hover = true
	$Item.modulate = Color.RED

func _on_item_mouse_exited() -> void:
	if !GDSync.is_gdsync_owner(self): return
	item_hover = false
	$Item.modulate = Color.WHITE

func _on_item_gui_input(event: InputEvent) -> void:
	if !GDSync.is_gdsync_owner(self): return
	if (event is InputEventMouseButton):
		if event.button_mask == 1 and item_hover:
			var holder_instance = holder.instantiate()
			holder_instance.item = $Item.duplicate()
			holder_instance.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder_instance.offset = event.position
			if Global.is_multiplayer:
				get_tree().get_root().get_node("Main/Merchant").add_child(holder_instance)
			else:
				get_tree().get_root().get_node("Merchant").add_child(holder_instance)
			Global.holder_instance = holder_instance
			Global.curr_item = self
			$Item.hide()

func change_size(new_size):
	amount = new_size
	$Item/Amount.text = str(amount)

func _ready():
	$Item.load_texture(item)
	$Item/Amount.text = str(amount)
