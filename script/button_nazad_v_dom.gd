extends Button

@export_file("*.tscn") var target_scene_path: String = ""

var _is_transitioning: bool = false


func _ready() -> void:
	pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	if _is_transitioning:
		return

	if target_scene_path.is_empty():
		push_warning("UI Кнопка: не указан путь к сцене (target_scene_path).")
		return

	_is_transitioning = true

	var error = get_tree().change_scene_to_file(target_scene_path)
