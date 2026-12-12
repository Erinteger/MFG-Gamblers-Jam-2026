extends CharacterBody2D

# vars for movement. mesured in pixels per second (assumed)
@export var SPEED = 600.0
var standard_speed = SPEED
@export var JUMP_VELOCITY = 1000.0
@export var grav_mod = 75
@export var base_resistance = 0.5
@export var air_resistance = 100
@export var dash_speed = 1500
var speed_modifier = 0 # manages momentum for dashing - currently unused

var current_resistance = base_resistance
var slippery = false
var can_dash = true
var generate = false # True once main menu is exited

# cyote and jump based varables
var jumping = false # if not jumping it will create gavity, else it is ether on the floor or in cyote time
@onready var cyote_timer = $Cyote_time
var canCoyote = false

#signal for health to come to the game menu
signal damagetaken(health)
signal lostlife(lives)

# alive dead state + health
enum States  { GROUNDED, DEAD, JUMPING, FALLING, COYOTE, DASHING, ATTACK }
var current_state = States.FALLING
var health = 3
var lives = 3
var score = 0
var current_respawn: Vector2

#animation handling
@onready var anisprite = $AnimatedSprite2D
@onready var death_anim = $DeathAnimation
@onready var dash_time: Timer = $Dash_time
@onready var dash_cooldown: Timer = $Dash_cooldown
@onready var dashparticles: GPUParticles2D = $Dashparticles

# sound initialisation

@onready var dash_sound = $Dash_sound
@onready var death_sound = $Death_sound

# attack variables
@onready var death_timer: Timer = $Death_timer
@onready var respawn_timer: Timer = $Respawn_timer
@onready var attack_timer = $Attack_timer
@onready var attack_box = $attack_hitbox/CollisionShape2D
@onready var attack_box_offset = attack_box.position.x # allows for moving the attack box to oposite side
#@onready var player_respawn: Marker2D = $Player_respawn
var can_attack = true

#----------------------
# state + movement
#----------------------

func _ready() -> void:
	dashparticles.hide()

func check_state() -> void: # Updates state depending on whether mole is grounded or can access coyote time
	if current_state != States.DASHING:
		if is_on_floor():
			current_state = States.GROUNDED
		elif canCoyote:
			current_state = States.COYOTE
			cyote_timer.start()
			canCoyote = false
		elif current_state == States.JUMPING and velocity.y >= 0:
			current_state = States.FALLING

func movement() -> void: # movement logic
	var direction = Input.get_axis("left", "right")

	#velocity.x = move_toward(velocity.x,0,SPEED/100)#/current_resistance) # handles slowdown when no button is pressed
	velocity.x = direction * SPEED
	
func jump() -> void: # jump logic
	if current_state == States.GROUNDED or current_state == States.COYOTE: # if is on the floor it will set velocity.y to jumpvel + velocity.y
		anisprite.play("Jump")
		canCoyote = false
		current_state = States.JUMPING
		velocity.y = 0 # cancels out gravity for coyote time
		velocity += Vector2(0,-JUMP_VELOCITY)

func gravity(delta) -> void:
	velocity += get_gravity() * delta

func _on_cyote_time_timeout() -> void: # called when coyote time ends
	if current_state == States.COYOTE: # stops coyote time once timer runs out
		current_state = States.FALLING
	
func _physics_process(delta: float) -> void:
	print(current_state == States.DEAD)
	if generate == true and current_state != States.DEAD:
		check_state()
		if velocity.x > 0: # Manages sprite facing direction
			anisprite.flip_h = false
			attack_box.position.x = attack_box_offset
		elif velocity.x < 0:
			anisprite.flip_h = true
			attack_box.position.x = -(attack_box_offset)
		
		# Movement
		
		
		if Input.is_action_just_pressed("jump"):
			jump()
		if current_state != States.DASHING:
			if not (current_state == States.JUMPING and Input.is_action_pressed("jump")) :#and (not current_state == States.DASHING): # This allows for variable jump height
				velocity += Vector2(0,get_gravity().y/grav_mod)
		if Input.is_action_just_pressed("dash"):
			dash()
		if current_state != States.DASHING:
			movement()
		if Input.is_action_just_pressed("attack") and current_state == States.GROUNDED and can_attack:
			attack()
		
		# Chaning stuff based on the current state (clamp amount, animations, resistance)
		
		match current_state:
			States.FALLING:
				gravity(delta)
				#velocity.x = clamp(velocity.x, -750,750)
				anisprite.play("Fall")
			States.COYOTE:
				gravity(delta) # coyote time is functionally the same as falling
				#velocity.x = clamp(velocity.x, -750,750)
				anisprite.play("Fall")
			States.JUMPING:
				gravity(delta)
				#velocity.x = clamp(velocity.x, -750,750)
				if velocity.x != 0:
					current_resistance = air_resistance
			States.DASHING:
				#velocity.x = clamp(velocity.x, -1500,1500)
				velocity.y = clamp(velocity.y, -1500, 1500)

				#velocity.y = 0 # stops player from falling when dashing
			States.GROUNDED:
				cyote_timer.stop() # ends coyote timer early if becoming grounded before it ends
				canCoyote = true
				if not can_dash and dash_cooldown.time_left == 0:
					dash_cooldown.start()
				#velocity.x = clamp(velocity.x, -600, 600)
				current_resistance = base_resistance
				if velocity.x != 0:
					anisprite.play("Run")
				else:
					anisprite.play("Idle")

		move_and_slide()

#----------------------
# dash
#----------------------

func _on_dash_time_timeout() -> void:
	if is_on_floor():
		current_state = States.GROUNDED
	else:
		current_state = States.FALLING
	
func _on_dash_cooldown_timeout() -> void:
	can_dash = true
	dashparticles.emitting = false
	dashparticles.hide()
	
func dash() -> void:
	if can_dash:
		can_dash = false
		dashparticle()
		current_state = States.DASHING
		dash_sound.play()
		
		var direction = Input.get_vector("left", "right", "up", "down")
		if velocity.x == 0 and not Input.is_action_pressed("up") and not Input.is_action_pressed("down"):
			direction.x = -1 if anisprite.flip_h else 1 
		velocity = direction.normalized() * dash_speed
		dash_time.start()
		
func dash_reset() -> void:
	dash_cooldown.start()
	
func dashparticle():
	dashparticles.show()
	dashparticles.restart()
	dashparticles.emitting = true

#----------------------
# death and attack
#----------------------

func attack() -> void:
	current_state = States.ATTACK
	can_attack = false
	anisprite.play("Attack")
	attack_box.disabled = false
	attack_timer.start()
	await attack_timer.timeout
	check_state()
	attack_box.disabled = true
	await get_tree().create_timer(0.25).timeout # attack cooldown
	can_attack = true

func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		body.die()


#Death/ damage logic
func damage() -> void:
	print("OW")
	current_state = States.DEAD
	dashparticles.hide()
	if health > 0 and respawn_timer.time_left == 0:
		health -= 1
		damagetaken.emit(health)
		#will add dammage direction eventually
		death_anim.play("Death")
		death_sound.play()
		anisprite.hide()
		if health == 0:
			lives -= 1
			Engine.time_scale = 0.5
			if lives >= 0:
				death_timer.start()
				print("lives lost")
		else:
			respawn_timer.start() #Starts the time where you slow down
					
func _on_damagetaken(health: Variant) -> void:
	Engine.time_scale = 0.5 # slows down time
	respawn_timer.start() # Replace with function body.
	anisprite.modulate = Color.RED # turns me guy red

func _on_respawn_timer_timeout() -> void:
	Engine.time_scale = 1 #sets speed back to normal
	anisprite.modulate = Color.WHITE # resets color
	position.x = current_respawn.x	# change this to player respawn
	position.y = current_respawn.y
	current_state = States.FALLING
	anisprite.show()
	
func _on_death_timer_timeout() -> void:
	Engine.time_scale = 1
	anisprite.modulate = Color.WHITE
	lostlife.emit(lives)
	print("death screen!")
	anisprite.show()

	
	
func heal() -> void:
	health += 1

func _on_hit_enemy(type: Variant) -> void:
	if type == "SQUISH":
		score+=3
		
func set_respawn_pos(pos: Vector2) -> void:
	current_respawn = pos

#----------------------
#signals
#----------------------

func _on_main_menu_generate() -> void:
	generate = true
