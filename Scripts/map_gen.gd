extends Node2D

signal hit(type) # Unused?
signal floor_time(amount_of_rooms)

# Preloads all rooms

# High entrance rooms
const HIGHENTR_1 = preload("uid://i47noyyhj1sk")
const HIGHENTR_2 = preload("uid://c02ypqsrti45q")
const HIGHENTR_3 = preload("uid://p04i5grjf70k")
const HIGHENTR_4 = preload("uid://cbjsmx8apgfj3")

# Middle entrance rooms
const MIDENTR_1 = preload("uid://cvuhmwy1fa42f")
const MIDENTR_2 = preload("uid://bpcsikyvqmgbs")

#low entrance rooms
const LOWENTR_1 = preload("uid://4k77r4q41iai")
const LOWENTR_2 = preload("uid://dd2bgs6pbm6ph")

# maze rooms
const MAZE_1 = preload("uid://bmwi4lg2fsd0e")
const MAZE_2 = preload("uid://djih4okujqiih")
const MAZE_3 = preload("uid://dw8j1dyf660tb")
const MAZE_4 = preload("uid://w1mawu2sd2q0")
const MAZE_5 = preload("uid://ujp045h354h7")

# Tristan
const TRISTAN = preload("uid://dhtijjgm55cwr")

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
var room_scenes = [
HIGHENTR_1, HIGHENTR_2, HIGHENTR_3, HIGHENTR_4,# High entrance
MIDENTR_1, MIDENTR_2,# Mid entrance
LOWENTR_1, LOWENTR_2, # Low entrance
MAZE_1, MAZE_2, MAZE_3, MAZE_4, MAZE_5,# Maze
TRISTAN # Tristan
]

var room_diffculty = [ # need to give a proper difficulty for each room
2, 4, 3, 6,# High entrance
5, 0,# Mid entrance
1, 5,# Low entrance
1, 6, 4, 1, 3,# Maze
1 # Tristan
]
#------------------
# generation
#------------------

func get_random_room() -> int:
	var weights = []
	var total_weight = 0.0
	for room_difficulty in room_diffculty:
		var distance = abs(room_difficulty - difficulty)
		var weight = 1.0 / (distance + 1.0)
		weights.append(weight)
		total_weight += weight
	if weights.is_empty():
		return -1
	var random_weight = randf() * total_weight
	for i in range(weights.size()):
		random_weight -= weights[i]
		if random_weight <= 0:
			return i
	return weights.size() - 1

func generate_room(custom_room, room_chosen, position_x):
	var room
	if custom_room == true:
		if room_chosen == "left": # creates left elevator
			room = ELEVATOR_LEFT.instantiate()
		elif room_chosen == "right": # creates right elevator
			room = ELEVATOR_RIGHT.instantiate()
	else: # does every other room
		room = room_scenes[room_chosen].instantiate()
	add_child(room)
	room.position = Vector2(position_x, 0)
	generated_rooms.append(room)
	return room

func generate_floor(amount_of_rooms):
	clear_rooms()
	var previous_room = generate_room(true, "left", 0) # creates the left elevator for first room gen
	var previous_room_type = -1
	for i in range(1, amount_of_rooms + 1): 
		var chosen_room = get_random_room() # gets the chosen room
		while chosen_room == previous_room_type: # checks if the room type is the same as the last one and if it is trys again
			chosen_room = get_random_room()
		var room = room_scenes[chosen_room].instantiate() #creates the room
		add_child(room) # adds it as child of map gen
		# line up doors
		var previous_door = previous_room.get_node("DoorRight")
		var next_door = room.get_node("DoorLeft")
		room.position = previous_room.position + previous_door.position - next_door.position
		generated_rooms.append(room)
		previous_room = room # sets the prev room NODE
		previous_room_type = chosen_room # sets the prev room TYPE
	# Generate right elevator
	var right_room = ELEVATOR_RIGHT.instantiate()
	add_child(right_room)
	var previous_door = previous_room.get_node("DoorRight")
	var next_door = right_room.get_node("DoorLeft")
	right_room.position = previous_room.position + previous_door.position - next_door.position
	generated_rooms.append(right_room)

#------------------
# difculty and calling gen
#------------------

func _on_level_change_menu_diffcultyset(new_difficulty) -> void:
	difficulty = new_difficulty
	randomize() # randomises seed
	amount_of_rooms = randi_range(1, 11) # gets random num between 1 and 11
	floor_time.emit(amount_of_rooms) # yo dare move this signal to wherever it needs to be called in floor gen logic
	generate_floor(amount_of_rooms) # generates the rooms with that random num

func _on_main_menu_generate() -> void:
	difficulty = 0
	randomize() # randomises seed
	amount_of_rooms = randi_range(15, 20) # gets random num between 1 and 11
	floor_time.emit(amount_of_rooms)
	generate_floor(amount_of_rooms) # generates the rooms with that random num

#------------------
# other
#------------------

func _on_temproom_1_hit(type: Variant) -> void:
	hit.emit(type) # passes singal

func clear_rooms():
	for room in generated_rooms: # gets every room in the generated room array that is full of node 2Ds
		room.free() # frees them (deletes) from the scene tree
	generated_rooms.clear() # empties generateed rooms
