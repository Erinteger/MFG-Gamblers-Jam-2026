extends CharacterBody2D


@export var SPEED: int = 100
@export var JUMP_VELOCITY = -400.0

var direction = 1

@onready var player_detect: RayCast2D = $PlayerDetect
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(_delta: float) -> void:
	animated_sprite_2d.play("default")
	if player_detect.is_colliding():
		var hit = player_detect.get_collider()
		if hit.is_in_group("player"):
			die()
	if is_on_wall():
		if direction == 1:
			direction =  -1
			animated_sprite_2d.flip_h = false
		elif direction == -1:
			direction = 1
			animated_sprite_2d.flip_h = true
	velocity = get_gravity()

	velocity.x = direction * SPEED

	move_and_slide()

func die():
	queue_free()
