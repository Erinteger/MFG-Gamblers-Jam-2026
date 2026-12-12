extends Node2D

# gets cam and player detecor child
@onready var camera: Camera2D = $Camera2D
@onready var detector: Area2D = $"player detector"
@onready var respawn: Marker2D = $Player_respawn

signal hit(type)

func _ready() -> void: # genuenly fogor what dis do.
	camera.enabled = false


func _on_player_detector_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"): # sets cam to main cam on entry of a player
		body.set_respawn_pos(respawn.global_position)
		camera.enabled = true
		camera.make_current()


func _on_enemy_type_1_hit(type: Variant) -> void:
	hit.emit(type)


func _on_enemy_type_2_hit(type: Variant) -> void:
	hit.emit(type)
