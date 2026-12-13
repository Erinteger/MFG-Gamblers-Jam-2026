extends CanvasLayer

@onready var level_change_menu: CanvasLayer = $"."
@onready var accept: Button = $Crank/accept
@onready var crankbuttondown: Button = $Crank/Crankbuttondown
@onready var crankbuttonup: Button = $Crank/Crankbuttonup
@onready var crank_level_and_current_level: RichTextLabel = $"Crank/Crank level and current level"

signal diffcultyset(Cranklevel)

var Cranklevel: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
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

func _on_crankbuttonup_pressed() -> void:
	Cranklevel += 1


func _on_player_detector_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		level_change_menu.show()


func _on_player_detector_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		level_change_menu.hide()
