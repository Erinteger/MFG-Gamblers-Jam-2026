extends Control

@onready var accept: Button = $Crank/accept
@onready var crankbuttondown: Button = $Crank/Crankbuttondown
@onready var crankbuttonup: Button = $Crank/Crankbuttonup
@onready var crank_level_and_current_level: RichTextLabel = $"Crank/Crank level and current level"

signal diffcultyset

var Cranklevel: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	crank_level_and_current_level.append_text("Cranked to:" + str(Cranklevel)) # sets text of text label

func _physics_process(delta: float) -> void:
	Cranklevel = clampi(Cranklevel, 1,10)
#-------------------------
#button handling
#-------------------------

func _on_crankbuttondown_pressed() -> void: 
	Cranklevel -= 1
	crank_level_and_current_level.clear()
	crank_level_and_current_level.append_text("Cranked to:" + str(Cranklevel)) # sets text of text label

func _on_accept_pressed() -> void:
	diffcultyset.emit(Cranklevel)

func _on_crankbuttonup_pressed() -> void:
	Cranklevel += 1
	crank_level_and_current_level.clear()
	crank_level_and_current_level.append_text("Cranked to:" + str(Cranklevel)) # sets text of text label

#-------------------------
#player enters elevator
#-------------------------

func _on_elevator_left_playerentered() -> void: # on entering the left elevator
	pass

func _on_elevator_right_playerentered() -> void: # on entering the right elevator
	pass
