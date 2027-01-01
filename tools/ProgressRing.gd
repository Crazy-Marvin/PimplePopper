extends Node2D

# Shows around the finger how far the current step is.

const RADIUS: float = 62.0
const WIDTH: float = 9.0

var _progress: float = 0.0


func show_progress(at: Vector2, progress: float) -> void:
	position = at
	_progress = progress
	update()


func _draw():
	draw_arc(Vector2.ZERO, RADIUS, 0, TAU, 64, Color(0, 0, 0, 0.35), WIDTH + 4.0, true)
	if _progress > 0.0:
		draw_arc(Vector2.ZERO, RADIUS, -PI / 2, -PI / 2 + TAU * _progress, 64, Color(0.3, 0.9, 0.4), WIDTH, true)
