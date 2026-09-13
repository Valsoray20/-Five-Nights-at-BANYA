extends Button

@export var move_to_marker: Marker3D
@export var look_at_marker: Marker3D
@export var lock_camera_rotation: bool = false
@export var location_name: String = ""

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
	CameraManager.request_focus(
		move_to_marker,
		look_at_marker,
		lock_camera_rotation,
		location_name
	)
