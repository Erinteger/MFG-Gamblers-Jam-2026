extends CharacterBody2D

const SPEED = 600.0
const JUMP_VELOCITY = -1500.0

var jumping = false
var finished_jump = false

var state = "idle" # unsure how many states there should be, should there be seperate for falling and idle?

var max_fall_modifier = -0.1
var current_fall_modifier = 0
var multAdd = -0.001 # how much is added to the jump modifier every frame that jump isnt pressed

var health = 3
	
func _physics_process(delta: float) -> void:
	# Add the gravity and stops jump
	if state != "dead": # change this to be list of states, instead of != "dead" (leftover from how I handled quitting in SA2D)
		if not is_on_floor():
			velocity += get_gravity() * delta
		else:
			jumping = false
			finished_jump = false
			current_fall_modifier = 0
			multAdd = -0.001

		# Handle jump. (probably needs full redo, doesn't use delta currently, oops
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
		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

		move_and_slide()
	else:
		velocity = Vector2(0, 0) # stops movemnt when dead
		print("dead!!!")

func damage() -> void:
	if health > 0:
		health -= 1 # get damaging node to send its pos so we can give a specific knockback direction?
		print(health)
		if health == 0:
			pass # death logic goes here
func heal() -> void:
	health += 1
