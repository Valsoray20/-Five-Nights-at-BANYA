extends Button

@export var Skuf: Node3D

@export var progress_bar: ProgressBar
@export var anim_player: AnimationPlayer

@export var fill_speed: float = 50.0  
@export var anim_name: String = "stoke_fire" 

var is_holding: bool = false

func _ready() -> void:
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	
	if progress_bar:
		progress_bar.max_value = 100.0
		progress_bar.value = 0.0

func _process(delta: float) -> void:
	if is_holding and progress_bar:
		progress_bar.value += fill_speed * delta
		
		if progress_bar.value >= progress_bar.max_value:
			_finish_action()

func _on_button_down() -> void:
	is_holding = true
	if anim_player and anim_player.has_animation(anim_name):
		anim_player.play(anim_name)

func _on_button_up() -> void:
	is_holding = false
	
	if progress_bar:
		progress_bar.value = 0.0
		
	if anim_player and anim_player.is_playing():
		anim_player.stop()

func _finish_action() -> void:
	is_holding = false
	
	if progress_bar:
		progress_bar.value = 0.0
		
	if Temperatura and Temperatura.has_method("throw_log"):
		Temperatura.throw_log()
		Skuf.restart_cooldown()
		
	if anim_player and anim_player.is_playing():
		anim_player.stop()
