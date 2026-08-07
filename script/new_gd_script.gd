extends Node3D

# === Настройки в инспекторе ===
@export var marker_a : Node3D          # точка старта (куда возвращаться)
@export var marker_b : Node3D          # точка качания (куда идти)
@export var move_speed : float = 1.0   # скорость перемещения между маркерами
@export var fall_speed : float = 5.0   # начальная скорость падения (вниз)
@export var speed_multiplier : float = 1.5  # множитель при попадании в цель
@export var use_gravity : bool = true
@export var gravity : float = 9.8      # ускорение вниз (м/с²)

# === Внутренние переменные ===
@onready var area : Area3D = $Area3D   # дочерний Area3D с коллизией (добавь сам)

var time : float = 0.0
var is_falling : bool = false
var velocity : Vector3 = Vector3.ZERO
var current_speed : float              # текущая скорость падения (меняется)

func _ready():
	if not marker_a or not marker_b:
		push_error("Назначь маркеры A и B в инспекторе!")
		return
	global_position = marker_a.global_position
	current_speed = fall_speed

	# Подключаем сигналы коллизий (если Area3D есть)
	if area:
		area.area_entered.connect(_on_collision)
		area.body_entered.connect(_on_collision)
	else:
		push_error("Добавь дочерний узел Area3D и назови его 'Area3D'!")

# === Обработка столкновений ===
func _on_collision(collider : Node3D):
	if not is_falling:
		return   # не реагируем, если не падаем

	if collider.is_in_group("target"):
		respawn(true)   # попал в куб — скорость растёт
	elif collider.is_in_group("miss"):
		respawn(false)  # упал на землю — скорость без изменений
	# иные столкновения игнорируем

# === Респавн ===
func respawn(increase : bool):
	is_falling = false
	velocity = Vector3.ZERO
	global_position = marker_a.global_position
	time = 0.0

	if increase:
		current_speed *= speed_multiplier
		print("Скорость увеличена до ", current_speed)
	else:
		print("Промах, скорость осталась ", current_speed)

# === Основной цикл ===
func _process(delta : float):
	if is_falling:
		# Падение вниз (Y отрицательный)
		if use_gravity:
			velocity.y -= gravity * delta
		else:
			velocity.y = -current_speed
		global_position += velocity * delta
	else:
		if not marker_a or not marker_b:
			return
		time += delta * move_speed
		var t = (sin(time) + 1.0) / 2.0
		global_position = marker_a.global_position.lerp(marker_b.global_position, t)

# === Вызов падения (клик по кнопке) ===
func start_fall():
	if not is_falling:
		is_falling = true
		velocity = Vector3.ZERO
		if not use_gravity:
			velocity.y = -current_speed
