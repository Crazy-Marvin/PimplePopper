extends Node2D

# Animated hand that shows the next move: tap a button, hold or swipe.

enum Gesture {
	TAP,
	HOLD,
	SWIPE
}

const CYCLE: float = 1.8
const CAPTIONS: Dictionary = {
	Gesture.TAP: "K_GESTURE_TAP",
	Gesture.HOLD: "K_GESTURE_HOLD",
	Gesture.SWIPE: "K_GESTURE_SWIPE",
}

onready var _hand: Sprite = $hand
onready var _caption: Label = $caption

var _gesture: int = Gesture.TAP
var _button: Control = null
var _time: float = 0.0


func show_tap(button: Control) -> void:
	_button = button
	_start(Gesture.TAP)


func show_at(at: Vector2, swipe: bool) -> void:
	_button = null
	position = at
	_start(Gesture.SWIPE if swipe else Gesture.HOLD)


func _start(gesture: int) -> void:
	if not visible or gesture != _gesture:
		_time = 0.0
	_gesture = gesture
	_caption.text = CAPTIONS[gesture]
	visible = true


func _process(delta):
	if not visible:
		return
	_time = fmod(_time + delta, CYCLE)
	if _button:
		# The containers move the buttons after the first frame.
		position = _button.get_global_rect().get_center()
	
	var offset: Vector2 = Vector2.ZERO
	var t: float = _time / CYCLE
	match _gesture:
		Gesture.TAP:
			offset.y = 24.0 * (1.0 - _bump(t, 0.35, 0.15))
		Gesture.HOLD:
			offset.y = 24.0 * (1.0 - _bump(t, 0.55, 0.35))
		Gesture.SWIPE:
			offset.x = sin(t * TAU * 2.0) * 55.0
	_hand.position = offset
	_hand.modulate.a = clamp(min(t, 1.0 - t) * 8.0, 0.0, 1.0)
	_place_caption()
	update()


# 1 around "center", falls off to 0 outside of "width".
func _bump(t: float, center: float, width: float) -> float:
	return clamp((width + 0.1 - abs(t - center)) / 0.1, 0.0, 1.0)


func _place_caption() -> void:
	var view: Vector2 = get_viewport_rect().size
	var size: Vector2 = _caption.rect_size
	var at: Vector2 = position + Vector2(-size.x / 2.0, -size.y - 78.0)
	if _gesture == Gesture.TAP:
		var side: float = 75.0 if position.x < view.x / 2.0 else -75.0 - size.x
		at = position + Vector2(side, -size.y / 2.0)
	elif at.y < 10.0:
		at.y = position.y + 115.0
	at.x = clamp(at.x, 10.0, view.x - size.x - 10.0)
	_caption.rect_global_position = at


func _draw():
	if _gesture == Gesture.SWIPE:
		draw_line(Vector2(-55, 0), Vector2(55, 0), Color(1, 1, 1, 0.5), 8.0, true)
	elif _hand.position.y < 4.0:
		draw_arc(Vector2.ZERO, 30.0, 0, TAU, 40, Color(1, 1, 1, 0.9), 6.0, true)
