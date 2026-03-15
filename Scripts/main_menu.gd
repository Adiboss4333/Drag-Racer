extends Control

var game_menu_scene = preload("res://Scenes/game_menu.tscn")
func _on_start_pressed() -> void:
	get_tree().change_scene_to_packed(game_menu_scene)


func _on_quit_pressed() -> void:
	get_tree().quit(0)
