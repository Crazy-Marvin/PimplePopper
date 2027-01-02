extends Node


# Emitted when the player signed in or out.
signal signed_in_changed(is_signed_in)

var playgames: JNISingleton
var is_signed_in: bool = false

# Achievements reached before the player was signed in.
var _pending_achievements: Array = []


func _ready() -> void:
	if Engine.has_singleton("GodotGooglePlayGameServices"):
		playgames = Engine.get_singleton("GodotGooglePlayGameServices")
		
		playgames.connect("signInUserAuthenticated", self, "_on_signInUserAuthenticated")
		
		# Play Games signs the player in on its own when the game starts. This
		# returns nothing, the result arrives with signInUserAuthenticated.
		playgames.signInIsAuthenticated()


func _notification(what: int) -> void:
	# The player may have signed in or out while the game was in the background.
	if what == MainLoop.NOTIFICATION_APP_RESUMED and playgames:
		playgames.signInIsAuthenticated()


func unlock_achievement(id: String) -> void:
	if is_signed_in:
		playgames.achievementsUnlock(id, true)
	elif not _pending_achievements.has(id):
		_pending_achievements.append(id)


# Play Games is missing in the editor and in builds without the plugin.
func submit_score(leaderboard_id: String, score: int) -> void:
	if playgames:
		playgames.leaderboardsSubmitScore(leaderboard_id, score)


func _on_signInUserAuthenticated(is_authenticated: bool) -> void:
	if is_authenticated == is_signed_in:
		return

	is_signed_in = is_authenticated
	if is_signed_in:
		for id in _pending_achievements:
			unlock_achievement(id)
		_pending_achievements.clear()

	emit_signal("signed_in_changed", is_signed_in)
