extends Node3D

@onready var axe: Axe3D = $Axe
@onready var score_label: Label = get_node_or_null("UI/ScoreLabel") as Label


func _ready() -> void:
	if axe:
		axe.hit_log.connect(_on_axe_hit_log)
		axe.hit_floor.connect(_on_axe_hit_floor)

	GameData.score_changed.connect(_on_score_changed)

	# Синхронизация при входе в сцену
	_on_score_changed(GameData.score)


func _on_axe_hit_log() -> void:
	GameData.add_score(1)
	GameData.add_wood(1)


func _on_axe_hit_floor() -> void:
	# Просто промах, очко не даём
	pass


func _on_score_changed(new_score: int) -> void:
	pass
