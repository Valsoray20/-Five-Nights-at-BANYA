extends StaticBody3D

signal camera_approached
signal camera_left

# Параметры приближения камеры
@export var camera_marker: Marker3D
@export var transition_duration: float = 0.8

# Параметры открытия/закрытия двери (вращение вокруг Y)
@export var open_angle_degrees: float = 90.0
@export var open_duration: float = 0.5
@export var counter_label: Label

@export var pivot_offset: Vector3 = Vector3.ZERO

@export var return_button: Button

# Клик по самой двери (Area3D с CollisionShape3D)
@export var interaction_area: Area3D

@export_group("Doorway trigger")
@export var doorway_area: Area3D
@export var doorway_collision: CollisionShape3D
@export_file("*.tscn") var next_scene: String = ""

var is_viewing: bool = false
var is_open: bool = false
var is_transitioning: bool = false

var original_camera_transform: Transform3D
var initial_rotation_y: float
var initial_position: Vector3
var current_door_angle: float

var camera_tween: Tween
var door_tween: Tween

var is_changing_scene: bool = false


func _ready():
	initial_rotation_y = rotation.y
	initial_position = position
	current_door_angle = initial_rotation_y

	if interaction_area:
		interaction_area.input_event.connect(_on_area_input)

	if return_button:
		return_button.pressed.connect(return_to_original_position)
		return_button.visible = false

	_setup_doorway()


func _on_area_input(
	_camera: Node,
	event: InputEvent,
	_event_position: Vector3,
	_normal: Vector3,
	_shape_idx: int
) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		interact()


func _setup_doorway() -> void:
	if doorway_collision == null and doorway_area:
		for child in doorway_area.get_children():
			if child is CollisionShape3D:
				doorway_collision = child
				break

	if doorway_area:
		if not doorway_area.input_event.is_connected(_on_doorway_clicked):
			doorway_area.input_event.connect(_on_doorway_clicked)

	_set_doorway_collision(false)


func interact():
	if is_transitioning:
		return

	if is_viewing:
		_toggle_door()
	else:
		if camera_tween and camera_tween.is_running():
			return
		_approach_camera()


func _approach_camera():
	var cam = get_viewport().get_camera_3d()
	if not is_instance_valid(cam) or not camera_marker:
		return

	original_camera_transform = cam.global_transform
	is_transitioning = true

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
		is_transitioning = false
		is_viewing = true
		emit_signal("camera_approached")
	)

	_show_return_button()


func _toggle_door():
	if door_tween and door_tween.is_running():
		return

	if is_open:
		_close_door()
	else:
		_open_door()


func _set_door_angle(angle: float) -> void:
	current_door_angle = angle

	if pivot_offset == Vector3.ZERO:
		rotation.y = angle
		return

	var pivot_in_parent := initial_position + Basis(Vector3.UP, initial_rotation_y) * pivot_offset

	position = pivot_in_parent - Basis(Vector3.UP, angle) * pivot_offset
	rotation.y = angle


func _open_door():
	is_open = true

	var target_angle := initial_rotation_y + deg_to_rad(open_angle_degrees)

	door_tween = create_tween()
	door_tween.tween_method(
		_set_door_angle,
		current_door_angle,
		target_angle,
		open_duration
	).set_ease(Tween.EASE_IN_OUT)

	door_tween.tween_callback(func():
		_set_doorway_collision(true)
	)

	if counter_label:
		counter_label.window_opened()


func _close_door():
	is_open = false

	_set_doorway_collision(false)

	door_tween = create_tween()
	door_tween.tween_method(
		_set_door_angle,
		current_door_angle,
		initial_rotation_y,
		open_duration
	).set_ease(Tween.EASE_IN_OUT)

	if counter_label:
		counter_label.window_closed()


func _set_doorway_collision(enabled: bool) -> void:
	if doorway_area and is_instance_valid(doorway_area):
		doorway_area.input_ray_pickable = enabled

	if doorway_collision and is_instance_valid(doorway_collision):
		doorway_collision.set_deferred("disabled", not enabled)
	elif doorway_area:
		for child in doorway_area.get_children():
			if child is CollisionShape3D:
				child.set_deferred("disabled", not enabled)


func _on_doorway_clicked(
	_camera: Node,
	event: InputEvent,
	_event_position: Vector3,
	_normal: Vector3,
	_shape_idx: int
) -> void:
	if not is_open:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_go_to_next_scene()


func _go_to_next_scene() -> void:
	if is_changing_scene:
		return

	if next_scene.is_empty():
		push_warning("Door: не указан путь к следующей сцене в next_scene.")
		return

	is_changing_scene = true

	call_deferred("_change_scene")


func _change_scene() -> void:
	var tree: SceneTree = get_tree()
	if not tree:
		is_changing_scene = false
		return

	var err := tree.change_scene_to_file(next_scene)
	if err != OK:
		is_changing_scene = false
		push_error("Door: не удалось загрузить сцену: %s" % next_scene)


func _input(event):
	if not (is_viewing or (camera_tween and camera_tween.is_running())):
		return

	if event.is_action_pressed("ui_cancel") or (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_RIGHT
		and event.pressed
	):
		exit_view()


func return_to_original_position():
	if is_viewing or (camera_tween and camera_tween.is_running()):
		exit_view()


func exit_view():
	if not is_viewing and not (camera_tween and camera_tween.is_running()):
		return
	if is_transitioning:
		return

	emit_signal("camera_left")

	var cam = get_viewport().get_camera_3d()
	if is_instance_valid(cam) and camera_tween:
		camera_tween.kill()

		is_transitioning = true

		camera_tween = create_tween().set_parallel(true)
		camera_tween.tween_property(
			cam,
			"global_position",
			original_camera_transform.origin,
			transition_duration
		).set_ease(Tween.EASE_IN_OUT)

		camera_tween.tween_property(
			cam,
			"global_rotation",
			original_camera_transform.basis.get_euler(),
			transition_duration
		).set_ease(Tween.EASE_IN_OUT)

		camera_tween.chain().tween_callback(func():
			is_transitioning = false
			is_viewing = false
		)

	_hide_return_button()


func _show_return_button():
	if return_button:
		return_button.visible = true


func _hide_return_button():
	if return_button:
		return_button.visible = false


func return_to_stone() -> void:
	return_to_original_position()
