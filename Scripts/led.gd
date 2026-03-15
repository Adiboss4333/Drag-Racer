extends Control

@onready var base: TextureRect = $Base

@export var red_base_texture: Texture2D = preload("res://Textures/LEDs/red_led.tres")

@export var green_base_texture: Texture2D = preload("res://Textures/LEDs/green_led.tres")

@export var orange_base_texture: Texture2D = preload("res://Textures/LEDs/orange_led.tres")

func green():
	base.texture = green_base_texture
func orange():
	base.texture = orange_base_texture
func red():
	base.texture = red_base_texture
func is_on():
	return base.texture
func clear():
	base.texture = null
