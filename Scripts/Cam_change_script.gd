extends Node2D

# gets cam and player detecor child
@onready var camera: Camera2D = $Camera2D
@onready var detector: Area2D = $"player detector"

signal hit(type)
@onready var player_respawn: Marker2D = $Player_respawn

func _ready() -> void: # genuenly fogor what dis do.
	camera.enabled = false


func _on_player_detector_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"): # sets cam to main cam on entry of a player
		camera.enabled = true
		camera.make_current()
		body.random_ass_calling(player_respawn.position)
		

func _on_enemy_type_1_hit(type: Variant) -> void:
	hit.emit(type)


func _on_enemy_type_2_hit(type: Variant) -> void:
	hit.emit(type)
