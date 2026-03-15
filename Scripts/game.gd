extends Node2D
@onready var car: CharacterBody2D = $Car
@onready var car_2: CharacterBody2D = $Car2
@onready var race_progress_ui: Control = $DistanceCovered/RaceProgressUI
@onready var camera_2d: Camera2D = $Camera2D
@onready var track: Node2D = $Track

#CartoonCar,TRX,mini,mustangGT
#Order is must else array index gets fucked up!

var car_body_textures = [preload("res://Images/Cars/CartoonCar/car-body.png"),
preload("res://Images/Cars/DodgeRamRebelTRX/car-body.png"),
preload("res://Images/Cars/mini/mini-topless.png"),
preload("res://Images/Cars/mustangGt/body.png")]

var car_wheels_textures = [preload("res://Images/Cars/CartoonCar/tire.png"),
preload("res://Images/Cars/DodgeRamRebelTRX/car-wheel.png"),
preload("res://Images/Cars/mini/wheel.png"),
preload("res://Images/Cars/mustangGt/tire front.png")]

func _ready() -> void:
	car.car_model.update_car_body_texture(car_body_textures[GLOBAL.current_player_1_texture_index])
	car.car_model.update_car_wheels_texture(car_wheels_textures[GLOBAL.current_player_1_texture_index])
	car_2.car_model.update_car_body_texture(car_body_textures[GLOBAL.current_player_2_texture_index])
	car_2.car_model.update_car_wheels_texture(car_wheels_textures[GLOBAL.current_player_2_texture_index])
	apply_correct_car_model_settings()
	
func _physics_process(delta):
	if GLOBAL.race_finished:
		# reset_variables
		await get_tree().create_timer(10).timeout
		GLOBAL.winner = 0
		GLOBAL.game_started = false
		GLOBAL.race_finished = false
		get_tree().change_scene_to_file("res://Scenes/game_menu.tscn")
		return
	
	print(int(car.speed))
	print(int(car_2.speed))
	if round(car.distance_travelled) == round(car_2.distance_travelled) and car_2.distance_travelled >= GLOBAL.race_distance and car.distance_travelled >= GLOBAL.race_distance:
		GLOBAL.race_finished = true
		print("Draw")
		GLOBAL.winner = -1
		race_progress_ui.set_result_label_text("It was a Draw")
		race_progress_ui.set_result_visible(true)
	elif car.distance_travelled >= GLOBAL.race_distance:
		GLOBAL.race_finished = true
		print("Player 1 Won")
		GLOBAL.winner = 1
		race_progress_ui.set_result_label_text("Player 1 Won!")
		race_progress_ui.set_result_visible(true)
	elif car_2.distance_travelled >= GLOBAL.race_distance:
		GLOBAL.race_finished = true
		print("Player 2 Won")
		GLOBAL.winner = 2
		race_progress_ui.set_result_label_text("Player 2 Won!")
		race_progress_ui.set_result_visible(true)
	race_progress_ui.update_progress(
		car.distance_travelled,
		car_2.distance_travelled
	)
	camera_2d.global_position.x = min(car.global_position.x, car_2.global_position.x) + 350
func apply_correct_car_model_settings():
	#CartoonCar,TRX,mini,mustangGT
	match(GLOBAL.current_player_1_texture_index):
		0:
			car.car_model.apply_cartooncar_settings()
		1:
			car.car_model.apply_DodgeRamRebelTRX_settings()
		2:
			car.car_model.apply_mini_settings()
		_:
			car.car_model.apply_mustangGT_settings()
	match(GLOBAL.current_player_2_texture_index):
		0:
			car_2.car_model.apply_cartooncar_settings()
		1:
			car_2.car_model.apply_DodgeRamRebelTRX_settings()
		2:
			car_2.car_model.apply_mini_settings()
		_:
			car_2.car_model.apply_mustangGT_settings()
func _on_timer_timeout() -> void:
	GLOBAL.game_started = true
