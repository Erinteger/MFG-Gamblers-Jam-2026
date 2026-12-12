extends Control

@onready var text = $LivesText
@onready var mole = $TextureRect

func death(lives) -> void:
	text.offset_transform_position.x = 100
	mole.show()
	text.clear()
	text.append_text("Lives: " + str(lives))
	
func gameover() -> void:
	text.offset_transform_position.x = 0
	mole.hide()
	text.clear()
	text.append_text("GAME OVER")
