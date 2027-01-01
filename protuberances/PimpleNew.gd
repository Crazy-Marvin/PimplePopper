class_name PimpleNew extends Protuberance

onready var _animated_sprite: AnimatedSprite = $AnimatedSprite

export(int) var normal_frames: int = 1


func _init():
	_steps = ["hand", "handkerchief"]


func _show_progress(tool_name: String, amount: float) -> void:
	if tool_name == "hand":
		_animated_sprite.frame = int(amount * normal_frames)
	elif amount >= 1.0:
		_animated_sprite.frame = _animated_sprite.frames.get_frame_count("default") - 1
