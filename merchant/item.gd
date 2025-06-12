extends Control

func load_texture(item):
	$TextureRect.texture = load("res://assets/" + item + ".png")
