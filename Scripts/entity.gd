extends CharacterBody2D

@onready var main = self.get_parent()

@export var SPEED = 300.0
var player_pos = Vector2(0, 0)

func _ready() -> void:
	main.playerposupdate.connect(change_target)
	
func change_target(pos: Vector2) -> void:
	player_pos = pos

func _physics_process(_delta: float) -> void:
	velocity = global_position.direction_to((player_pos)) * SPEED
	velocity += clamp(global_position.direction_to(player_pos) * SPEED, Vector2(-(SPEED), -(SPEED)), Vector2(SPEED, SPEED))

	move_and_slide()
