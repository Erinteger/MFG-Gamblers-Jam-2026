extends CharacterBody2D


@export var SPEED: int = 100
@export var JUMP_VELOCITY = -400.0

var direction = 1

@onready var player_detect: RayCast2D = $PlayerDetect
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_left: CollisionShape2D = $Area2D/Collision_left
@onready var collision_right: CollisionShape2D = $Area2D/Collision_right
@onready var hit_collision: CollisionShape2D = $Hit_player_area/Hit_collision
@onready var hit_player_offset = hit_collision.position.x # allows for moving the attack box to oposite side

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
			hit_collision.position.x = hit_player_offset
		elif direction == -1:
			direction = 1
			animated_sprite_2d.flip_h = true
			hit_collision.position.x = -(hit_player_offset)

	velocity = get_gravity()

	velocity.x = direction * SPEED

	move_and_slide()

func die():
<<<<<<< HEAD
	# prior death logic
=======
>>>>>>> a248cd802546f815c3a030f7f66973849a4ed667
	queue_free()







func _on_hit_player_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.damage()
