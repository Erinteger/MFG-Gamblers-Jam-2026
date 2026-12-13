extends Control

@onready var text = $LivesText
	
func gameover() -> void:
	show()


func _on_menu_button_pressed() -> void:
	get_tree().reload_current_scene()
