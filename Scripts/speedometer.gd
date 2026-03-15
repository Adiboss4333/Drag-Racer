extends CanvasLayer

@onready var speedometer: TextureRect = $Control/Speedometer
@onready var speedometer_needle: TextureRect = $Control/SpeedometerNeedle
@onready var speedometer_overlay: TextureRect = $Control/SpeedometerOverlay
@onready var uph_label: RichTextLabel = $Control/UPH
@onready var speed_label: RichTextLabel = $Control/Speed
@onready var gears: RichTextLabel = $Control/Gears
@onready var leds: Node = $LEDs
@onready var red_led_1: Control = $LEDs/RED_LED1
@onready var red_led_2: Control = $LEDs/RED_LED2
@onready var orange_led_1: Control = $LEDs/ORANGE_LED1
@onready var orange_led_2: Control = $LEDs/ORANGE_LED2
@onready var green_led: Control = $LEDs/GREEN_LED


var shift_leds := []


var needle_tween: Tween

func _ready() -> void:
	for i in leds.get_children():
		shift_leds.append(i)

func _process(delta: float) -> void:
	update_speedometer_overlay()

func apply_player_settings(player: int):
	match(player):
		1:
			speedometer.global_position = Vector2(0,545)
			if speedometer_overlay:
				speedometer_overlay.position = Vector2(-4,637.0)
			speedometer_needle.global_position = Vector2(80,622)
			speed_label.global_position = Vector2(95,627)
			uph_label.global_position = Vector2(87,649)
			gears.global_position = Vector2(64,585)
			red_led_1.global_position = Vector2(105,582)
			red_led_2.global_position = Vector2(120,588)
			orange_led_1.global_position = Vector2(130,599)
			orange_led_2.global_position = Vector2(138,610)
			green_led.global_position = Vector2(144,622)

func update_gear_label(speed: int,current_gear_max_speed: int):
	var tween = get_tree().create_tween()
	if abs(current_gear_max_speed-speed) < 8:
		tween.tween_property(gears,"modulate",Color(1.0, 0.0, 0.0),0.2)
	else:
		tween.tween_property(gears,"modulate",Color(1.0, 1.0, 1.0),0.5)
		

func update_speed_label(val: int):
	var tween = get_tree().create_tween()
	tween.set_parallel(true)
	speed_label.text = str(val)
	if val < 200:
		tween.tween_property(speed_label,"modulate",Color(1.0, 1.0, 1.0),0.5)
	elif val < 300:
		tween.tween_property(speed_label,"modulate",Color(1.0, 0.2, 0.051),0.5)
	else:
		tween.tween_property(speed_label,"modulate",Color(1.0, 0.0, 0.0),0.5)

func update_gears(new_gear_val: int):
	gears.text = "G "+str(clamp(new_gear_val,1,6))


func update_speedometer_overlay():
	if speedometer_overlay:
		if GLOBAL.game_started:
			speedometer_overlay.queue_free()
		else:
			speedometer_overlay.rotation_degrees = -56 + (180 - (-56)) * GLOBAL.speedometer_overlay_position

func update_needle(speed: float, gear_limit: float):
	var speed_percent = speed / gear_limit
	speed_percent = clamp(speed_percent, 0.0, 1.0)
	var target_rotation = 263 * speed_percent
	
	speedometer_needle.rotation_degrees = target_rotation

func drop_needle_smooth(target_speed: float, gear_limit: float):
	var speed_percent = target_speed / gear_limit
	speed_percent = clamp(speed_percent, 0.0, 1.0)
	var target_rotation = 263 * speed_percent
	
	if needle_tween:
		needle_tween.kill()
	
	needle_tween = create_tween()
	needle_tween.tween_property(
		speedometer_needle,
		"rotation_degrees",
		target_rotation,
		0.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
