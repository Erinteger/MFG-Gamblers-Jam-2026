extends Node2D

signal hit(type)

# Preloads all rooms

# High entrance rooms
const HIGHENTR_1 = preload("uid://i47noyyhj1sk")

#low entrance rooms
const LOWENTR_1 = preload("uid://4k77r4q41iai")

# maze rooms
const MAZE_1 = preload("uid://bmwi4lg2fsd0e")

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
var room_scenes = [HIGHENTR_1, LOWENTR_1, MAZE_1]
var room_diffculty = [0, 0, 0] 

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
	for i in range(1, amount_of_rooms + 1): 
		var chosen_room = get_random_room() # gets the chosen room
<<<<<<< HEAD
		var room = room_scenes[chosen_room].instantiate() #creates the room (0 needs to be replaced with chosen room when there are more room types)
=======
		var room = room_scenes[2].instantiate() #creates the room
>>>>>>> fdc7b2d9c062a1c33e6b1d292caf7a51e0be01eb
		add_child(room) # adds it as child of map gen
		# line up doors
		var previous_door = previous_room.get_node("DoorRight")
		var next_door = room.get_node("DoorLeft")
		room.position = previous_room.position + previous_door.position - next_door.position
		generated_rooms.append(room)
		previous_room = room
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
	hit.emit(type) # passes singal

func clear_rooms():
	for room in generated_rooms: # gets every room in the generated room array that is full of node 2Ds
		room.free() # frees them (deletes) from the scene tree
	generated_rooms.clear() # empties generateed rooms
