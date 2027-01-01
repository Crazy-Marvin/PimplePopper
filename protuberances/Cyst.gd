class_name Cyst extends Protuberance

onready var _sprites: AnimatedSprite = get_parent().get_node("sprites")


func _init():
	_steps = ["needle", "handkerchief"]


func _show_progress(tool_name: String, amount: float) -> void:
	var last: int = _sprites.frames.get_frame_count("default") - 1
	if tool_name == "needle":
		_sprites.frame = int(clamp(amount * last, 1, last - 1))
	elif amount >= 1.0:
		_sprites.frame = last
