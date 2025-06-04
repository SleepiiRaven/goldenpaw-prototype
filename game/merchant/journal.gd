extends VBoxContainer


func _on_huntington_pressed() -> void:
	display("Huntington")


func _on_jetterson_pressed() -> void:
	display("Jetterson")


func _on_dumbson_pressed() -> void:
	display("Dumbson")


func _on_wizard_pressed() -> void:
	display("Wizard")


func _on_rogue_pressed() -> void:
	display("Rogue")


func _on_hunter_pressed() -> void:
	display("Hunter")


func _on_cleric_pressed() -> void:
	display("Cleric")


func display(check):
	var text = check + "'s Likes:\n- "
	for like in get_tree().get_root().get_node("Main/Merchant").likes[check]:
		text += get_tree().get_root().get_node("Main/Merchant").translation[like] + ", "
	text += "\n" + check + "'s Dislike(s):\n- "
	for dislike in get_tree().get_root().get_node("Main/Merchant").dislikes[check]:
		text += get_tree().get_root().get_node("Main/Merchant").translation[dislike] + ", "
		
	$ColorRect/Label.text = text
