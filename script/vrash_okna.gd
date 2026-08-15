
extends StaticBody3D

@export var open_angle_degrees: float = 30.0
@export var open_duration: float = 0.5
@export var counter_label: Label  
@export var interaction_area: Area3D

var is_open: bool = false
var tween: Tween
var initial_rotation_x: float

func _ready():
	initial_rotation_x = rotation.x
	if interaction_area:
		interaction_area.input_event.connect(_on_area_input)

func _on_area_input(_camera, event, _position, _normal, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		interact()

func interact():
	if tween and tween.is_running():
		return

	if is_open:
		close()
	else:
		open()

func open():
	is_open = true
	tween = create_tween()
	tween.tween_property(self, "rotation:x", initial_rotation_x + deg_to_rad(open_angle_degrees), open_duration)
	
	if counter_label:
		counter_label.window_opened()

func close():
	is_open = false
	tween = create_tween()
	tween.tween_property(self, "rotation:x", initial_rotation_x, open_duration)
	
	if counter_label:
		counter_label.window_closed()
