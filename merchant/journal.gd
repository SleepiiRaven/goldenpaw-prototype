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
	var merchant
	if Global.is_multiplayer:
		merchant = get_tree().get_root().get_node("Main/Merchant")
	else:
		merchant = get_tree().get_root().get_node("Merchant")
	
	var text : String = check + "'s Likes:\n- "
	for like in merchant.likes[check]:
		text += merchant.translation[like] + ", "
	text = text.substr(0, text.length() - 2)
	text += "\n" + check + "'s Dislike(s):\n- "
	for dislike in merchant.dislikes[check]:
		text += merchant.translation[dislike] + ", "
	text = text.substr(0, text.length() - 2)
		
	$ColorRect/Label.text = text
