extends Control

@onready var chart = $Chart
@onready var update = $Chart/Update

@export var assets = 0
var value = 1000

var function: Function

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update.start()
	
	var x: Array = [0]
	var y: Array = [value]
	
	var cp: ChartProperties = ChartProperties.new()
	cp.x_label = "Time"
	cp.y_label = "Money"
	cp.x_scale = 10
	
	function = Function.new(
		x, y, "stock market",
		{
			color = Color(0.0, 0.568, 0.0, 1.0),
			type = Function.Type.LINE,
			interpolation = Function.Interpolation.LINEAR
		}
	)

	chart.plot([function], cp)

func _on_update_timeout() -> void:
	pass # Replace with function body.
