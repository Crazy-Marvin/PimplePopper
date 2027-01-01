tool
extends Node2D

const white: Color = Color(1, 1, 1, 0.7)
const green: Color = Color(0.2, 0.9, 0.3, 0.7)

export(float, 1, 100) var radius: float = 1 setget set_radius

var _color: Color = white


func set_radius(value) -> void:
	radius = value
	update()


func set_color(c: Color) -> void:
	_color = c
	update()


func _draw():
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, _color, 2, true)
