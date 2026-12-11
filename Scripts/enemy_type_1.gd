extends CharacterBody2D


@export var SPEED: int = 100
@export var JUMP_VELOCITY = -400.0

var direction = 1

@onready var player_detect: RayCast2D = $PlayerDetect

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

signal hit(type)

func _physics_process(_delta: float) -> void:
	animated_sprite_2d.play("default")
	if player_detect.is_colliding():
		hit.emit("SQUISH")
	if is_on_wall():
		if direction == 1:
			direction =  -1
			animated_sprite_2d.flip_h = false
		elif direction == -1:
			direction = 1
			animated_sprite_2d.flip_h = true
	if player_detect.is_colliding():
		print("Squashed")
	velocity = get_gravity()

	velocity.x = direction * SPEED

	move_and_slide()

func die():
	# prior death logic
	
	queue_free()
