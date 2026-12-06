extends CharacterBody2D

const SPEED = 550.0
const JUMP_VELOCITY = -1000.0

var jumping = false
var finished_jump = false

var state = "idle" # unsure how many states there should be, should there be seperate for falling and idle? - Yes

var max_fall_modifier = -0.1
var current_fall_modifier = 0
var multAdd = -0.001 # how much is added to the jump modifier every frame that jump isnt pressed

enum AliveDeadState  { ALIVE, DEAD }
var ALstate = AliveDeadState.ALIVE

var health = 3

@export var grav_mod = 75
@export var sliperyness = 10


@onready var cyote_timer = $"Cyote_time"
@onready var anisprite = $AnimatedSprite2D

func jump():
	if is_on_floor():
		print("jump")
		velocity += Vector2(0,JUMP_VELOCITY)
	if not is_on_floor() and cyote_timer.time_left>0:
		print(cyote_timer.time_left)
		velocity.y = 0
		print("Cyote jump")
		velocity += Vector2(0,JUMP_VELOCITY)
	cyote_timer.stop()
	
	

func _physics_process(delta: float) -> void:
	#print(cyote_timer.time_left)
	if ALstate != AliveDeadState.DEAD:
		if (not is_on_floor()) or (cyote_timer.time_left>0):
			velocity += get_gravity() * delta
		else:
			cyote_timer.start()
		if not is_on_floor():
			jumping = false
		if Input.is_action_pressed("up"):
			#cyote_timer.stop()
			jumping = true
			jump()
		if not jumping:
			velocity += Vector2(0,get_gravity().y/grav_mod)
		
		var direction = Input.get_axis("left","right")
		if direction:
			velocity.x = direction * SPEED
			if direction>0:
				anisprite.play("Run")
				anisprite.flip_h = false
			elif direction<0:
				anisprite.play("Run")
				anisprite.flip_h = true
		else:
			velocity.x = move_toward(velocity.x,0,SPEED/sliperyness)
		if velocity.x == 0:
			anisprite.play("Idle")
			
		
		
		move_and_slide()
	## Add the gravity and stops jump
	#if state != "dead": # change this to be list of states, instead of != "dead" (leftover from how I handled quitting in SA2D)
		#if not is_on_floor():
			#velocity += get_gravity() * delta
		#else:
			#jumping = false
			#finished_jump = false
			#current_fall_modifier = 0
			#multAdd = -0.001
#
		## Handle jump. (probably needs full redo, doesn't use delta currently, oops
		#if (not Input.is_action_pressed("up") and  (jumping or finished_jump)) or velocity.y > 0:
			#if not finished_jump:
				#finished_jump = true
				#velocity.y = 0
			#velocity.y += current_fall_modifier * (JUMP_VELOCITY * 2)
			#if current_fall_modifier > max_fall_modifier:
				#current_fall_modifier += multAdd
				#multAdd += -0.0001
		#elif jumping and finished_jump == false:
			#velocity.y += max_fall_modifier * (JUMP_VELOCITY / 3)
				#
		#if Input.is_action_just_pressed("up") and is_on_floor():
			#jumping = true
			#velocity.y += JUMP_VELOCITY
#
		## Get the input direction and handle the movement/deceleration.
		#var direction := Input.get_axis("left", "right")
		#if direction:
			#velocity.x = direction * SPEED
		#else:
			#velocity.x = move_toward(velocity.x, 0, SPEED)
#
		#move_and_slide()
	#else:
		#velocity = Vector2(0, 0) # stops movemnt when dead
		#print("dead!!!")

func damage() -> void:
	if health > 0:
		health -= 1 # get damaging node to send its pos so we can give a specific knockback direction?
		print(health)
		if health == 0:
			ALstate = AliveDeadState.DEAD # death logic goes here
func heal() -> void:
	health += 1
