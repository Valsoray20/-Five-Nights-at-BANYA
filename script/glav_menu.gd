extends Sprite2D

# Массив из 6 отдельных текстур
@export var photos: Array[Texture2D] = []

# Индекс "особого" спрайта (от 0 до 5)
@export var special_photo_index: int = 3 

# Задержка для ОСОБОГО спрайта в секундах
@export var special_delay: float = 10.0

# Задержка для ОБЫЧНЫХ спрайтов в секундах (раньше был 1 кадр)
@export var normal_delay: float = 0.05  # 0.05 сек = 50 мс (примерно 20 FPS)

func _ready():
	if photos.is_empty():
		push_error("Добавь текстуры в массив photos в Инспекторе!")
		return
		
	_start_slideshow()

func _start_slideshow():
	while true:
		var random_index = randi() % photos.size()
		
		texture = photos[random_index]
		
		if random_index == special_photo_index:
			await get_tree().create_timer(special_delay).timeout
		else:
			await get_tree().create_timer(normal_delay).timeout
