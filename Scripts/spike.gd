extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

#func _on_body_entered(body) -> void:


func _on_body_entered(body: CharacterBody2D) -> void:
	if body.name == "Player":# Damages collided node if it is in player group (in other words if its the player)
		print("calling damage") 
		body.damage()
