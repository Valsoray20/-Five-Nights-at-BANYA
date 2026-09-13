extends CanvasLayer

@export var new_game_button: Button 
@export var continue_button: Button
@export var quit_button: Button

func _ready():
	new_game_button.pressed.connect(_on_new_game_button_pressed)
	continue_button.pressed.connect(_on_continue_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	update_menu_ui()

func update_menu_ui():
	if CurentNotch.highest_night_survived > 0:
		continue_button.disabled = false
		continue_button.text = "Продолжить (Ночь " + str(CurentNotch.highest_night_survived) + ")"
	else:
		continue_button.disabled = true
		continue_button.add_theme_color_override("font color", 77777)

func _on_new_game_button_pressed():
	CurentNotch.fade_and_change_scene("res://spisok_nochey/NOTCH_1.tscn")

func _on_continue_button_pressed():
	var next_night = CurentNotch.highest_night_survived + 1
	
	if next_night == 2:
		CurentNotch.fade_and_change_scene("res://night_2.tscn")
	elif next_night == 3:
		CurentNotch.fade_and_change_scene("res://night_3.tscn")
	elif next_night == 4:
		CurentNotch.fade_and_change_scene("res://night_4.tscn")
	else:
		print("Все ночи пройдены!")

func _on_quit_button_pressed():
	get_tree().quit()
