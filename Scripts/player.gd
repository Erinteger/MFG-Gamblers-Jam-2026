extends CharacterBody2D

# vars for movement. mesured in pixels per second (assumed)
@export var SPEED = 600.0
@export var JUMP_VELOCITY = 1000.0
@export var grav_mod = 75
@export var base_resistance = 10
var current_resistance = base_resistance
# cyote and jump baced varables
var jumping = false # if not jumping it will create gavity, else it is ether on the floor or in cyote time
@onready var cyote_timer = $"Cyote_time"

#signal for health to com to game menu
signal damagetaken(health)

# alive dead state + health
enum States  { IDLE, DEAD, JUMPING, WALKING, DASHING, DASH_CHARGE }
var Current_state = States.IDLE
var health = 3

#animation handling
@onready var anisprite = $AnimatedSprite2D
@onready var dash_time: Timer = $Dash_time


 

#---------------------------------
# damage health and DEATH
#---------------------------------

func damage() -> void:
	if health > 0:
		health -= 1 
		damagetaken.emit(health)
		#will add dammage direction eventually
		if health == 0:
			Current_state = States.DEAD # death logic goes here

func heal() -> void:
	health += 1
#---------------------------------
# main pysics prosses and movement
#---------------------------------
func jump():
	anisprite.play("Jump_start")
	if is_on_floor(): # if is on the floor it will set velocity.y to jumpvel + velocity.y 
		velocity += Vector2(0,-JUMP_VELOCITY)
	if not is_on_floor() and cyote_timer.time_left>0: # does the same for cyote time and cancles gravty
		velocity.y = 0
		velocity += Vector2(0,-JUMP_VELOCITY)
	cyote_timer.stop() # stops timer as to not run in background and to stop repeated 
	
func _physics_process(delta: float) -> void:
	print(velocity.x)
	if Current_state != States.DEAD:
		if ((not is_on_floor()) or (not cyote_timer.time_left>0)): # checks if cyote time is not 0 and not on floor then will aply grav, else cyote
			velocity += get_gravity() * delta
		else:
			cyote_timer.start()
			
		if not is_on_floor(): 
			#Current_state = States.IDLE
			if Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				current_resistance = 100
			else:
				current_resistance = base_resistance
		else:
			if velocity.x == 0:
				Current_state = States.IDLE
			elif Current_state != States.DASHING:
				Current_state = States.WALKING
			current_resistance = base_resistance
					
		if Input.is_action_just_pressed("up"): # calls jump on control "up"
			Current_state = States.JUMPING
			jump()
		if not (Current_state == States.JUMPING and Input.is_action_pressed("up")): # This allows for variable jump height
			velocity += Vector2(0,get_gravity().y/grav_mod)
		
		
		
		
		
		var direction = Input.get_axis("left","right") # gets axis for sprite direction
		if Input.is_action_pressed("dash"):
			
			Current_state = States.DASHING
			velocity.x += 0.0001 * direction
			print("Dash")
		if direction:
			velocity.x += direction * SPEED
			if direction>0:
				#if Current_state != States.JUMPING or Current_state != States.DASHING:
					#anisprite.play("Run")
				anisprite.flip_h = false
			elif direction<0:
				#anisprite.play("Run")
				anisprite.flip_h = true
		#print(velocity.x)
		#print(SPEED)
		#print(current_resistance)
		velocity.x = move_toward(velocity.x,0,SPEED/current_resistance) # handles slowdown when no button is pressed
		
			
		match Current_state:
			States.IDLE:
				anisprite.play("Idle")
			States.DEAD:
				var temp = clamp(velocity.x, -0.01, 0.01)
				velocity.x = temp
			States.JUMPING:
				var temp = clamp(velocity.x, -750,750)
				velocity.x = temp
			States.DASHING:
				var temp = clamp(velocity.x, -1000, 1000)
				velocity.x = temp
			States.WALKING:
				anisprite.play("Run")
				var temp = clamp(velocity.x, -600, 600)
				velocity.x = temp
			States.DASH_CHARGE:
				velocity = Vector2(0,0)
		move_and_slide()
