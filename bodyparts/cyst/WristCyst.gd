extends Node2D


func _ready():
	var bsize: Vector2 = $sprites.frames.get_frame("default", 0).get_size()
	var new_scale: float = get_viewport_rect().size.x / bsize.x
	
	scale = Vector2(new_scale, new_scale)
	
#	position.x = OS.window_size.x / 2.0
