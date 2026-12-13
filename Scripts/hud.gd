extends CanvasLayer

@onready var timer = $Timer # timer sprite
@onready var time_txt = $Timer/TimeText # timer text

func update_timer(time_left) -> void:
	#seperate mins and secs
	var rounded = roundi(time_left)
	var mins = roundi(rounded / 60)
	var secs = rounded - (mins * 60)
	
	#format correctly
	var mins_str = str(mins)
	var secs_str = str(secs)
	if len(mins_str) < 2:
		mins_str = ("0" + mins_str)
	if len(secs_str) < 2:
		secs_str = ("0" + secs_str)
	
	#set text
	time_txt.text = (mins_str + ":" + secs_str)
	
func time_up() -> void:
	timer.hide()
