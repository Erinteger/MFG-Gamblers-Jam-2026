extends Control

@onready var level_change_menu: Control = $"."
@onready var accept: Button = $Crank/accept
@onready var crankbuttondown: Button = $Crank/Crankbuttondown
@onready var crankbuttonup: Button = $Crank/Crankbuttonup
@onready var crank_level_and_current_level: RichTextLabel = $"Crank/Crank level and current level"

signal diffcultyset

var Cranklevel: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	crank_level_and_current_level.append_text("Cranked to:" + str(Cranklevel)) # sets text of text label

func _physics_process(_delta: float) -> void:
	Cranklevel = clampi(Cranklevel, 0, 11)
	crank_level_and_current_level.clear()
	crank_level_and_current_level.append_text("Cranked to:" + str(Cranklevel)) # sets text of text label

#-------------------------
#button handling
#-------------------------

func _on_crankbuttondown_pressed() -> void: 
	Cranklevel -= 1

func _on_accept_pressed() -> void:
	diffcultyset.emit(Cranklevel)
	level_change_menu.release_focus()

func _on_crankbuttonup_pressed() -> void:
	Cranklevel += 1

#-------------------------
#player enters elevator
#-------------------------

func _on_elevator_left_playerentered() -> void: # on entering the left elevator
	pass

func _on_elevator_right_playerentered() -> void: # on entering the right elevator
	pass
