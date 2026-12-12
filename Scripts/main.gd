extends Node2D

@onready var death_screen = $HUD/Death_Screen
@onready var spawn_point = $Spawn_point
@onready var player = $Player
@onready var rewind = $HUD/TextureRect
@onready var rewind_sound = $HUD/Rewind_sound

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
	if lives > 0:
		player.global_position = spawn_point.global_position
		player.health = 3
		player.current_state = player.States.FALLING

		death_screen.hide()
	else:
		get_tree().reload_current_scene()


func _on_player_damagetaken(health: Variant) -> void:
	if health != 0:
		rewind_sound.global_position = player.global_position
		print("this did a thingy")
		await get_tree().create_timer(1).timeout
		rewind.show()
		rewind_sound.play()
		await get_tree().create_timer(1).timeout
		rewind.hide()
		rewind_sound.stop()
