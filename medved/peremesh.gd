extends Node3D

## Скрипт для перемещения персонажа между маркерами по Numpad.
## Для Godot 4.x.

@export var target: Node3D
@export var markers: Array[Node3D] = []
@export var move_time := 0.35
@export var move_position_only := true
@export var make_target_top_level := false
@export var work_everywhere := true

## AnimatedSprite2D на CanvasLayer
@export var canvas_sprite: AnimatedSprite2D

## Имя анимации, которую нужно проигрывать при нажатии Numpad 9
@export var numpad_9_animation_name := "default"

## Проигрывать анимацию при Numpad 9 (можно выключить)
@export var play_animation_on_numpad_9 := true

## Показывать ли спрайт когда он не играет (false = спрайт скрыт до нажатия 9)
@export var visible_when_idle := false

var current_marker_index := 0
var _move_tween: Tween

## Защита от повторного запуска анимации
var _is_canvas_animating := false


func _ready() -> void:
	if work_everywhere:
		process_mode = Node.PROCESS_MODE_ALWAYS

	if markers.is_empty():
		_collect_marker_children()

	if not markers.is_empty():
		current_marker_index = clampi(current_marker_index, 0, markers.size() - 1)

	if is_instance_valid(target) and make_target_top_level and not target.top_level:
		var gt := target.global_transform
		target.top_level = true
		target.global_transform = gt
	
	## Настраиваем спрайт
	if is_instance_valid(canvas_sprite):
		## Скрываем спрайт если нужно
		if not visible_when_idle:
			canvas_sprite.visible = false
		
		## Подключаем сигнал завершения анимации
		if not canvas_sprite.animation_finished.is_connected(_on_sprite_animation_finished):
			canvas_sprite.animation_finished.connect(_on_sprite_animation_finished)


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return

	var key_event := event as InputEventKey

	## Игнорируем отпускание клавиши и автоповтор (echo)
	if not key_event.pressed or key_event.is_echo():
		return

	var key := _get_numpad_key(key_event)

	match key:
		KEY_KP_ADD, KEY_KP_ENTER:
			_next_marker()
			get_viewport().set_input_as_handled()

		KEY_KP_SUBTRACT:
			_previous_marker()
			get_viewport().set_input_as_handled()

		_:
			var idx := _numpad_digit_to_index(key)
			if idx != -1:
				get_viewport().set_input_as_handled()
				
				_go_to_marker(idx)
				
				## Проигрываем анимацию при нажатии 9
				if key == KEY_KP_9 and play_animation_on_numpad_9:
					_play_canvas_animation()


func _get_numpad_key(event: InputEventKey) -> Key:
	if event.physical_keycode != KEY_NONE:
		return event.physical_keycode
	return event.keycode


func _numpad_digit_to_index(key: Key) -> int:
	match key:
		KEY_KP_1:
			return 0
		KEY_KP_2:
			return 1
		KEY_KP_3:
			return 2
		KEY_KP_4:
			return 3
		KEY_KP_5:
			return 4
		KEY_KP_6:
			return 5
		KEY_KP_7:
			return 6
		KEY_KP_8:
			return 7
		KEY_KP_9:
			return 8
		KEY_KP_0:
			return 9
		_:
			return -1


func _next_marker() -> void:
	if markers.is_empty():
		return
	current_marker_index = wrapi(current_marker_index + 1, 0, markers.size())
	_move_to_marker(current_marker_index)


func _previous_marker() -> void:
	if markers.is_empty():
		return
	current_marker_index = wrapi(current_marker_index - 1, 0, markers.size())
	_move_to_marker(current_marker_index)


func _go_to_marker(index: int) -> void:
	if index < 0 or index >= markers.size():
		return
	current_marker_index = index
	_move_to_marker(index)


func _move_to_marker(index: int) -> void:
	if not is_instance_valid(target):
		push_warning("Target не назначен или удалён.")
		return

	if index < 0 or index >= markers.size() or not is_instance_valid(markers[index]):
		push_warning("Маркер %d недоступен." % index)
		return

	var marker := markers[index]

	if move_time <= 0.0:
		if move_position_only:
			target.global_position = marker.global_position
		else:
			target.global_transform = marker.global_transform
		return

	if _move_tween:
		_move_tween.kill()

	_move_tween = create_tween()

	if move_position_only:
		_move_tween.tween_property(target, "global_position", marker.global_position, move_time) \
			.set_trans(Tween.TRANS_CUBIC) \
			.set_ease(Tween.EASE_IN_OUT)
	else:
		_move_tween.tween_property(target, "global_transform", marker.global_transform, move_time) \
			.set_trans(Tween.TRANS_CUBIC) \
			.set_ease(Tween.EASE_IN_OUT)


func _collect_marker_children() -> void:
	markers.clear()
	for child in get_children():
		if child is Marker3D:
			markers.append(child as Node3D)


func _play_canvas_animation() -> void:
	## Защита: если анимация уже играет — не запускаем заново
	if _is_canvas_animating:
		return

	if not is_instance_valid(canvas_sprite):
		push_warning("Canvas Sprite не назначен.")
		return

	if numpad_9_animation_name.is_empty():
		push_warning("Имя анимации для Numpad 9 не задано.")
		return

	## Проверяем есть ли такая анимация в SpriteFrames
	if not canvas_sprite.sprite_frames or \
	   not canvas_sprite.sprite_frames.has_animation(numpad_9_animation_name):
		push_warning("Анимация '%s' не найдена в SpriteFrames." % numpad_9_animation_name)
		return

	_is_canvas_animating = true
	
	## Показываем спрайт
	canvas_sprite.visible = true
	
	## Останавливаем и запускаем заново
	canvas_sprite.stop()
	canvas_sprite.play(numpad_9_animation_name)


## Вызывается когда анимация спрайта заканчивается
func _on_sprite_animation_finished() -> void:
	if canvas_sprite.animation == numpad_9_animation_name:
		_is_canvas_animating = false
		
		## Скрываем спрайт если не должен быть видимым
		if not visible_when_idle:
			canvas_sprite.visible = false
