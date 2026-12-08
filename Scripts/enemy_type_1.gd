extends CharacterBody2D


@export var SPEED = 69.0
@export var JUMP_VELOCITY = -400.0

var direction = 1
@onready var ray_right: RayCast2D = $Rays/RayCastRight
@onready var ray_left: RayCast2D = $Rays/RayCastLeft
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(delta: float) -> void:
	if is_on_wall():
		if animated_sprite_2d.flip_h:
			animated_sprite_2d.flip_h = false
			direction = 1
		else:
			animated_sprite_2d.flip_h = true
			direction = -1
	print(velocity.x)
	velocity = get_gravity()
		
	velocity.x = direction * SPEED

	move_and_slide()
