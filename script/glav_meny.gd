extends Control

@export var next_scene: PackedScene
@export var button: Button
@export var fade_duration: float = 1.0

var fade_rect: ColorRect
var _transitioning := false


func _ready() -> void:
	button.pressed.connect(_on_button_pressed)
	_create_fade_rect()
	_fade_in()


func _on_button_pressed() -> void:
	if _transitioning:
		return
	_fade_out_and_change_scene()


# --- Затемнение прямо в скрипте ---

func _create_fade_rect() -> void:
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 1)  # начинаем полностью чёрным
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fade_rect)  # добавлен последним — значит поверх всех


func _fade_in() -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, fade_duration)


func _fade_out_and_change_scene() -> void:
	_transitioning = true
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP  # блокируем клики

	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, fade_duration)
	await tween.finished

	get_tree().change_scene_to_packed(next_scene)
