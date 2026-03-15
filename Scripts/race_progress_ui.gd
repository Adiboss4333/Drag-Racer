extends Control

@onready var race_track: TextureRect = $RaceTrack
@onready var player_1: TextureRect = $Player1
@onready var player_2: TextureRect = $Player2
@onready var result: Label = $Result

func _ready() -> void:
	result.visible = false

func set_result_label_text(text: String):
	result.text = text
func set_result_visible(cond: bool):
	result.visible = cond

func update_progress(p1_distance, p2_distance):

	var p1_progress = clamp(p1_distance / GLOBAL.race_distance, 0, 1)
	var p2_progress = clamp(p2_distance / GLOBAL.race_distance, 0, 1)

	var track_width = race_track.size.x

	player_1.position.x = p1_progress * track_width
	player_2.position.x = p2_progress * track_width
