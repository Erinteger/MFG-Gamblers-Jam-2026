extends Node2D

# Preloads all room scenes
const ELEVATOR = preload("uid://bxkl8skfgv5qh")
const TEMPROOM_1 = preload("uid://ijovjk4o1rjq")
const TEMPROOM_2 = preload("uid://bjidy7f8cbu0t")
const TEMPROOM_3 = preload("uid://nli5jqdaxfct")

# Room sizes in tILES
@export var room_width = 20
@export var room_height = 16

# Tile size in pixels
@export var tile_size = 64

# Difficulty and amount of rooms
var difficulty: int # rezerved
var amount_of_rooms: int

# Available rooms
var room_scenes = [TEMPROOM_1, TEMPROOM_2, TEMPROOM_3]


func _ready() -> void:
	randomize() # randomises seed
	amount_of_rooms = randi_range(1, 100) # gets random num between 1 and 100
	generate_floor(amount_of_rooms) # generates the rooms with that random num


func on_floor_change(new_difficulty): # sets new diffculty (rezerved)
	difficulty = new_difficulty


func generate_room(room_chosen, position_x):
	var room = room_scenes[room_chosen].instantiate() # inisiatises the preloaded room scene chosen
	add_child(room) # creates it as a child of mapgen
	room.position = Vector2(position_x, 0) # moves it to pos
	return room # returns


func generate_floor(amount_of_rooms):
	for i in range(amount_of_rooms):
		var room_position = i * room_width * tile_size # var to place it
		generate_room(randi_range(0, room_scenes.size() - 1),room_position) # gens room with vars to place it
