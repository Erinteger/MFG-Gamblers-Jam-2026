extends Node2D


@onready var player: CharacterBody2D = $Player

func _on_player_damagetaken() -> void:
	pass


func _on_player_random_ass_func(pos) -> void:
	player.position = pos # Replace with function body.
