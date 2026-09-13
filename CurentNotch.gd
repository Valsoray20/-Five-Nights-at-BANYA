extends Node

var highest_night_survived: int = 0

var save_path: String = "user://game_progress.cfg"

func _ready():
	load_progress()

func save_progress():
	var config = ConfigFile.new()
	config.set_value("player_progress", "highest_night", highest_night_survived)
	config.save(save_path)

func load_progress():
	var config = ConfigFile.new()
	var err = config.load(save_path)
	if err == OK:
		highest_night_survived = config.get_value("player_progress", "highest_night", 0)

# --- НОВАЯ ФУНКЦИЯ ДЛЯ ЗАТЕМНЕНИЯ ---
func fade_and_change_scene(scene_path: String):
	var color_rect = ColorRect.new()
	color_rect.color = Color(0, 0, 0, 0)
	color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	get_tree().current_scene.add_child(color_rect)
	
	var tween = create_tween()
	tween.tween_property(color_rect, "color:a", 1.0, 2.0)
	
	await tween.finished
	
	# Используем call_deferred для безопасного вызова
	call_deferred("_change_scene", scene_path)

func _change_scene(scene_path: String):
	get_tree().change_scene_to_file(scene_path)
