extends Node2D

@onready var death_screen = $HUD/Death_Screen
@onready var spawn_point = $Spawn_point
@onready var player = $Player

func _ready() -> void:
	death_screen.hide()
	
func _on_player_lostlife(lives: Variant) -> void:
	if lives > 0:
		death_screen.death(lives)
	else:
		death_screen.gameover()
	death_screen.show()
	await get_tree().create_timer(2).timeout # time death screen shows for
	# resetting player variables
	player.global_position = spawn_point.global_position
	player.health = 3
	player.current_state = player.States.FALLING
	
	death_screen.hide()
