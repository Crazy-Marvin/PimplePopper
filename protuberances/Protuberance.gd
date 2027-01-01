class_name Protuberance extends Area2D

# Base of everything that gets treated. A protuberance knows its treatment steps
# and which tool it needs next, the tools only add progress to the current step.

signal protuberance_cleaned

# Tool names in the order in which they are needed.
var _steps: Array = []
var _step: int = 0
var _progress: float = 0.0


func _ready():
	_set_hint_color(false)


# Returns the name of the tool that is needed next, "" if nothing is left to do.
func next_tool() -> String:
	return _steps[_step] if _step < _steps.size() else ""


func get_progress() -> float:
	return _progress


# Adds progress (0..1) to the current step. Returns true if that completed it.
func work(amount: float) -> bool:
	var tool_name: String = next_tool()
	if tool_name == "":
		return false
	_progress = min(_progress + amount, 1.0)
	_show_progress(tool_name, _progress)
	if _progress < 1.0:
		return false
	
	_step += 1
	_progress = 0.0
	update()
	if next_tool() == "":
		_set_hint_color(true)
		emit_signal("protuberance_cleaned")
	return true


# Where the player sees the protuberance. The origin of some of them is far
# away from the picture, the collision shape is always on the spot.
func get_target_position() -> Vector2:
	var shape: CollisionShape2D = _get_shape()
	return shape.global_position if shape else global_position


# Distance from the centre that still counts as a hit.
func get_target_radius() -> float:
	var shape: CollisionShape2D = _get_shape()
	if shape and shape.shape is RectangleShape2D:
		return (shape.shape.extents * shape.global_scale.abs()).length()
	if shape and shape.shape is CircleShape2D:
		return shape.shape.radius * abs(shape.global_scale.x)
	return 0.0


# Override: updates the picture for the given step.
func _show_progress(_tool_name: String, _amount: float) -> void:
	pass


func _get_shape() -> CollisionShape2D:
	for c in get_children():
		if c is CollisionShape2D:
			return c
	return null


func _set_hint_color(done: bool) -> void:
	var hint = find_node("circle_hint", true, false)
	if hint:
		hint.set_color(hint.green if done else hint.white)
