class_name Pimple extends Protuberance


func _init():
	_steps = ["hand", "handkerchief"]


func _ready():
	_show_picture("normal")


func _show_progress(tool_name: String, amount: float) -> void:
	if tool_name == "hand":
		_show_picture("pressure" if amount < 1.0 else "popped")
	else:
		$popped.modulate.a = 1.0 - amount


func _show_picture(picture: String) -> void:
	for n in ["normal", "pressure", "popped"]:
		get_node(n).visible = n == picture
