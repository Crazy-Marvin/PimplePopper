extends Node2D
class_name BodyPart

signal bodypart_cleaned

const TARGET_MARGIN: float = 60.0

export(bool) var debug: bool = false

var protuberances: int = 0

func _ready():
	if not debug:
		_add_bodypart()
	var nodes = get_tree().get_nodes_in_group("protuberance")
	protuberances = nodes.size()
	for p in nodes:
		var error = p.connect("protuberance_cleaned", self, "_on_protuberance_cleaned")
		if error != OK:
			breakpoint

func _add_bodypart() -> void:
	var n: Node2D = Global.get_level()
	add_child(n)
	_keep_targets_visible(n)

# On narrow screens (4:3 tablets) the backgrounds are scaled by height and run
# past the right edge. Shift the level so that no target ends up off-screen.
func _keep_targets_visible(level: Node2D) -> void:
	var right_edge: float = get_viewport_rect().size.x - TARGET_MARGIN
	var max_x: float = 0.0
	for p in get_tree().get_nodes_in_group("protuberance"):
		max_x = max(max_x, get_target_position(p).x)
	if max_x > right_edge:
		level.position.x -= max_x - right_edge

# The origin of some protuberances is far away from what the player sees, the
# collision shape is always on the spot.
static func get_target_position(protuberance: Node2D) -> Vector2:
	for c in protuberance.get_children():
		if c is CollisionShape2D:
			return c.global_position
	return protuberance.global_position

func  _on_protuberance_cleaned() -> void:
	protuberances -= 1
	if protuberances == 0:
		emit_signal("bodypart_cleaned")
