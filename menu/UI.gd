class_name UI extends Control

onready var _containers: Array = [$bottons_container, $scroll/tools]

# Returns true if the point is on a visible button. Only the buttons block the
# tools: the containers span the whole left and bottom edge, and several levels
# have targets there.
func is_inside_container(v: Vector2) -> bool:
	for c in _containers:
		for b in c.get_children():
			if b is Button and b.visible and b.get_global_rect().has_point(v):
				return true
	return false
