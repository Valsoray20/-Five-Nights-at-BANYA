#extends "res://script/vzaimodeistvie.gd"
extends Area3D

@export_group("Focus")
@export var move_to_marker: Marker3D
@export var look_at_marker: Marker3D
@export var lock_camera_rotation: bool = false

@export_group("Location")
@export var location_name: String = ""

@export_group("Info")
@export var object_name: String = ""

signal interacted(obj_name: String)


func _ready() -> void:
	if object_name.is_empty():
		object_name = name
	input_event.connect(_on_input_event)


func _on_input_event(
	_camera: Node,
	event: InputEvent,
	_event_position: Vector3,
	_normal: Vector3,
	_shape_idx: int
) -> void:
	if event is InputEventMouseButton \
	and event.pressed \
	and event.button_index == MOUSE_BUTTON_LEFT:
		interact()


func interact() -> void:
	if move_to_marker and look_at_marker:
		CameraManager.request_focus(
			move_to_marker,
			look_at_marker,
			lock_camera_rotation,
			location_name
		)
	interacted.emit(object_name)
	print(location_name)

func release_focus() -> void:
	CameraManager.clear_focus()
	
