extends StaticBody3D


@export var camera_manager: CanvasLayer 
@export var interaction_area: Area3D

func _ready():
	if interaction_area:
		interaction_area.input_event.connect(_on_area_input)

func _on_area_input(_camera, event, _position, _normal, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		interact()

func interact():

	camera_manager.toggle_monitor()
