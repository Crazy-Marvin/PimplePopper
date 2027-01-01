extends Node

onready var _animation: AnimationPlayer = $AnimationPlayer
onready var _finish_popup: Control = $finish_game_popup
onready var _ui: UI = $UI
onready var _tools: Tools = $tools
onready var _guide: Node2D = $gesture_hint

# Tools of each type in the order in which they are needed.
export(Dictionary) var tools_per_type: Dictionary

# tracks the current gameplay time, while this scene is active it will count up until the levels finished
# this is used for the Quick Popper and Slow Popper GPlay Achievements
var game_time: float
var is_game_running = true

var _is_help_on: bool = false
var _is_touching: bool = false
# Tool needed by the target that was last touched with a wrong tool.
var _requested_tool: String = ""


func _ready():
	for bp in get_tree().get_nodes_in_group("bodypart"):
		bp.connect("bodypart_cleaned", self, "_on_bodypart_cleaned")
	_animation.play("fade_out")
	
	_ui.setup(tools_per_type[Global.type], get_tree().get_nodes_in_group("protuberance"))
	_set_help(false)
	
	# No ads while playing. Have one ready for the end of the level instead.
	Yodo.dismiss_banner_ad()
	if not Global.player_data['is_ad_active']:
		Yodo.load_interstitial_ads()


func _physics_process(delta):
	if is_game_running:
		game_time += delta


# Returns the tool the player should use now, "" if everything is clean.
func _get_next_tool() -> String:
	if _requested_tool != "":
		return _requested_tool
	if _tools.active_tool != "" and not _tools.get_targets(_tools.active_tool).empty():
		return _tools.active_tool
	for t in tools_per_type[Global.type]:
		if not _tools.get_targets(t).empty():
			return t
	return ""


# Highlights the next tool. The hand only appears until a tool was used once,
# or if the player asks for help.
func _update_guide() -> void:
	var next: String = _get_next_tool()
	_ui.mark_tools(_tools.active_tool, next)
	
	if next == "" or _is_touching or not (_is_help_on or not Global.is_tool_learned(next)):
		_guide.hide()
	elif next != _tools.active_tool:
		_guide.show_tap(_ui.get_tool_button(next))
	else:
		_guide.show_at(_tools.get_targets(next)[0].get_target_position(), Tools.is_swipe(next))


func _set_help(on: bool) -> void:
	_is_help_on = on
	_ui.set_help_active(on)
	for h in get_tree().get_nodes_in_group("hint"):
		h.visible = on
	_update_guide()


func _on_tool_selected(tool_name: String, icon: Texture) -> void:
	if _tools.get_targets(tool_name).empty():
		_ui.wiggle(tool_name)
	_requested_tool = ""
	_tools.select(tool_name, icon)
	_update_guide()


func _on_wrong_tool(needed_tool: String) -> void:
	_ui.wiggle(_tools.active_tool)
	_requested_tool = needed_tool
	_update_guide()


func _on_step_finished(tool_name: String) -> void:
	_requested_tool = ""
	Global.learn_tool(tool_name)
	_set_help(false)


func _on_touch_changed(is_touching: bool) -> void:
	_is_touching = is_touching
	_update_guide()


func _on_help_pressed() -> void:
	_set_help(not _is_help_on)


func _on_bodypart_cleaned() -> void:
	is_game_running = false
	_tools.stop()
	_guide.hide()
	
	# sets the level as COMPLETED or is finished by the player!
	Global.complete_level()
	
	# checks if all bodyparts in this type are completed
	var is_all_completed = true
	
	var names = {
		'pimple': 'CgkI5ILm9-4PEAIQAA',
		'blackhead': 'CgkI5ILm9-4PEAIQAQ',
		'cyst': 'CgkI5ILm9-4PEAIQAg',
		'lipoma': 'CgkI5ILm9-4PEAIQAw',
	}
	
	for body_part in Global.player_data['levels_completion'][Global.type]:
		if Global.player_data['levels_completion'][Global.type][body_part] == false:
			is_all_completed = false
			break
	
	if is_all_completed:
		ManagerPlayGames.unlock_achievement(names[Global.type])
	
	# checks for the time achievements -- !!
	if game_time < 30.0:
		ManagerPlayGames.unlock_achievement('CgkI5ILm9-4PEAIQBA')
	if game_time > 180.0:
		ManagerPlayGames.unlock_achievement('CgkI5ILm9-4PEAIQBQ')
	
	#####################################################
	
	ManagerPlayGames.submit_score('CgkI5ILm9-4PEAIQCQ', 150)
	
	_finish_popup.start(not Global.get_next_level().empty())


func _on_exit_pressed() -> void:
	_tools.stop()
	_animation.play("fade_in")


func _on_animation_finished(anim: String) -> void:
	if anim == "fade_in":
		_change_scene("res://menu/new_main_screen.tscn")


func _on_next_pressed() -> void:
	var next: Array = Global.get_next_level()
	Global.type = next[0]
	Global.bodypart = next[1]
	_leave_finished_level("res://game.tscn")


func _on_again_pressed() -> void:
	_leave_finished_level("res://game.tscn")


func _on_menu_pressed() -> void:
	_leave_finished_level("res://menu/new_main_screen.tscn")


func _leave_finished_level(scene: String) -> void:
	# Never wait for the ad: it may not be loaded, and then no signal arrives.
	if not Global.player_data['is_ad_active']:
		Yodo.show_interstitial_ad()
	_change_scene(scene)


func _change_scene(scene: String) -> void:
	var error: int = get_tree().change_scene(scene)
	if error != OK:
		print_debug("Error loading scene. Code: ", error)
