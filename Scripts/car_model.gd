extends Node2D
@onready var body: Sprite2D = $Body
@onready var front_wheel: Sprite2D = $FrontWheel
@onready var back_wheel: Sprite2D = $BackWheel

var wheel_spin = 0.0
var fake_multiplier = 0.25


func apply_cartooncar_settings():
	body.position = Vector2(0,0)
	body.scale = Vector2(1,1)
	front_wheel.position = Vector2(143,133)
	front_wheel.scale = Vector2(1,1)
	back_wheel.position = Vector2(-136,133)
	back_wheel.scale = Vector2(1,1)
func apply_DodgeRamRebelTRX_settings():
	body.position = Vector2(0,0)
	body.scale = Vector2(1,1)
	front_wheel.position = Vector2(220,83)
	front_wheel.scale = Vector2(1,1)
	back_wheel.position = Vector2(-226,93)
	back_wheel.scale = Vector2(1,1)
func apply_mini_settings():
	body.position = Vector2(0,0)
	body.scale = Vector2(1,1)
	front_wheel.position = Vector2(181,82)
	front_wheel.scale = Vector2(1,1)
	back_wheel.position = Vector2(-192,77)
	back_wheel.scale = Vector2(1,1)
func apply_mustangGT_settings():
	body.position = Vector2(0,0)
	body.scale = Vector2(0.278,0.326)
	front_wheel.position = Vector2(210,69)
	front_wheel.scale = Vector2(0.272,0.3)
	back_wheel.position = Vector2(-184,65)
	back_wheel.scale = Vector2(0.272,0.3)
func update_wheel_rotation(linear_speed, delta):

	var target_spin = linear_speed * fake_multiplier

	wheel_spin = lerp(wheel_spin, target_spin, 6 * delta)

	front_wheel.rotation += wheel_spin * delta
	back_wheel.rotation += wheel_spin * delta
	
func update_car_body_texture(texture):
	body.texture = texture
func update_car_wheels_texture(texture):
	front_wheel.texture = texture
	back_wheel.texture = texture
