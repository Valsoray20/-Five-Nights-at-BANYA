extends Area3D

@export var target_scene: PackedScene
@export var location_name: String = ""
@export var move_to_marker: Marker3D
@export var look_at_marker: Marker3D
@export var lock_camera_rotation: bool = false

func _ready() -> void:
	input_event.connect(_on_input_event)

func _on_input_event(_camera, event, _pos, _normal, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if target_scene:
			get_tree().change_scene_to_packed(target_scene)
