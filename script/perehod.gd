extends Control  # или Node2D, если комната не UI

@export var next_scene: PackedScene
@export var delay_seconds: float = 5.0
@export var countdown_label: Label
@export var fade_duration: float = 1.0

var fade_rect: ColorRect
var timer: Timer
var _transitioning := false


func _ready() -> void:
	_create_fade_rect()
	_fade_in()

	# Создаём таймер прямо в коде — узел в сцене не нужен
	timer = Timer.new()
	add_child(timer)
	timer.wait_time = delay_seconds
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()


func _process(_delta: float) -> void:
	if countdown_label and timer:
		countdown_label.text = "Переход через: %d" % ceili(timer.time_left)


func _on_timer_timeout() -> void:
	if _transitioning:
		return
	_fade_out_and_change_scene()


# --- Затемнение ---

func _create_fade_rect() -> void:
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 1)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fade_rect)


func _fade_in() -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, fade_duration)


func _fade_out_and_change_scene() -> void:
	_transitioning = true
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, fade_duration)
	await tween.finished

	get_tree().change_scene_to_packed(next_scene)
