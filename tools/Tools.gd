class_name Tools extends Node2D

# One-finger controls for all tools. There are only two gestures: hold on the
# target or swipe over it. Releasing early never loses progress.

signal step_finished(tool_name)
signal wrong_tool(needed_tool)
signal touch_changed(is_touching)

# A finger is much bigger than a pimple, so the nearest target in reach counts.
const REACH: float = 90.0
# Share of the finger distance that two fingers have to close to finish a step.
const PINCH_SHARE: float = 0.4

# "hold": seconds on the target, "swipe": distance over the target,
# "area": treats everything in reach and not only the nearest target.
const GESTURES: Dictionary = {
	"hand": {"hold": 0.9},
	"vapor": {"hold": 1.5, "area": true},
	"comedone_extraction_tool": {"hold": 0.9},
	"needle": {"hold": 2.0},
	"anaesthetic": {"hold": 1.2},
	"cutter": {"swipe": 300.0},
	"suture": {"swipe": 600.0},
	"handkerchief": {"swipe": 160.0, "area": true},
}

onready var _ring: Node2D = $ring
onready var _steam: Particles2D = $steam
onready var _needle: AnimatedSprite = $needle
onready var _comedone: Sprite = $comedone
onready var _icon: Sprite = $icon
onready var _thread: Line2D = $thread
onready var _correct_sfx: AudioStreamPlayer = $correct_sfx
onready var _wrong_sfx: AudioStreamPlayer = $wrong_sfx

var active_tool: String = ""

# Position of every finger on the screen by touch index.
var _fingers: Dictionary = {}
var _is_touching: bool = false


static func is_swipe(tool_name: String) -> bool:
	return GESTURES[tool_name].has("swipe")


func select(tool_name: String, icon: Texture) -> void:
	active_tool = tool_name
	_icon.texture = icon
	_release_all()


func stop() -> void:
	select("", null)
	set_process_input(false)
	set_process_unhandled_input(false)


# Unfinished targets that need the given tool next.
func get_targets(tool_name: String) -> Array:
	var targets: Array = []
	for p in get_tree().get_nodes_in_group("protuberance"):
		if p.next_tool() == tool_name:
			targets.append(p)
	return targets


# New touches only count if no button took them.
func _unhandled_input(event):
	if event is InputEventScreenTouch and event.pressed:
		_fingers[event.index] = event.position
		_press()


# Moving and releasing have to be tracked everywhere, also above the buttons.
func _input(event):
	if event is InputEventScreenDrag and _fingers.has(event.index):
		var pinch: float = _get_finger_distance()
		var from: Vector2 = _fingers[event.index]
		_fingers[event.index] = event.position
		_move(from.distance_to(event.position), pinch - _get_finger_distance())
	elif event is InputEventScreenTouch and not event.pressed and _fingers.has(event.index):
		_fingers.erase(event.index)
		if _fingers.empty():
			_release_all()


func _notification(what):
	# The release event never arrives if the app loses the focus while touching.
	if what == NOTIFICATION_WM_FOCUS_OUT or what == NOTIFICATION_APP_PAUSED:
		if is_inside_tree() and _ring:
			_release_all()


func _process(delta):
	if _fingers.empty() or active_tool == "":
		return
	if not is_swipe(active_tool):
		_work(delta / GESTURES[active_tool]["hold"])
	if _fingers.empty():
		return
	_show_tool()


func _press() -> void:
	if not _is_touching:
		_is_touching = true
		emit_signal("touch_changed", true)
	var at: Vector2 = _get_touch_position()
	if active_tool != "" and not _get_targets_at(at, active_tool).empty():
		return
	var other: Array = _get_targets_at(at, "")
	if not other.empty():
		_wrong_sfx.play()
		emit_signal("wrong_tool", other[0].next_tool())


func _move(distance: float, pinch: float) -> void:
	if active_tool == "":
		return
	if is_swipe(active_tool):
		_work(distance / GESTURES[active_tool]["swipe"])
		if active_tool == "suture" and not _fingers.empty():
			_thread.add_point(_get_touch_position())
	elif active_tool == "hand" and pinch > 0.0:
		_work(pinch / ((_get_finger_distance() + pinch) * PINCH_SHARE))


func _work(amount: float) -> void:
	var tool_name: String = active_tool
	var finished: bool = false
	for t in _get_targets_at(_get_touch_position(), tool_name):
		if t.work(amount):
			finished = true
		if not GESTURES[tool_name].has("area"):
			break
	if finished:
		_correct_sfx.play()
		Input.vibrate_handheld(50)
		emit_signal("step_finished", tool_name)


func _release_all() -> void:
	_fingers.clear()
	_thread.clear_points()
	_steam.emitting = false
	for n in [_ring, _needle, _comedone, _icon]:
		n.visible = false
	if _is_touching:
		_is_touching = false
		emit_signal("touch_changed", false)


func _show_tool() -> void:
	var at: Vector2 = _get_touch_position()
	var targets: Array = _get_targets_at(at, active_tool)
	var progress: float = targets[0].get_progress() if not targets.empty() else 0.0
	_ring.visible = not targets.empty()
	if _ring.visible:
		_ring.show_progress(targets[0].get_target_position(), progress)
	
	# The instruments snap to the target, everything else follows the finger.
	var spot: Vector2 = targets[0].get_target_position() if not targets.empty() else at
	match active_tool:
		"vapor":
			_steam.position = at
			_steam.emitting = true
		"needle":
			_needle.visible = true
			_needle.position = spot
			_needle.frame = int(progress * (_needle.frames.get_frame_count("default") - 1))
		"comedone_extraction_tool":
			_comedone.visible = true
			_comedone.position = spot + Vector2(0, progress * 20.0)
		_:
			_icon.visible = true
			_icon.position = at


# Centre of two fingers for the hand, otherwise the first finger.
func _get_touch_position() -> Vector2:
	var points: Array = _fingers.values()
	if active_tool == "hand" and points.size() > 1:
		return (points[0] + points[1]) / 2.0
	return points[0]


func _get_finger_distance() -> float:
	var points: Array = _fingers.values()
	return points[0].distance_to(points[1]) if points.size() > 1 else 0.0


# Targets in reach, nearest first. An empty tool name returns all unfinished ones.
func _get_targets_at(at: Vector2, tool_name: String) -> Array:
	var found: Array = []
	for p in get_tree().get_nodes_in_group("protuberance"):
		var next: String = p.next_tool()
		if next == "" or (tool_name != "" and next != tool_name):
			continue
		var distance: float = at.distance_to(p.get_target_position())
		if distance <= max(REACH, p.get_target_radius()):
			found.append([distance, p])
	found.sort_custom(self, "_is_nearer")
	var targets: Array = []
	for f in found:
		targets.append(f[1])
	return targets


func _is_nearer(a: Array, b: Array) -> bool:
	return a[0] < b[0]
