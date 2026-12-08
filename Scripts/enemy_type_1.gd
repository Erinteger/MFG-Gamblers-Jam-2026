extends CharacterBody2D


@export var SPEED = 69.0
@export var JUMP_VELOCITY = -400.0

var direction = 1
@onready var player_detect: RayCast2D = $PlayerDetect

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@onready var ray_left: RayCast2D = $RayLeft
@onready var ray_right: RayCast2D = $RayRight

signal hit(type)

func _physics_process(delta: float) -> void:
	if player_detect.is_colliding():
		hit.emit("SQUISH")
		print("Hit by player")
	if ray_right.is_colliding():
		animated_sprite_2d.flip_h = false
		direction = -1
	elif ray_left.is_colliding():
		animated_sprite_2d.flip_h = true
		direction = 1
		print(velocity.x)
	velocity = get_gravity()
		
	velocity.x = direction * SPEED

	move_and_slide()
