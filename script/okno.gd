extends Area3D

## Узел, который будем крутить
@export var target: Node3D

## На сколько градусов повернуть при открытии
@export var open_angle_deg: float = 90.0

## Ось поворота: "x", "y" или "z"
@export var axis: String = "y"

## Длительность анимации
@export var duration: float = 0.3

var is_open: bool = false
var _tween: Tween


func _ready() -> void:
	input_event.connect(_on_input_event)


func _on_input_event(_camera, event, _pos, _normal, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_toggle()


func _toggle() -> void:
	if not target:
		return
	
	if _tween and _tween.is_valid():
		_tween.kill()
	
	var target_rot := target.rotation_degrees
	
	match axis.to_lower():
		"x": target_rot.x = open_angle_deg if not is_open else 0.0
		"y": target_rot.y = open_angle_deg if not is_open else 0.0
		"z": target_rot.z = open_angle_deg if not is_open else 0.0
	
	_tween = create_tween()
	_tween.tween_property(target, "rotation_degrees", target_rot, duration)
	
	is_open = !is_open
	okno()
	
func okno():
	if is_open == true:
		Temperatura.toggle_window2()
	elif is_open == false:
		Temperatura.close_window2()
