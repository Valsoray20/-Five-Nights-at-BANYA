class_name Axe3D
extends CharacterBody3D

signal hit_log
signal hit_floor

enum State {
	SWINGING,
	FALLING,
	DISABLED
}

@export var left_marker: Marker3D
@export var right_marker: Marker3D

@export var swing_speed := 3.0
@export var fall_speed := 12.0

@export var fallback_amplitude := 2.0

@export var use_input := true
@export var input_action := "ui_accept"

var state = State.SWINGING
var time := -PI / 2.0
var start_position := Vector3.ZERO


func _ready() -> void:
	start_position = global_position


func _physics_process(delta: float) -> void:
	match state:
		State.SWINGING:
			time += delta * swing_speed
			var t := (sin(time) + 1.0) * 0.5

			if left_marker != null and right_marker != null:
				global_position = left_marker.global_position.lerp(
					right_marker.global_position,
					t
				)
			else:
				global_position = start_position + Vector3(
					sin(time) * fallback_amplitude,
					0.0,
					0.0
				)

		State.FALLING:
			velocity = Vector3(0.0, -fall_speed, 0.0)
			move_and_slide()

			_check_collisions()

		State.DISABLED:
			pass


func _unhandled_input(event: InputEvent) -> void:
	if not use_input or state != State.SWINGING:
		return

	if InputMap.has_action(input_action) and event.is_action_pressed(input_action):
		drop()
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		drop()
		return

	if event is InputEventScreenTouch and event.pressed:
		drop()


func drop() -> void:
	if state == State.SWINGING:
		state = State.FALLING
		velocity = Vector3.ZERO


func respawn() -> void:
	time = -PI / 2.0
	global_position = start_position
	velocity = Vector3.ZERO
	state = State.SWINGING


func _check_collisions() -> void:
	if state != State.FALLING:
		return

	var got_log := false
	var got_floor := false

	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider = collision.get_collider()

		if collider is Node:
			var node := collider as Node

			if node.is_in_group("log"):
				got_log = true
			elif node.is_in_group("floor"):
				got_floor = true

	if got_log:
		_finish_hit_log()
	elif got_floor:
		_finish_hit_floor()


func _finish_hit_log() -> void:
	if state != State.FALLING:
		return

	state = State.DISABLED
	hit_log.emit()
	respawn()


func _finish_hit_floor() -> void:
	if state != State.FALLING:
		return

	state = State.DISABLED
	hit_floor.emit()
	respawn()
