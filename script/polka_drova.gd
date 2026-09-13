extends StaticBody3D

@export var log_meshes: Array[MeshInstance3D]

var current_logs: int = 0


func _ready() -> void:
	Brevna.wood_changed.connect(_on_wood_changed)

	# Синхронизация при входе в сцену
	_on_wood_changed(Brevna.wood)


func _on_wood_changed(new_amount: int) -> void:
	# Склад не может показать больше, чем есть мешей
	current_logs = clampi(new_amount, 0, log_meshes.size())
	update_visibility()


func can_take_log() -> bool:
	return Brevna.wood > 0


func remove_one_log() -> void:
	if not can_take_log():
		return

	Brevna.remove_wood(1)


func update_visibility() -> void:
	for i in range(log_meshes.size()):
		var log_mesh: MeshInstance3D = log_meshes[i]

		if log_mesh != null:
			log_mesh.visible = i < current_logs
