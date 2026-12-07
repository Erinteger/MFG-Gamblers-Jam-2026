extends CharacterBody2D

const SPEED = 600.0
const JUMP_VELOCITY = -1000.0

var jumping = false
var finished_jump = false

var state = "idle" # unsure how many states there should be, should there be seperate for falling and idle? - Yes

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

func damage() -> void:
	if health > 0:
		health -= 1 # get damaging node to send its pos so we can give a specific knockback direction?
		print(health)
		if health == 0:
			ALstate = AliveDeadState.DEAD # death logic goes here
func heal() -> void:
	health += 1
