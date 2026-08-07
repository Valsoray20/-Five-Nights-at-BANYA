extends Node

signal wood_changed(new_amount: int)
signal score_changed(new_score: int)

var wood: int = 0
var score: int = 0


func add_wood(amount: int = 1) -> void:
	wood = maxi(0, wood + amount)
	wood_changed.emit(wood)


func remove_wood(amount: int = 1) -> void:
	wood = maxi(0, wood - amount)
	wood_changed.emit(wood)


func add_score(amount: int = 1) -> void:
	score = maxi(0, score + amount)
	score_changed.emit(score)


func reset() -> void:
	wood = 0
	score = 0
	wood_changed.emit(wood)
	score_changed.emit(score)
