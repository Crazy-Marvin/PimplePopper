class_name UI extends Control

# Narrow toolbar next to the body part. It moves to the side with fewer targets,
# so that no button covers a pimple.

signal tool_selected(tool_name, icon)
signal help_pressed
signal exit_pressed

const ToolSlotScene: PackedScene = preload("res://menu/ToolSlot.tscn")
const MARGIN: float = 12.0

const TOOLS: Dictionary = {
	"hand": ["K_HAND_TOOL", preload("res://assets/styles/icons/four.png")],
	"handkerchief": ["K_HANDKERCHIEF_TOOL", preload("res://assets/styles/icons/handkerchief (1).png")],
	"vapor": ["K_VAPOR_TOOL", preload("res://assets/styles/icons/condensation.png")],
	"comedone_extraction_tool": ["K_COMEDONE_TOOL", preload("res://assets/styles/icons/dentist-tools.png")],
	"needle": ["K_NEEDLE_TOOL", preload("res://assets/styles/icons/syringe.png")],
	"anaesthetic": ["K_ANESTHETIC_TOOL", preload("res://assets/styles/icons/needle.png")],
	"suture": ["K_SUTURE_TOOL", preload("res://assets/styles/icons/surgery.png")],
	"cutter": ["K_CUTTER_TOOL", preload("res://assets/styles/icons/scissors.png")],
}

onready var _bar: VBoxContainer = $bar
onready var _tools: VBoxContainer = $bar/tools
onready var _exit: ToolSlot = $bar/exit
onready var _help: ToolSlot = $bar/help

var _buttons: Dictionary = {}


func _ready():
	_exit.setup(preload("res://assets/icons/home.svg"))
	_help.setup(preload("res://assets/styles/Icon_Question.png"))
	_exit.connect("pressed", self, "emit_signal", ["exit_pressed"])
	_help.connect("pressed", self, "emit_signal", ["help_pressed"])


# Creates the buttons in the order in which the tools are needed.
func setup(tool_names: Array, targets: Array) -> void:
	for t in tool_names:
		var b: ToolSlot = ToolSlotScene.instance()
		b.name = t
		_tools.add_child(b)
		b.setup(TOOLS[t][1], TOOLS[t][0])
		b.connect("pressed", self, "_on_tool_pressed", [t])
		_buttons[t] = b
	_choose_side(targets)


func get_tool_button(tool_name: String) -> ToolSlot:
	return _buttons[tool_name]


# Marks the tool in use and lets the one that is needed next glow.
func mark_tools(active_tool: String, next_tool: String) -> void:
	for t in _buttons:
		if t == active_tool and t == next_tool:
			_buttons[t].set_mark(ToolSlot.Mark.ACTIVE)
		elif t == next_tool:
			_buttons[t].set_mark(ToolSlot.Mark.NEXT)
		elif t == active_tool:
			_buttons[t].set_mark(ToolSlot.Mark.ACTIVE)
		else:
			_buttons[t].set_mark(ToolSlot.Mark.NONE)


func set_help_active(active: bool) -> void:
	_help.set_mark(ToolSlot.Mark.ACTIVE if active else ToolSlot.Mark.NONE)


func wiggle(tool_name: String) -> void:
	if _buttons.has(tool_name):
		_buttons[tool_name].wiggle()


func _choose_side(targets: Array) -> void:
	var zone: float = _bar.rect_size.x + 2.0 * MARGIN
	var width: float = get_viewport_rect().size.x
	var left: int = 0
	var right: int = 0
	for t in targets:
		var x: float = t.get_target_position().x
		if x < zone:
			left += 1
		elif x > width - zone:
			right += 1
	if left > right:
		_bar.anchor_left = 1.0
		_bar.anchor_right = 1.0
		_bar.margin_left = -MARGIN - _bar.rect_min_size.x
		_bar.margin_right = -MARGIN


func _on_tool_pressed(tool_name: String) -> void:
	emit_signal("tool_selected", tool_name, _buttons[tool_name].get_icon_texture())
