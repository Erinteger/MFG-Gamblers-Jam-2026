extends Node2D

signal hit(type)

# Preloads all room scenes
const TEMPROOM_1 = preload("uid://ijovjk4o1rjq")
const TEMPROOM_2 = preload("uid://bjidy7f8cbu0t")
const TEMPROOM_3 = preload("uid://nli5jqdaxfct")
const TEMPROOM_4 = preload("uid://dpiafobxpffbu")
const TEMPROOM_5 = preload("uid://b5qxw1b3sltkp")

const ELEVATOR_LEFT = preload("uid://nljjt62ikj8o")
const ELEVATOR_RIGHT = preload("uid://k5vjktgxfq8x")

# Room sizes in tiles
@export var room_width = 40
@export var room_height = 32
# Tile size in pixels
@export var tile_size = 64

# Difficulty and amount of rooms
var difficulty: int # rezerved
var amount_of_rooms: int
var generated_rooms: Array[Node2D] = []

# Available rooms and diffculty (diffculty is weights for generation) (arrays are linked index 0 for room scenes and index 0 in room diffculty tell the code the room and its diffculty)
var room_scenes = [TEMPROOM_1, TEMPROOM_2, TEMPROOM_3, TEMPROOM_4, TEMPROOM_5]
var room_diffculty = [0,2,11,1,1] 

#------------------
# generation
#------------------

func get_random_room() -> int: # gets room by weigts
	var weights = []
	var total_weight = 0.0
	for room_difficulty in room_diffculty:
		var distance = abs(room_difficulty - difficulty)# Calculate distance from selected difficulty
		var weight = 1.0 / (distance + 1.0)# Closer difficulties receive higher weights
		weights.append(weight)
		total_weight += weight
	var random_weight = randf() * total_weight# Generate a random number within total weight
	for i in range(weights.size()):# Select a room based on its weight
		random_weight -= weights[i]
		if random_weight <= 0:
			return i
	return 0

func generate_room(custom_room, room_chosen, position_x):
	var room
	if custom_room == true:
		if room_chosen == "left":
			room = ELEVATOR_LEFT.instantiate()
		elif room_chosen == "right":
			room = ELEVATOR_RIGHT.instantiate()
	else:
		room = room_scenes[room_chosen].instantiate()
	add_child(room)
	room.position = Vector2(position_x, 0)
	generated_rooms.append(room)
	return room

func generate_floor(amount_of_rooms):
	clear_rooms()
	generate_room(true, "left", 0)# Always generate the left elevator
	for i in range(1, amount_of_rooms + 1):# Generate normal rooms between the elevators
		var room_position = i * room_width * tile_size
		var chosen_room = get_random_room()
		generate_room(false, chosen_room, room_position)
	var right_position = (amount_of_rooms + 1) * room_width * tile_size# Always generate the right elevator
	generate_room(true, "right", right_position)

#------------------
# difculty and calling gen
#------------------

func _on_level_change_menu_diffcultyset(new_difficulty) -> void:
	difficulty = new_difficulty
	randomize() # randomises seed
	amount_of_rooms = randi_range(1, 11) # gets random num between 1 and 11
	generate_floor(amount_of_rooms) # generates the rooms with that random num

func _on_main_menu_generate() -> void:
	difficulty = 0
	randomize() # randomises seed
	amount_of_rooms = randi_range(1, 11) # gets random num between 1 and 11
	generate_floor(amount_of_rooms) # generates the rooms with that random num

#------------------
# other
#------------------

func _on_temproom_1_hit(type: Variant) -> void:
	hit.emit(type)

func clear_rooms():
	for room in generated_rooms:
		print("clear:",room)
		room.free()
	generated_rooms.clear()
