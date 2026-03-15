extends Control

var game_scene = preload("res://Scenes/game.tscn")
var main_menu_scene = preload("res://Scenes/main_menu.tscn")

@onready var car: TextureRect = $MarginContainer/VBoxContainer/HBoxContainer/Player1Holder/HBoxContainer/Car
@onready var car_2: TextureRect = $MarginContainer/VBoxContainer/HBoxContainer/Player2Holder/HBoxContainer/Car2

var car_textures = [preload("res://Images/Cars/CartoonCar/car.png"),
preload("res://Images/Cars/DodgeRamRebelTRX/car-full.png"),
preload("res://Images/Cars/mini/mini-full.png"),
preload("res://Images/Cars/mustangGt/mustang-full.png")]

#CartoonCar,TRX,mini,mustangGT
#Order is must!

var current_car1_texture
var current_car2_texture

var car1_index = 0
var car2_index = 1

func _ready() -> void:
	car.texture = car_textures[car1_index]
	current_car1_texture = car.texture
	car_2.texture = car_textures[car2_index]
	current_car2_texture = car_2.texture

func clamp_autoloop(val: int, min: int, max: int):
	var final_val = val
	if val < min:
		final_val = max
	elif val > max:
		final_val = min
	return final_val

func _on_p_2_left_pressed() -> void:
	car2_index = clamp_autoloop(car2_index-1,0,len(car_textures)-1)
	if car2_index == car1_index:
		car2_index = clamp_autoloop(car2_index-1,0,len(car_textures)-1)
	car_2.texture = car_textures[car2_index]
	current_car2_texture = car_2.texture


func _on_p_2_right_pressed() -> void:
	car2_index = clamp_autoloop(car2_index+1,0,len(car_textures)-1)
	if car2_index == car1_index:
		car2_index = clamp_autoloop(car2_index+1,0,len(car_textures)-1)
	car_2.texture = car_textures[car2_index]
	current_car2_texture = car_2.texture


func _on_p_1_left_pressed() -> void:
	car1_index = clamp_autoloop(car1_index-1,0,len(car_textures)-1)
	if car1_index == car2_index:
		car1_index = clamp_autoloop(car1_index-1,0,len(car_textures)-1)
	car.texture = car_textures[car1_index]
	current_car1_texture = car.texture


func _on_p_1_right_pressed() -> void:
	car1_index = clamp_autoloop(car1_index+1,0,len(car_textures)-1)
	if car1_index == car2_index:
		car1_index = clamp_autoloop(car1_index+1,0,len(car_textures)-1)
	car.texture = car_textures[car1_index]
	current_car1_texture = car.texture


func _on_start_pressed() -> void:
	GLOBAL.current_player_1_texture_index = car1_index
	GLOBAL.current_player_2_texture_index = car2_index
	get_tree().change_scene_to_packed(game_scene)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
