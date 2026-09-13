extends Node

# ── Сигналы ───────────────────────────────────────────────
signal focus_requested(move_to: Marker3D, look_at: Marker3D, lock_rotation: bool)
signal focus_cleared()
signal location_changed(new_location: String)

# ── Состояние камеры ─────────────────────────────────────
var current_move_marker: Marker3D = null
var current_look_marker: Marker3D = null
var is_rotation_locked: bool = false

# ── Состояние игрока ──────────────────────────────────────
var current_location: String = "desk"


# ── API ───────────────────────────────────────────────────

func request_focus(
	move_to: Marker3D,
	look_at: Marker3D,
	lock_rotation: bool,
	new_location: String = ""
) -> void:
	current_move_marker = move_to
	current_look_marker = look_at
	is_rotation_locked = lock_rotation

	if not new_location.is_empty() and new_location != current_location:
		current_location = new_location
		location_changed.emit(new_location)

	focus_requested.emit(move_to, look_at, lock_rotation)


func clear_focus() -> void:
	current_move_marker = null
	current_look_marker = null
	is_rotation_locked = false

	if current_location != "desk":
		current_location = "desk"
		location_changed.emit("desk")

	focus_cleared.emit()


func change_scene(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
