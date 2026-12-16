extends Node2D

@onready var HUD = $HUD
@onready var death_screen = $HUD/Death_Screen
@onready var spawn_point = $Spawn_point
@onready var player = $Player
@onready var rewind = $HUD/TextureRect
@onready var rewind_sound = $HUD/Rewind_sound
@onready var floor_timer = $Floor_timer
@onready var entity = preload("uid://b8kfxdcf7skt8")

signal playerposupdate(pos: Vector2)

var money: float = 0.0
var current_floor_time: int = 0 # should be updated by map gen based on how many rooms generated for the floor
var time_bonus: float = 200.0
var time_up = false

func _ready() -> void:
	floor_timer.wait_time = 70
	floor_timer.start()
	
func _process(_delta: float) -> void:
	playerposupdate.emit(player.global_position)
	HUD.update_timer(floor_timer.time_left)
	
func _on_player_damagetaken() -> void:
	rewind_sound.global_position = player.global_position
	await get_tree().create_timer(1).timeout
	rewind.show()
	rewind_sound.play()
	await get_tree().create_timer(1).timeout
	rewind.hide()
	rewind_sound.stop()

func _on_player_killedenemy() -> void:
	money += 6.99

func calc_floor_money() -> Array: # calculate extra money bonuses for time and kills
	var bonus: float = 240.0
	var hitCost = player.hitsTaken * 20
	var timeLeft: int = roundi(floor_timer.time_left)
	
	bonus ++ time_bonus * (timeLeft / current_floor_time)
	var debt = bonus < 0
	money += bonus
	
	return [hitCost, timeLeft, debt] # return to elevator menu to be displayed?

func floor_start() -> void:
	floor_timer.wait_time = current_floor_time
	floor_timer.start()

func calc_floor_time(amount_of_rooms: Variant) -> void:
	current_floor_time = 15 * amount_of_rooms

func _on_floor_timer_timeout() -> void:
	await get_tree().create_timer(1).timeout
	time_up = true
	HUD.time_up()
	player.time_up = true
	var entity_instance = entity.instantiate()
	add_child(entity_instance)
	entity_instance.global_position = Vector2(0, 0)

func run_over() -> void:
	death_screen.gameover()
