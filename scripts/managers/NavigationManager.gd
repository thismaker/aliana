# NavigationManager.gd
# Autoload singleton managing screen navigation
extends Node

signal screen_changed(screen_name: String, params: Dictionary)

enum Screen {
	DASHBOARD,
	LEAGUES,
	LEAGUE_DETAIL,
	TEAMS,
	TEAM_DETAIL,
	PLAYERS,
	FIXTURES,
}

var current_screen: Screen = Screen.DASHBOARD
var screen_params: Dictionary = {}
var history: Array[Dictionary] = []

func navigate_to(screen: Screen, params: Dictionary = {}) -> void:
	history.append({"screen": current_screen, "params": screen_params})
	current_screen = screen
	screen_params = params
	screen_changed.emit(Screen.keys()[screen], params)

func go_back() -> void:
	if history.is_empty():
		return
	var prev = history.pop_back()
	current_screen = prev["screen"]
	screen_params = prev["params"]
	screen_changed.emit(Screen.keys()[current_screen], screen_params)

func can_go_back() -> bool:
	return not history.is_empty()
