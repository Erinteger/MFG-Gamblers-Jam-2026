extends Control
@onready var healthlabel: RichTextLabel = $RichTextLabel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	healthlabel.show()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_player_damagetaken(health: Variant) -> void:
	print("damage taken")
	healthlabel.clear()
	healthlabel.append_text("Health:" + str(health) + "/3")
