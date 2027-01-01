extends Button


signal clicked

var level_type: String = ''
var completed: bool = false


func _ready():
	$check.visible = completed


func _on_LevelButton_pressed():
	emit_signal("clicked", level_type)
