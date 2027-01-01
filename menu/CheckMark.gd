extends Control

# Green badge on levels that are already completed.


func _draw():
	var center: Vector2 = rect_size / 2.0
	var r: float = min(center.x, center.y)
	draw_circle(center, r, Color(0.19, 0.12, 0.14))
	draw_circle(center, r - 3.0, Color(0.3, 0.72, 0.35))
	var points: PoolVector2Array = [
		center + Vector2(-0.42, 0.05) * r,
		center + Vector2(-0.1, 0.38) * r,
		center + Vector2(0.45, -0.3) * r,
	]
	draw_polyline(points, Color.white, 4.0, true)
