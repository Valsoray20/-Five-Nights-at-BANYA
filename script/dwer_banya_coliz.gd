extends Area3D

signal camera_approached

# Параметры приближения камеры
@export var camera_marker: Marker3D
@export var transition_duration: float = 0.8

var camera_tween: Tween
var is_viewing: bool = false


func _ready():
	if not input_event.is_connected(_on_area_clicked):
		input_event.connect(_on_area_clicked)
	
	input_ray_pickable = true
	get_viewport().physics_object_picking = true


func _on_area_clicked(
	_camera: Node,
	event: InputEvent,
	_event_position: Vector3,
	_normal: Vector3,
	_shape_idx: int
) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return

	if camera_tween and camera_tween.is_running():
		return

	if not is_viewing:
		_approach_camera()


func _approach_camera():
	var cam = get_viewport().get_camera_3d()
	if not cam or not camera_marker:
		return

	camera_tween = create_tween().set_parallel(true)
	camera_tween.tween_property(
		cam,
		"global_position",
		camera_marker.global_position,
		transition_duration
	).set_ease(Tween.EASE_IN_OUT)

	camera_tween.tween_property(
		cam,
		"global_rotation",
		camera_marker.global_rotation,
		transition_duration
	).set_ease(Tween.EASE_IN_OUT)

	camera_tween.chain().tween_callback(func():
		is_viewing = true
		emit_signal("camera_approached")
	)
