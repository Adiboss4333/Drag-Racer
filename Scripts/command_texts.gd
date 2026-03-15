extends Control


@onready var gear_shift_texts_pl_1: Label = $GearShiftTextsPl1
@onready var gear_shift_texts_pl_2: Label = $GearShiftTextsPl2
@onready var count_down_text: Label = $CountDownText

# GearShiftTexts
func get_gear_shift_pl1_text_node():
	return gear_shift_texts_pl_1
func get_gear_shift_pl2_text_node():
	return gear_shift_texts_pl_2

func set_gear_shift_pl1_text(text: String):
	gear_shift_texts_pl_1.text = text
func set_gear_shift_pl2_text(text: String):
	gear_shift_texts_pl_2.text = text
	
# CountDownText
func get_count_down_text_node():
	return count_down_text
	

func set_count_down_text(text: String):
	count_down_text.text = text
