extends Control


func _on_merchant_pressed() -> void:
	get_tree().change_scene_to_file("res://merchant/merchant.tscn")


func _on_mercenary_pressed() -> void:
	get_tree().change_scene_to_file("res://mercenary/mercenary.tscn")
