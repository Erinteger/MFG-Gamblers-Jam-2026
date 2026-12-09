extends Node2D


signal hit(type)
# Preloads all room scenes

const TEMPROOM_1 = preload("uid://ijovjk4o1rjq")

const ELEVATOR_LEFT = preload("uid://nljjt62ikj8o")
const ELEVATOR_RIGHT = preload("uid://k5vjktgxfq8x")

# Room sizes in tILES
@export var room_width = 40
@export var room_height = 32

# Tile size in pixels
@export var tile_size = 64

# Difficulty and amount of rooms
var difficulty: int # rezerved
var amount_of_rooms: int

# Available rooms
var room_scenes = [TEMPROOM_1]


func _ready() -> void:
	pass
	#randomize() # randomises seed
	#amount_of_rooms = randi_range(1, 11) # gets random num between 1 and 11
	#generate_floor(amount_of_rooms) # generates the rooms with that random num

func generate_room(custom_room, room_chosen, position_x): # custom room is T or F, room chosen is defined by ran if custom room is F.
	if custom_room == true: # checks if custom room is T and then gens the custom room first
		if room_chosen == "left": # gens the left elevator
			var room = ELEVATOR_LEFT.instantiate() # inisiatises the preloaded room scene chosen
			add_child(room) # creates it as a child of mapgen
			room.position = Vector2(position_x, 0) # moves it to pos
			return room # returns this is reserved for enemy gen

		elif room_chosen == "right": # gens the right elevator
			var room = ELEVATOR_RIGHT.instantiate() # inisiatises the preloaded room scene chosen
			add_child(room) # creates it as a child of mapgen
			room.position = Vector2(position_x, 0) # moves it to pos
			return room # returns this is reserved for enemy gen
	else: # else it will generate a normal room
		var room = room_scenes[room_chosen].instantiate() # inisiatises the preloaded room scene chosen
		add_child(room) # creates it as a child of mapgen
		room.position = Vector2(position_x, 0) # moves it to pos
		return room # returns this is reserved for enemy gen


func generate_floor(amount_of_rooms):
	#debug
	#amount_of_rooms = 5
	#print(amount_of_rooms)
	#---------
	for i in range(amount_of_rooms): # i = room generating e.g i = 1 means it will generate room 1
		var room_position = i * room_width * tile_size # var to place it
		
		if i == 0: # placeds the first elevator 
			generate_room(true, "left", room_position)
		
		if i == amount_of_rooms - 1: # places the last elevator (NOTE: cam curently dose not work at the moment on this and i dont know why)
			generate_room(true, "right", room_position)
		
		if i != 0 and i != amount_of_rooms - 1: # gens the normal rooms
			generate_room(false ,randi_range(0, room_scenes.size() - 1),room_position) # gens room with vars to place it
			


func _on_temproom_1_hit(type: Variant) -> void:
	hit.emit(type)


#func _on_level_change_menu_diffcultyset(new_difficulty) -> void:
	#randomize() # randomises seed
	#amount_of_rooms = randi_range(1, 11) # gets random num between 1 and 11
	#generate_floor(amount_of_rooms) # generates the rooms with that random num


func _on_main_menu_generate() -> void:
	randomize() # randomises seed
	amount_of_rooms = randi_range(1, 11) # gets random num between 1 and 11
	generate_floor(amount_of_rooms) # generates the rooms with that random num
