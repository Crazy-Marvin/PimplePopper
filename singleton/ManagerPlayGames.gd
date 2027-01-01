extends Node


var playgames: JNISingleton


func _ready() -> void:
	if Engine.has_singleton("GodotGooglePlayGameServices"):
		playgames = Engine.get_singleton("GodotGooglePlayGameServices")
		
		playgames.connect("leaderboardsAllLoaded", self, "_on_allLeaderboardsLoaded")
		playgames.connect("signInUserAuthenticated", self, "_on_signInUserAuthenticated")


# Play Games is missing in the editor and in builds without the plugin.
func unlock_achievement(id: String) -> void:
	if playgames:
		playgames.achievementsUnlock(id, true)


func submit_score(leaderboard_id: String, score: int) -> void:
	if playgames:
		playgames.leaderboardsSubmitScore(leaderboard_id, score)


func _on_allLeaderboardsLoaded(leaderboards: String) -> void:
	var parsed_leaderboards: Dictionary = JSON.parse(leaderboards).result
	prints(parsed_leaderboards)


func _on_signInUserAuthenticated():
	print('login sucessful!')
