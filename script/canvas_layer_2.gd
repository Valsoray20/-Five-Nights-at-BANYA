#interfeis_camer
extends CanvasLayer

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

var is_monitor_open: bool = false

func _ready():
	map_ui.visible = false
	player_camera.current = true
	player_camera.is_locked = false

	btn_1.pressed.connect(_activate_camera.bind(cam_1))
	btn_2.pressed.connect(_activate_camera.bind(cam_2))
	btn_3.pressed.connect(_activate_camera.bind(cam_3))
	btn_4.pressed.connect(_activate_camera.bind(cam_4))
	
	exit_button.pressed.connect(toggle_monitor)

func toggle_monitor():
	is_monitor_open = !is_monitor_open
	map_ui.visible = is_monitor_open
	player_camera.is_locked = is_monitor_open
	
	if is_monitor_open:
		_activate_camera(start_camera)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		_activate_camera(player_camera)
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _activate_camera(target_cam: Camera3D):
	player_camera.current = false
	start_camera.current = false
	cam_1.current = false
	cam_2.current = false
	cam_3.current = false
	cam_4.current = false
	
	target_cam.current = true
