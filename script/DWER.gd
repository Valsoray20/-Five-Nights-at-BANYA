# door_object.gd — версия с кодом
extends "res://script/vzaimodeistvie.gd"

@export_group("Door")
@export var door_area: Area3D
@export var VTOR_DWER: Area3D
@export var open_angle_deg: float = 90.0
@export var rotation_axis: String = "y"
@export var animation_duration: float = 0.5
@export var open_delay: float = 0.5
@export var plus_minus: bool = false

var is_open: bool = false
var _tween: Tween

func _ready() -> void:
	super._ready()


func interact() -> void:
	if CameraManager.current_location == location_name:
		toggle_door()
	else:
		super.interact()


func _on_location_changed(new_location: String) -> void:
	if new_location == location_name:
		await get_tree().create_timer(open_delay).timeout
		toggle_door()

func toggle_door() -> void:
	if not door_area:
		return
	
	if _tween and _tween.is_valid():
		_tween.kill()
	
	var start_rotation := door_area.rotation_degrees
	
	var target_rotation := Vector3.ZERO
	if is_open:
		target_rotation = Vector3.ZERO
		vidible_chenged()
		Temperatura.close_window1()
		
	else:
		match rotation_axis.to_lower():
			"x":
				target_rotation = Vector3(open_angle_deg, start_rotation.y, start_rotation.z)
			"y":
				target_rotation = Vector3(start_rotation.x, open_angle_deg, start_rotation.z)
			"z":
				target_rotation = Vector3(start_rotation.x, start_rotation.y, open_angle_deg)
		vidible_chenged()
		Temperatura.toggle_window1()
	_tween = create_tween()
	_tween.tween_property(door_area, "rotation_degrees", target_rotation, animation_duration)
	is_open = !is_open
	
func vidible_chenged() -> void:
	if CameraManager.current_location == location_name:
		VTOR_DWER.visible = true
	else:
		VTOR_DWER.visible = false
