extends StaticBody3D

@export var camera_manager: Control
@export var interaction_area: Area3D
@export var move_to_marker: Marker3D
@export var look_at_marker: Marker3D
@export var lock_camera_rotation: bool = false
@export var location_name: String = ""

func _ready():
	if interaction_area:
		interaction_area.input_event.connect(_on_area_input)

func _on_area_input(_camera, event, _position, _normal, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		interact()

func interact():
	camera_manager._open_monitor()
	CameraManager.request_focus(
	move_to_marker,
	look_at_marker,
	lock_camera_rotation,
	location_name
	)
