extends Control

@export var map_ui: Control
@export var exit_button: Button

@export var player_camera: Camera3D
@export var start_camera: Camera3D
@export var cam_1: Camera3D
@export var cam_2: Camera3D
@export var cam_3: Camera3D
@export var cam_4: Camera3D

@export var btn_1: TextureButton
@export var btn_2: TextureButton
@export var btn_3: TextureButton
@export var btn_4: TextureButton

@export var monitor_location_name: String = "monitor"

var is_monitor_open: bool = false

func _ready():
	# Возвращаем курсор при старте
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	map_ui.visible = false
	player_camera.current = true
	player_camera.is_locked = false

	btn_1.pressed.connect(_activate_camera.bind(cam_1))
	btn_2.pressed.connect(_activate_camera.bind(cam_2))
	btn_3.pressed.connect(_activate_camera.bind(cam_3))
	btn_4.pressed.connect(_activate_camera.bind(cam_4))
	
	exit_button.pressed.connect(_on_exit_pressed)
	CameraManager.location_changed.connect(_on_location_changed)
	
	# Синхронизируем состояние при запуске
	_on_location_changed(CameraManager.current_location)

func _on_exit_pressed() -> void:
	CameraManager.clear_focus()

func _on_location_changed(new_location: String) -> void:
	if new_location == monitor_location_name:
		_open_monitor()
	else:
		_close_monitor()

func _open_monitor() -> void:
	is_monitor_open = true
	map_ui.visible = true
	_activate_camera(start_camera)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE) # Курсор виден
	player_camera.is_locked = true

func _close_monitor() -> void:
	is_monitor_open = false
	map_ui.visible = false
	_activate_camera(player_camera)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE) # ОСТАВЛЯЕМ VISIBLE для point-and-click!
	player_camera.is_locked = false

func _activate_camera(target_cam: Camera3D) -> void:
	player_camera.current = false
	start_camera.current = false
	cam_1.current = false
	cam_2.current = false
	cam_3.current = false
	cam_4.current = false
	
	target_cam.current = true
