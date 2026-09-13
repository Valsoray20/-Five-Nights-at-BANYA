# location_ui_manager.gd
extends Node

@export var canvas_layers: Array[CanvasLayer] = []

@export var location_ids: Array[String] = []


func _ready() -> void:
	if CameraManager:
		CameraManager.location_changed.connect(_on_location_changed)
		_update_layers(CameraManager.current_location)
	else:
		push_warning("LocationUIManager: GameState не найден!")


func _on_location_changed(new_location: String) -> void:
	_update_layers(new_location)


func _update_layers(current_location: String) -> void:
	for layer in canvas_layers:
		if layer:
			layer.visible = false

	for i in range(min(canvas_layers.size(), location_ids.size())):
		var layer = canvas_layers[i]
		var loc_id = location_ids[i]

		if layer and loc_id == current_location:
			layer.visible = true
