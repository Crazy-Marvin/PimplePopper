extends Node

export(NodePath) var background_path: NodePath

# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	var bsize: Vector2 = get_node(background_path).texture.get_size()
	# The project uses the "2d" stretch mode, so nodes live in viewport units.
	# OS.window_size is in physical pixels and pushed targets off-screen on phones.
	var view: Vector2 = get_viewport().get_visible_rect().size
	var scale_x: float = view.x / bsize.x
	var scale_y: float = view.y / bsize.y
	var new_scale = scale_x
	if scale_x < scale_y:
		new_scale = scale_y
	get_parent().scale = Vector2(new_scale, new_scale)
