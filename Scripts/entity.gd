extends CharacterBody2D

@onready var main = self.get_parent()
@onready var speed_increase = $Speed_increase
@onready var start_pos = global_position

@export var SPEED = 2.0
@export var STARTING_SPEED_MODIFIER = 0.01
var SPEED_MODIFIER = STARTING_SPEED_MODIFIER
@export var MAX_SPEED = 1500
var player_pos = Vector2(0, 0)


func _ready() -> void:
	speed_increase.start()
	main.playerposupdate.connect(change_target)
	
func change_target(pos: Vector2) -> void:
	player_pos = pos

func _physics_process(_delta: float) -> void:
	velocity = global_position.direction_to((player_pos)) * SPEED
	velocity += clamp(global_position.direction_to(player_pos) * SPEED, Vector2(-(SPEED), -(SPEED)), Vector2(SPEED, SPEED))

	move_and_slide()

func _on_speed_increase_timeout() -> void:
	SPEED_MODIFIER += SPEED_MODIFIER
	
func reset() -> void:
	global_position = start_pos
	SPEED_MODIFIER = STARTING_SPEED_MODIFIER

func _on_attack_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.damage()
