extends CharacterBody2D

const SPEED = 600.0
const JUMP_VELOCITY = -1500.0

var jumping = false
var finished_jump = false

var dead = false

var max_fall_modifier = -0.1
var current_fall_modifier = 0
var multAdd = -0.001
	
func _physics_process(delta: float) -> void:
	# Add the gravity and stops jump
	if dead == false:
		if not is_on_floor():
			velocity += get_gravity() * delta
		else:
			jumping = false
			finished_jump = false
			current_fall_modifier = 0
			multAdd = -0.001

		# Handle jump.
		if (not Input.is_action_pressed("up") and (jumping or finished_jump)) or velocity.y > 0:
			if not finished_jump:
				finished_jump = true
				velocity.y = 0
			velocity.y += current_fall_modifier * (JUMP_VELOCITY * 2)
			if current_fall_modifier > max_fall_modifier:
				current_fall_modifier += multAdd
				multAdd += -0.0001
		elif jumping and finished_jump == false:
			velocity.y += max_fall_modifier * (JUMP_VELOCITY / 3)
				
		if Input.is_action_just_pressed("up") and is_on_floor():
			jumping = true
			velocity.y += JUMP_VELOCITY

		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

		move_and_slide()
	else:
		velocity = Vector2(0, 0)
		print("dead!!!")
