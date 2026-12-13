extends CharacterBody2D

@onready var main = self.get_parent()

@export var SPEED = 300.0
var player_pos = Vector2(0, 0)

func _ready() -> void:
	main.playerposupdate.connect(change_target)
	
func change_target(pos: Vector2) -> void:
	player_pos = pos

func _physics_process(delta: float) -> void:
	velocity = global_position.direction_to(player_pos) * (SPEED * global_position.distance)
	move_and_slide()
