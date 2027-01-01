class_name ToolSlot extends Button

enum Mark {
	NONE,
	NEXT, # glows, the player should take this tool now
	ACTIVE
}

const FILL: Color = Color(0.93, 0.91, 0.86)
const FILL_ACTIVE: Color = Color(1.0, 0.83, 0.35)
const BORDER: Color = Color(0.19, 0.12, 0.14)
const GLOW: Color = Color(1.0, 0.75, 0.1)

var _mark: int = Mark.NONE
var _style: StyleBoxFlat = StyleBoxFlat.new()
var _time: float = 0.0
var _wiggle: float = 0.0


func _ready():
	_style.set_corner_radius_all(18)
	_style.set_border_width_all(4)
	for s in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_stylebox_override(s, _style)
	_apply_mark()


func setup(texture: Texture, caption: String = "") -> void:
	$box/icon.texture = texture
	$box/caption.text = caption
	$box/caption.visible = caption != ""
	_fit_caption()


# Shrinks the font until the longest word fits, otherwise it breaks mid-word.
func _fit_caption() -> void:
	var font: DynamicFont = $box/caption.get_font("font").duplicate()
	var width: float = rect_min_size.x - 2.0 * $box.margin_left
	for word in tr($box/caption.text).split(" "):
		while font.size > 8 and font.get_string_size(word).x > width:
			font.size -= 1
	$box/caption.add_font_override("font", font)


func get_icon_texture() -> Texture:
	return $box/icon.texture


func set_mark(mark: int) -> void:
	if mark == _mark:
		return
	_mark = mark
	_time = 0.0
	_apply_mark()


# Short shake that says "not this one".
func wiggle() -> void:
	_wiggle = 0.45


func _process(delta):
	_time += delta
	rect_pivot_offset = rect_size / 2.0
	
	if _mark == Mark.NEXT:
		var pulse: float = 0.5 + 0.5 * sin(_time * 5.0)
		_style.shadow_size = int(6 + 10 * pulse)
		rect_scale = Vector2.ONE * (1.0 + 0.05 * pulse)
	
	_wiggle = max(_wiggle - delta, 0.0)
	rect_rotation = sin(_wiggle * 45.0) * 9.0 if _wiggle > 0.0 else 0.0


func _apply_mark() -> void:
	_style.bg_color = FILL_ACTIVE if _mark == Mark.ACTIVE else FILL
	_style.border_color = GLOW if _mark == Mark.NEXT else BORDER
	_style.shadow_color = Color(GLOW.r, GLOW.g, GLOW.b, 0.55)
	_style.shadow_size = 0
	rect_scale = Vector2.ONE
