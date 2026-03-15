extends Node

#var throttle: float = 0
var race_distance = 6000
var speedometer_overlay_position: float = 0
var game_started: bool = false
var winner: int = 0
var race_finished: bool = false
var current_player_1_texture_index = 0
var current_player_2_texture_index = 1

enum Launch { GOOD = 1, BAD = 0}
