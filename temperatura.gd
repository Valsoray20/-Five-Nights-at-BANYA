extends Node
signal temperature_changed(new_temp: float)

@export var start_temperature: float = 20.0
@export var cooling_per_window: float = 1.0   # градусов в секунду за 1 окно
@export var log_heat: float = 10.0             # градусов за бревно
@export var min_temperature: float = -30.0     # минимум (улица не бесконечно холодная)
@export var max_temperature: float = 120     # максимум

var current_temperature: float
var window1_open: bool = false
var window2_open: bool = false

func _ready() -> void:
	current_temperature = start_temperature
	temperature_changed.emit(current_temperature)

func _process(delta: float) -> void:
	# Считаем открытые окна
	var open_count: int = 0
	if window1_open:
		open_count += 1
	if window2_open:
		open_count += 1
	if open_count > 0:
		current_temperature -= open_count * cooling_per_window * delta
	current_temperature = clampf(current_temperature, min_temperature, max_temperature)
	temperature_changed.emit(current_temperature)


func toggle_window1() -> void:
	window1_open = true
	print("Окно 1: ", "открыто" if window1_open else "закрыто")
func close_window1() -> void:
	window1_open = false
	print("Окно 1: ", "открыто" if window1_open else "закрыто")


func toggle_window2() -> void:
	window2_open = true
	print("Окно 2: ", "открыто" if window2_open else "закрыто")
func close_window2() -> void:
	window2_open = false
	print("Окно 2: ", "открыто" if window2_open else "закрыто")


func throw_log() -> void:
	current_temperature += log_heat
	current_temperature = clampf(current_temperature, min_temperature, max_temperature)
	temperature_changed.emit(current_temperature)
	print("🪵 Бревно брошено! Температура: ", current_temperature)
