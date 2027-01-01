class_name Blackhead extends Protuberance

onready var _sprites: AnimatedSprite = $sprites


func _init():
	_steps = ["vapor", "comedone_extraction_tool", "handkerchief"]


func _show_progress(tool_name: String, amount: float) -> void:
	match tool_name:
		"vapor":
			if amount >= 1.0:
				_sprites.frame = 1
		"comedone_extraction_tool":
			var last: int = _sprites.frames.get_frame_count("default") - 1
			_sprites.frame = int(clamp(amount * last, 1, last))
		"handkerchief":
			_sprites.modulate.a = 1.0 - amount
