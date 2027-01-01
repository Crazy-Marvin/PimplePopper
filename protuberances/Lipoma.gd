class_name Lipoma extends Protuberance

onready var _sheet: AnimatedSprite = $sheet

# Pictures per step, in the order of the sprite sheet.
export(int) var cut_frames: int = 5
export(int) var pressure_frames: int = 4
export(int) var suture_frames: int = 5


func _init():
	_steps = ["anaesthetic", "cutter", "hand", "suture"]


func _show_progress(tool_name: String, amount: float) -> void:
	match tool_name:
		"anaesthetic":
			# Redraw, so that the cutting line shows up afterwards.
			update()
		"cutter":
			_sheet.frame = int(amount * cut_frames)
		"hand":
			_sheet.frame = cut_frames + int(amount * pressure_frames)
		"suture":
			_sheet.frame = cut_frames + pressure_frames + int(amount * suture_frames)


# Dotted line that shows where to cut.
func _draw():
	if next_tool() != "cutter":
		return
	var shape: CollisionShape2D = $CollisionShape2D
	var height: float = shape.shape.extents.y * shape.scale.y
	for i in 10:
		draw_circle(shape.position + Vector2(0, lerp(-height, height, i / 9.0)), 5, Color(1, 0, 0, 0.5))
