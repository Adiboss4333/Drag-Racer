extends CharacterBody2D



@export var current_player: int = 1
var throttle: float = 0.0 # local throttle for this instance of car
var distance_travelled: float = 0

var engine_power = 50.0
var acceleration = 0
var speed = 0
var gear_ratios = [0, 3.2, 2.4, 1.8, 1.3, 1.0, 0.8]
var gear_max_speed = [0, 60, 110, 160, 210, 260, 320]
var max_gears = gear_ratios.size()-1
var current_gear = 1 # + 1
var shifting = false
var can_shift_down = true
var can_shift = true

var launch_boost_active = false
var launch_boost_multiplier = 1
var launch_boost_time = 2.5
var launch_boost_used = false
var launch_processed = false 

var led_thresholds := []

var total_time_spent_inside_speedometer_boost_overlay: float = 0.0

var can_race_start: bool = false






var current_launch: GLOBAL.Launch = GLOBAL.Launch.BAD
@onready var speedometer: CanvasLayer = $Speedometer
@onready var command_texts: Control = $TextsAndVisuals/CommandTexts
@onready var countdown_sound: AudioStreamPlayer = $TextsAndVisuals/CountdownSound

@onready var engine_idle: AudioStreamPlayer = $SoundEffects/EngineIdle
@onready var engine_rev: AudioStreamPlayer = $SoundEffects/EngineRev
@onready var engine_racing: AudioStreamPlayer = $SoundEffects/EngineRacing
@onready var gear_shift: AudioStreamPlayer = $SoundEffects/GearShift


@onready var car_model: Node2D = $CarModel

var accelerate_key: String = "accelerate_p1"
var shift_up_key: String = "shift_up_p1"

func _enter_tree() -> void:
	launch_boost_used = false

func _ready() -> void:
	apply_keybindings()
	
	command_texts.get_gear_shift_pl1_text_node().modulate.a = 0.0
	command_texts.get_gear_shift_pl2_text_node().modulate.a = 0.0
	command_texts.get_count_down_text_node().modulate.a = 0.0
	update_led_thresholds()
	call_deferred("apply_speedometer_settings")
	countdown_sound.play()
	animate_countdown_label()
	engine_idle.play()
	engine_rev.play()
	engine_racing.play()
	engine_idle.volume_db = 0
	engine_rev.volume_db = -30
	engine_racing.volume_db = -30

func apply_speedometer_settings():
	speedometer.apply_player_settings(current_player)
func apply_keybindings():
	if current_player == 1:
		accelerate_key = "accelerate_p1"
		shift_up_key = "shift_up_p1"
	else:
		accelerate_key = "accelerate_p2"
		shift_up_key = "shift_up_p2"


func _physics_process(delta):
	update_throttle(delta)
	if shifting:
		acceleration = 0
	else:
		if launch_boost_active:
			acceleration = (engine_power*launch_boost_multiplier) * throttle * gear_ratios[current_gear]
		else:
			acceleration = engine_power * throttle * gear_ratios[current_gear]

	speed += acceleration * delta
	speed -= 30.0 * delta
	speed = clamp(speed, 0, gear_max_speed[current_gear])
	velocity.x = speed
	if not GLOBAL.game_started and not GLOBAL.race_finished:
		update_speedometer_overlay(delta)
		if needle_intersects_overlay(speedometer.speedometer_needle,speedometer.speedometer_overlay):
			total_time_spent_inside_speedometer_boost_overlay+=delta*1000
			current_launch = GLOBAL.Launch.GOOD
		else:
			current_launch = GLOBAL.Launch.BAD
		launch_processed = false
	else:
		if not launch_processed:
			launch_processed = true
			if current_launch == GLOBAL.Launch.GOOD and not launch_boost_used and total_time_spent_inside_speedometer_boost_overlay > 2500:
				print("Good!")
				activate_launch_boost()
			reset_gauge()
		update_shift_leds()
		update_distance_travelled(delta)
		car_model.update_wheel_rotation(speed,delta)
		
		
	speedometer.update_speed_label(speed)
	speedometer.update_gear_label(speed,gear_max_speed[current_gear])
	if GLOBAL.game_started:
		change_gear()
		move_and_slide()

func silence_all_sound_effects():
	if engine_idle.volume_db != -80.0 or engine_rev.volume_db != -80.0 or engine_racing.volume_db != -80.0 or gear_shift.volume_db != -80.0:
		engine_idle.volume_db = lerp(engine_idle.volume_db, -80.0, 0.2)
		engine_rev.volume_db = lerp(engine_idle.volume_db, -80.0, 0.2)
		engine_racing.volume_db = lerp(engine_idle.volume_db, -80.0, 0.2)
		gear_shift.volume_db = lerp(engine_idle.volume_db, -80.0, 0.2)


func update_distance_travelled(delta: float):
	distance_travelled += speed * delta


func update_shift_leds():
	for i in range(len(speedometer.shift_leds)):
		if speed >= led_thresholds[i]:
			match i:
				0,1:
					speedometer.shift_leds[i].red()
				2,3:
					speedometer.shift_leds[i].orange()
				4:
					speedometer.shift_leds[i].green()
		else:
			speedometer.shift_leds[i].clear()
func update_led_thresholds():
	var step = gear_max_speed[current_gear] / 5
	led_thresholds = [
		step * 4,  # Red 1
		step * 4.25, # Red 2
		step * 4.5,  # Orange 1
		step * 4.8,  # Orange 2
		step * 5   # Green
	]

func reset_gauge():
	speed = 0
	speedometer.update_speed_label(speed)

func activate_launch_boost():
	launch_boost_used = true
	launch_boost_active = true
	
	await get_tree().create_timer(launch_boost_time).timeout
	
	launch_boost_active = false


func needle_intersects_overlay(needle: Control, overlay: Control) -> bool:
	var local_tip := Vector2(needle.size.x * 0.5, needle.size.y)
	var tip_global = needle.get_global_transform() * local_tip
	var tip_overlay_local = overlay.get_global_transform().affine_inverse() * tip_global
	return Rect2(Vector2.ZERO, overlay.size).has_point(tip_overlay_local)

func update_throttle(delta: float):
	var accelerating := Input.is_action_pressed(accelerate_key)
	if GLOBAL.race_finished:
		accelerating = false
	_update_engine_audio()
	_update_throttle_value(accelerating, delta)
	_update_speedometer()

func _update_engine_audio():
	engine_idle.volume_db = lerp(engine_idle.volume_db, -80.0, 0.2)
	engine_rev.volume_db = lerp(engine_rev.volume_db, -80.0, 0.2)
	engine_racing.volume_db = lerp(engine_racing.volume_db, -80.0, 0.2)
	if not GLOBAL.game_started:
		if speed == 0:
			engine_idle.volume_db = lerp(engine_idle.volume_db, 0.0, 0.6)
		else:
			# Rev only before race start
			engine_rev.volume_db = lerp(-10, 10, throttle)
			engine_rev.pitch_scale = 0.9 + throttle * 1.4
		return


	# AFTER RACE START
	
	if speed == 0:
		engine_idle.volume_db = lerp(engine_idle.volume_db, 0.0, 0.6)
		return

	
	var rpm_ratio = clamp(speed / gear_max_speed[current_gear], 0.0, 1.0)

	var shaped = pow(rpm_ratio, 0.6)
	var base_pitch = 0.7 + shaped * 1.4
	var vibration = sin(Time.get_ticks_msec() * 0.02) * 0.015

	engine_racing.pitch_scale = base_pitch + vibration
	engine_racing.volume_db = lerp(-4, 10, rpm_ratio)


func _update_staging_audio():
	var rpm_ratio = throttle
	if speed == 0:
		engine_idle.volume_db = lerp(-25, 0, rpm_ratio)
	else:
		engine_idle.volume_db = lerp(0, -25, rpm_ratio)
	if not GLOBAL.game_started:
		engine_rev.volume_db = lerp(-25, 0, rpm_ratio)
		engine_rev.pitch_scale = 0.9 + rpm_ratio * 0.4
	else:
		engine_rev.volume_db = lerp(engine_rev.volume_db,-25.0, rpm_ratio)
		
	engine_racing.volume_db = -30


func _update_racing_audio():
	if not GLOBAL.game_started:	return
	var rpm_ratio = clamp(speed / gear_max_speed[current_gear], 0.0, 1.0)
	var shaped = pow(rpm_ratio, 0.6)
	var base_pitch = 0.7 + shaped * 1.4
	var vibration = sin(Time.get_ticks_msec() * 0.02) * 0.015

	engine_racing.pitch_scale = base_pitch + vibration
	if speed == 0:
		engine_racing.volume_db = lerp(engine_racing.volume_db, -25.0, rpm_ratio)
	else:
		engine_racing.volume_db = lerp(-4, 10, rpm_ratio)


func _update_throttle_value(accelerating: bool, delta: float):
	if accelerating:
		throttle += 2.0 * delta
	else:
		throttle -= 3.0 * delta

	throttle = clamp(throttle, 0.0, 1.0)
func _update_speedometer():
	var gear_limit = gear_max_speed[current_gear]
	speedometer.update_needle(speed, gear_limit)

func update_speedometer_overlay(delta: float):
	GLOBAL.speedometer_overlay_position = clamp(
		GLOBAL.speedometer_overlay_position + (1.0/3.0) * delta,
		0.0, 1.0
	)
func change_gear():
	if Input.is_action_pressed(accelerate_key):
		if Input.is_action_just_pressed(shift_up_key):
			shift_up()
			speedometer.update_gears(current_gear)

func shift_up():
	if current_gear < max_gears and can_shift:
		gear_shift.play()
		shifting = true
		var old_ratio = gear_ratios[current_gear]
		current_gear += 1
		engine_racing.pitch_scale *= 0.65
		update_led_thresholds()
		var new_ratio = gear_ratios[current_gear]
		speed = modfiy_speed_acc_to_shift(speed,new_ratio,old_ratio)
		speedometer.drop_needle_smooth(speed, gear_max_speed[current_gear])
		can_shift = false
		await get_tree().create_timer(0.25).timeout
		shifting = false
		can_shift = true

func modfiy_speed_acc_to_shift(old_speed,new_ratio,old_ratio):
		var led_index = 0
		for i in range(len(speedometer.shift_leds)):
			if speedometer.shift_leds[i].is_on():
				led_index = i
		match led_index:
			0,1:  # red LED -> early shift
				old_speed *= 0.85 * new_ratio / old_ratio
				animate_gear_shift_label("EARLY SHIFT")
			2,3:  # orange LED -> good shift
				old_speed *= 0.80 * new_ratio / old_ratio
				animate_gear_shift_label("GOOD SHIFT")
			4:    # green LED -> perfect shift
				old_speed *= 1.0 * new_ratio / old_ratio
				animate_gear_shift_label("PERFECT SHIFT!")
		return old_speed

func animate_gear_shift_label(text_to_be_set: String):
	match(current_player):
		1:
			var tween = get_tree().create_tween()
			command_texts.set_gear_shift_pl1_text(text_to_be_set)
			tween.tween_property(command_texts.get_gear_shift_pl1_text_node(),"modulate:a",1,0.8)
			tween.tween_property(command_texts.get_gear_shift_pl1_text_node(),"modulate:a",0,0.2)
		2:
			var tween = get_tree().create_tween()
			command_texts.set_gear_shift_pl2_text(text_to_be_set)
			tween.tween_property(command_texts.get_gear_shift_pl2_text_node(),"modulate:a",1,0.8)
			tween.tween_property(command_texts.get_gear_shift_pl2_text_node(),"modulate:a",0,0.2)
	
func animate_countdown_label():
	var label = command_texts.get_count_down_text_node()
	var tween = get_tree().create_tween()
	var total_time := countdown_sound.stream.get_length()
	var step_time := total_time / 4.0
	var fade_time := 0.25
	var hold_time := step_time - (fade_time * 2.0)
	_add_countdown_step(tween, label, "3", fade_time, hold_time)
	_add_countdown_step(tween, label, "2", fade_time, hold_time)
	_add_countdown_step(tween, label, "1", fade_time, hold_time)
	_add_countdown_step(tween, label, "GO!", fade_time, hold_time)


func _add_countdown_step(tween, label, text, fade_time, hold_time):
	tween.tween_callback(func():
		label.text = text
		label.modulate.a = 0
	)

	tween.tween_property(label, "modulate:a", 1, fade_time)
	tween.tween_interval(hold_time)
	tween.tween_property(label, "modulate:a", 0, fade_time)



func _on_count_down_timer_timeout() -> void:
	can_race_start = true

# SOUNDS
func _play_idle():
	if engine_rev.playing:
		engine_rev.stop()
	if not engine_idle.playing:
		engine_idle.play()


func _play_rev():
	if engine_idle.playing:
		engine_idle.stop()
	if not engine_rev.playing:
		engine_rev.play()


func _stop_all_engine_audio():
	if engine_idle.playing:
		engine_idle.stop()
	if engine_rev.playing:
		engine_rev.stop()
