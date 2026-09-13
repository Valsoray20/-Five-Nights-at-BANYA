extends Node

signal jumpscare_triggered()

@export var skrimer: CanvasLayer
@export var animationplayer: AnimatedSprite2D
@export var animation: String = ""

@export_group("Focus")
@export var move_to_marker: Marker3D
@export var look_at_marker: Marker3D
@export var lock_camera_rotation: bool = false

@export_group("Location")
@export var location_name: String = ""

var current_cooldown_limit: float = 20.0
var time_accumulator: float = 0.0

func _ready() -> void:
	if Temperatura and Temperatura.has_signal("temperature_changed"):
		Temperatura.temperature_changed.connect(_on_temperature_changed)
		# Стартовое обновление лимита (без сброса таймера)
		_update_cooldown_limit(Temperatura.current_temperature)

func _process(delta: float) -> void:
	time_accumulator += delta
	if time_accumulator >= current_cooldown_limit:
		_trigger_jumpscare()

# Вызывается автоматически при изменении температуры
func _on_temperature_changed(new_temp: float) -> void:
	_update_cooldown_limit(new_temp)
	# ВАЖНО: таймер НЕ сбрасывается!

# Обновляет только лимит (интервал) в зависимости от температуры
func _update_cooldown_limit(temp: float) -> void:
	if temp >= 90.0 and temp <= 109.0:
		current_cooldown_limit = 10.0
	elif temp >= 60.0 and temp <= 89.0:
		current_cooldown_limit = 15.0
	elif temp >= 30.0 and temp <= 59.0:
		current_cooldown_limit = 20.0
	else:
		if temp < 30.0:
			current_cooldown_limit = 999.0   # аниматроник неактивен
		else:
			current_cooldown_limit = 5.0     # перегрев

# ЕДИНАЯ ФУНКЦИЯ ДЛЯ ДРОВ И ВОДЫ:
# обновляет лимит по текущей температуре и сбрасывает таймер
func restart_cooldown() -> void:
	# Берём актуальную температуру (если есть доступ к Temperatura)
	if Temperatura:
		_update_cooldown_limit(Temperatura.current_temperature)
	time_accumulator = 0.0
	print("Кулдаун перезапущен! Лимит: ", current_cooldown_limit)

# Запуск скримера
func _trigger_jumpscare() -> void:
	CameraManager.request_focus(
		move_to_marker,
		look_at_marker,
		lock_camera_rotation,
		location_name
	)
	skrimer.visible = true
	print("скример")
	animationplayer.play(animation)
	jumpscare_triggered.emit()
	# После скримера кулдаун автоматически начинается заново (с текущим лимитом)
	time_accumulator = 0.0
