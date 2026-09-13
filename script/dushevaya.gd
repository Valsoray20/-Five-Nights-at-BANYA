extends Button

@export var skuf: Node3D
@export var animation_player: AnimationPlayer
@export var animation: String = ""
@export var old_camera: Camera3D
@export var new_camera: Camera3D
@export var knopka: Button


func _ready():
	self.pressed.connect(_on_button_pressed)

func _on_button_pressed():
	new_c()
	skuf.restart_cooldown()
	if animation_player:
		animation_player.play(animation)
	animation_player.animation_finished.connect(_on_animation_finished)

func new_c():
	new_camera.current = true
	old_camera.current = false
	skuf.visible = true

	
func _on_animation_finished(animation_name: String):
	if animation_name == animation:
		new_camera.current = false
		old_camera.current = true
		skuf.visible = false
