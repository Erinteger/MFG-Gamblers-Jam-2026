extends CharacterBody2D

# vars for movement. mesured in pixels per second (assumed)
@export var SPEED = 600.0
@export var JUMP_VELOCITY = 1000.0
@export var grav_mod = 75
@export var sliperyness = 10

# cyote and jump baced varables
var jumping = false # if not jumping it will create gavity, else it is ether on the floor or in cyote time
@onready var cyote_timer = $"Cyote_time"

#signal for health to com to game menu
signal damagetaken(health)

# alive dead state + health
enum States  { IDLE, DEAD, JUMPING }
var Current_state = States.IDLE
var health = 3

#animation handling
@onready var anisprite = $AnimatedSprite2D

 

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
	if is_on_floor(): # if is on the floor it will set velocity.y to jumpvel + velocity.y 
		velocity += Vector2(0,-JUMP_VELOCITY)
	if not is_on_floor() and cyote_timer.time_left>0: # does the same for cyote time and cancles gravty
		velocity.y = 0
		velocity += Vector2(0,-JUMP_VELOCITY)
	cyote_timer.stop() # stops timer as to not run in background and to stop repeated 
	
func _physics_process(delta: float) -> void:
	
	if Current_state != States.DEAD:
		if (not is_on_floor()) or (cyote_timer.time_left>0): # checks if cyote time is not 0 and not on floor then will aply grav, else cyote
			velocity += get_gravity() * delta
		else:
			cyote_timer.start()
			
		if not is_on_floor(): # what the FUCK DOES THIS DO - I DON'T KNOW IT WAS A REMENANT FROM ERINS OLD CODE THAT I DIDNT WANT TO BREAK ANYTHING
			Current_state = States.IDLE
			
		if Input.is_action_just_pressed("up"): # calls jump on control "up"
			Current_state = States.JUMPING
			jump()
			
		if Current_state != States.JUMPING and (not Input.is_action_pressed("up")): # This allows for variable jump height
			velocity += Vector2(0,get_gravity().y/grav_mod)
		
		var direction = Input.get_axis("left","right") # gets axis for sprite direction
		if direction:
			velocity.x = direction * SPEED
			if direction>0:
				anisprite.play("Run")
				anisprite.flip_h = false
			elif direction<0:
				anisprite.play("Run")
				anisprite.flip_h = true
		else:
			velocity.x = move_toward(velocity.x,0,SPEED/sliperyness) # handles slowdown when no button is pressed
		if velocity.x == 0: # plays idle when velocty.x 
			anisprite.play("Idle")
			
		move_and_slide()
