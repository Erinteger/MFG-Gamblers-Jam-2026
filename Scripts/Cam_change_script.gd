extends Node2D

# gets cam and player detecor child
@onready var camera: Camera2D = $Camera2D
@onready var detector: Area2D = $"player detector"


func _ready() -> void: # genuenly fogor what dis do.
	detector.body_entered.connect(_on_body_entered)
	camera.enabled = false


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"): # sets cam to main cam on entry of a player
		camera.enabled = true
		camera.make_current()
