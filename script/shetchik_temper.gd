extends Label

func _ready() -> void:
	if Temperatura and Temperatura.has_signal("temperature_changed"):
		# Подписываемся на обновления
		Temperatura.temperature_changed.connect(_on_temp_changed)
		# Сразу показываем начальную температуру
		_on_temp_changed(Temperatura.current_temperature)
	else:
		text = "❌ Ошибка: нет связи!"

func _on_temp_changed(new_temp: float) -> void:
	text = "🌡️ %.1f°C" % new_temp
