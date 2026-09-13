extends Camera3D

@export_group("Mouse Look")
@export var mouse_sensitivity: float = 0.002
@export var min_pitch_deg: float = -40.0
@export var max_pitch_deg: float = 40.0
@export var yaw_limit_left_deg: float = -90.0
@export var yaw_limit_right_deg: float = 90.0

@export_group("Focus Animation")
@export var rotation_speed: float = 8.0
@export var movement_speed: float = 5.0

@export_group("Return Position")
@export var home_position: Marker3D
@export var home_look_at: Marker3D

var _yaw: float = 0.0
var _pitch: float = 0.0
var _is_animating_rotation: bool = false
var _is_animating_movement: bool = false
var _target_quat: Quaternion
var _target_position: Vector3
var _home_position: Vector3
var _home_quat: Quaternion


func _ready() -> void:
	_yaw = rotation.y
	_pitch = rotation.x

	if home_position:
		_home_position = home_position.global_position
	else:
		_home_position = global_position

	if home_look_at:
		var temp_transform := Transform3D(Basis(), _home_position)
		var look_transform := temp_transform.looking_at(home_look_at.global_position, Vector3.UP)
		_home_quat = look_transform.basis.get_rotation_quaternion()
	else:
		_home_quat = global_transform.basis.get_rotation_quaternion()

	CameraManager.focus_requested.connect(_on_focus_requested)
	CameraManager.focus_cleared.connect(_on_focus_cleared)


func _on_focus_requested(move_to: Marker3D, look_at: Marker3D, lock_rotation: bool) -> void:
	if lock_rotation:
		set_meta("rotation_locked", true)
	elif has_meta("rotation_locked"):
		remove_meta("rotation_locked")

	_target_position = move_to.global_position

	var temp_transform := Transform3D(Basis(), move_to.global_position)
	var look_transform := temp_transform.looking_at(look_at.global_position, Vector3.UP)
	_target_quat = look_transform.basis.get_rotation_quaternion()

	_is_animating_movement = true
	_is_animating_rotation = true


func _on_focus_cleared() -> void:
	if has_meta("rotation_locked"):
		remove_meta("rotation_locked")

	_target_position = _home_position
	_target_quat = _home_quat

	_is_animating_movement = true
	_is_animating_rotation = true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if has_meta("rotation_locked") or _is_animating_rotation:
			return

		_yaw   -= event.relative.x * mouse_sensitivity
		_pitch -= event.relative.y * mouse_sensitivity

		_yaw   = clampf(_yaw,   deg_to_rad(yaw_limit_left_deg),  deg_to_rad(yaw_limit_right_deg))
		_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg),       deg_to_rad(max_pitch_deg))

		rotation.y = _yaw
		rotation.x = _pitch

	if event.is_action_pressed("ui_cancel"):
		CameraManager.clear_focus()


func _process(delta: float) -> void:
	if _is_animating_movement:
		global_position = global_position.lerp(_target_position, movement_speed * delta)
		if global_position.distance_to(_target_position) < 0.01:
			global_position = _target_position
			_is_animating_movement = false

	if _is_animating_rotation:
		var current_quat := global_transform.basis.get_rotation_quaternion()
		var new_quat := current_quat.slerp(_target_quat, rotation_speed * delta)
		global_transform.basis = Basis(new_quat)

		if current_quat.angle_to(_target_quat) < 0.01:
			global_transform.basis = Basis(_target_quat)
			_is_animating_rotation = false
			_yaw   = rotation.y
			_pitch = rotation.x


# ── Свойство для блокировки из других скриптов ────────────

var is_locked: bool = false:
	set(value):
		is_locked = value
		if value:
			set_meta("rotation_locked", true)
		elif has_meta("rotation_locked"):
			remove_meta("rotation_locked")
	get:
		return is_locked
