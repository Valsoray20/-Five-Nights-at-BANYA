# focus_button.gd 
extends Button

@export_group("Camera Focus")
@export var move_to_marker: Marker3D
@export var look_at_marker: Marker3D
@export var location_name: String = ""
@export var lock_rotation: bool = false


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	if move_to_marker and look_at_marker:
		CameraManager.request_focus(
			move_to_marker,
			look_at_marker,
			lock_rotation,
			location_name
		)
	lokac()

func lokac():
	print(location_name)
