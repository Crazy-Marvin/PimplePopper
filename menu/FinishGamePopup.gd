extends Control

signal next_pressed
signal again_pressed
signal menu_pressed

onready var _title: TextureRect = $center/box/title
onready var _buttons: HBoxContainer = $center/box/buttons


func _ready():
	$center/box/buttons/next.connect("pressed", self, "_on_pressed", ["next_pressed"])
	$center/box/buttons/again.connect("pressed", self, "_on_pressed", ["again_pressed"])
	$center/box/buttons/menu.connect("pressed", self, "_on_pressed", ["menu_pressed"])


func start(has_next_level: bool) -> void:
	$center/box/buttons/next.visible = has_next_level
	modulate.a = 0.0
	visible = true
	# The finger may still be swiping, so the buttons only react after a moment.
	_set_disabled(true)
	var tween: SceneTreeTween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.5).set_delay(0.3)
	tween.tween_callback(self, "_set_disabled", [false])


func _set_disabled(disabled: bool) -> void:
	for b in _buttons.get_children():
		b.disabled = disabled


func _on_pressed(signal_name: String) -> void:
	_set_disabled(true)
	emit_signal(signal_name)
