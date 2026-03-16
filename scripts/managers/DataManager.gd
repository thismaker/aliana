# DataManager.gd
# Autoload singleton providing mock fantasy football data
extends Node

signal data_ready()

var leagues: Array[Dictionary] = []
var teams: Array[Dictionary] = []
var players: Array[Dictionary] = []
var fixtures: Array[Dictionary] = []
var standings: Array[Dictionary] = []

func _ready() -> void:
	_populate_mock_data()
	data_ready.emit()

func _populate_mock_data() -> void:
	_build_players()
	_build_teams()
	_build_leagues()
	_build_fixtures()
	_build_standings()

func _build_players() -> void:
	players = [
		{"id":1, "name":"Marcus Sterling",  "position":"FWD", "team_id":1, "club":"Redstone FC",    "points":312, "price":12.5, "form":8.9, "goals":18, "assists":6,  "image":""},
		{"id":2, "name":"Leo Vance",         "position":"FWD", "team_id":2, "club":"City Wolves",    "points":287, "price":11.0, "form":7.4, "goals":14, "assists":9,  "image":""},
		{"id":3, "name":"Dante Morrow",      "position":"MID", "team_id":1, "club":"Redstone FC",    "points":261, "price":9.5,  "form":7.1, "goals":9,  "assists":14, "image":""},
		{"id":4, "name":"Kai Okonkwo",       "position":"MID", "team_id":3, "club":"Iron United",    "points":244, "price":8.8,  "form":6.8, "goals":7,  "assists":11, "image":""},
		{"id":5, "name":"Reuben Cross",      "position":"DEF", "team_id":4, "club":"Harbour Town",   "points":219, "price":7.2,  "form":6.5, "goals":3,  "assists":5,  "image":""},
		{"id":6, "name":"Yusuf Aldridge",    "position":"DEF", "team_id":2, "club":"City Wolves",    "points":198, "price":6.5,  "form":5.9, "goals":2,  "assists":4,  "image":""},
		{"id":7, "name":"Theo Nash",         "position":"GKP", "team_id":3, "club":"Iron United",    "points":176, "price":5.5,  "form":6.2, "goals":0,  "assists":1,  "image":""},
		{"id":8, "name":"Callum Shaw",       "position":"FWD", "team_id":5, "club":"Vale Athletic",  "points":265, "price":10.2, "form":7.8, "goals":15, "assists":7,  "image":""},
		{"id":9, "name":"Finn Whitmore",     "position":"MID", "team_id":5, "club":"Vale Athletic",  "points":232, "price":8.5,  "form":6.4, "goals":6,  "assists":13, "image":""},
		{"id":10,"name":"Jordan Hale",       "position":"DEF", "team_id":6, "club":"Northgate City", "points":204, "price":6.8,  "form":6.1, "goals":2,  "assists":3,  "image":""},
		{"id":11,"name":"Samuel Vega",       "position":"FWD", "team_id":6, "club":"Northgate City", "points":251, "price":9.8,  "form":7.0, "goals":13, "assists":5,  "image":""},
		{"id":12,"name":"Oliver Marsh",      "position":"MID", "team_id":4, "club":"Harbour Town",   "points":238, "price":8.0,  "form":6.6, "goals":8,  "assists":10, "image":""},
		{"id":13,"name":"Aaron Bellamy",     "position":"GKP", "team_id":1, "club":"Redstone FC",    "points":182, "price":5.8,  "form":6.4, "goals":0,  "assists":0,  "image":""},
		{"id":14,"name":"Nathan Cole",       "position":"DEF", "team_id":5, "club":"Vale Athletic",  "points":211, "price":7.0,  "form":6.3, "goals":3,  "assists":6,  "image":""},
		{"id":15,"name":"Isaac Drummond",    "position":"MID", "team_id":6, "club":"Northgate City", "points":226, "price":7.9,  "form":6.7, "goals":7,  "assists":9,  "image":""},
	]

func _build_teams() -> void:
	teams = [
		{
			"id":1, "name":"The Crimson Kings", "manager":"Alex Thompson", "league_id":1,
			"total_points":1842, "gameweek_points":87, "rank":1, "prev_rank":2,
			"budget":3.2, "formation":"4-3-3",
			"player_ids":[1,3,5,6,7,13,2,4,8,9,10],
			"captain_id":1, "vice_captain_id":3,
			"transfers_made":28, "transfers_remaining":1
		},
		{
			"id":2, "name":"Midnight Blaze FC", "manager":"Sophie Chen", "league_id":1,
			"total_points":1798, "gameweek_points":72, "rank":2, "prev_rank":1,
			"budget":5.5, "formation":"3-5-2",
			"player_ids":[2,6,4,9,10,13,1,3,8,11,12],
			"captain_id":2, "vice_captain_id":4,
			"transfers_made":31, "transfers_remaining":2
		},
		{
			"id":3, "name":"Thunder Strikers",  "manager":"James Okafor",  "league_id":1,
			"total_points":1754, "gameweek_points":64, "rank":3, "prev_rank":4,
			"budget":8.1, "formation":"4-4-2",
			"player_ids":[4,7,5,10,12,13,3,6,9,11,15],
			"captain_id":8, "vice_captain_id":11,
			"transfers_made":25, "transfers_remaining":1
		},
		{
			"id":4, "name":"Steel Wolves",      "manager":"Emma Rivera",   "league_id":1,
			"total_points":1721, "gameweek_points":58, "rank":4, "prev_rank":3,
			"budget":2.7, "formation":"5-3-2",
			"player_ids":[5,10,12,6,7,13,1,4,8,9,11],
			"captain_id":1, "vice_captain_id":8,
			"transfers_made":34, "transfers_remaining":0
		},
		{
			"id":5, "name":"Neon Falcons",      "manager":"Daniel Park",   "league_id":1,
			"total_points":1689, "gameweek_points":91, "rank":5, "prev_rank":7,
			"budget":4.0, "formation":"4-3-3",
			"player_ids":[8,9,14,3,6,7,13,1,2,11,15],
			"captain_id":8, "vice_captain_id":9,
			"transfers_made":29, "transfers_remaining":1
		},
		{
			"id":6, "name":"Phoenix Rising",    "manager":"Priya Sharma",  "league_id":1,
			"total_points":1643, "gameweek_points":55, "rank":6, "prev_rank":5,
			"budget":6.3, "formation":"4-5-1",
			"player_ids":[10,11,15,5,6,7,13,3,4,9,12],
			"captain_id":11, "vice_captain_id":15,
			"transfers_made":27, "transfers_remaining":2
		},
		{
			"id":7, "name":"Lunar Titans",      "manager":"Tom Briggs",    "league_id":1,
			"total_points":1611, "gameweek_points":48, "rank":7, "prev_rank":6,
			"budget":1.9, "formation":"4-3-3",
			"player_ids":[1,2,3,4,5,6,7,8,9,10,11],
			"captain_id":1, "vice_captain_id":2,
			"transfers_made":36, "transfers_remaining":0
		},
		{
			"id":8, "name":"Desert Eagles",     "manager":"Naomi Walsh",   "league_id":1,
			"total_points":1578, "gameweek_points":61, "rank":8, "prev_rank":9,
			"budget":3.8, "formation":"3-4-3",
			"player_ids":[2,4,6,8,10,12,14,1,3,9,11],
			"captain_id":2, "vice_captain_id":8,
			"transfers_made":30, "transfers_remaining":1
		},
	]

func _build_leagues() -> void:
	leagues = [
		{
			"id":1, "name":"Premier Fantasy League", "code":"PFL2024",
			"gameweek":28, "total_gameweeks":38,
			"admin_team_id":1,
			"team_ids":[1,2,3,4,5,6,7,8],
			"description":"The main league for the crew. Est. 2019. Glory awaits."
		},
		{
			"id":2, "name":"Office Cup",  "code":"OFC2024",
			"gameweek":28, "total_gameweeks":38,
			"admin_team_id":2,
			"team_ids":[1,2,4,6],
			"description":"Bragging rights at the watercooler."
		},
	]

func _build_fixtures() -> void:
	fixtures = [
		{"id":1, "gw":28, "home":"Redstone FC",    "away":"City Wolves",    "home_score":2, "away_score":1, "status":"FT"},
		{"id":2, "gw":28, "home":"Iron United",    "away":"Harbour Town",   "home_score":0, "away_score":0, "status":"FT"},
		{"id":3, "gw":28, "home":"Vale Athletic",  "away":"Northgate City", "home_score":3, "away_score":2, "status":"FT"},
		{"id":4, "gw":29, "home":"City Wolves",    "away":"Iron United",    "home_score":-1,"away_score":-1,"status":"NS"},
		{"id":5, "gw":29, "home":"Redstone FC",    "away":"Vale Athletic",  "home_score":-1,"away_score":-1,"status":"NS"},
		{"id":6, "gw":29, "home":"Northgate City", "away":"Harbour Town",   "home_score":-1,"away_score":-1,"status":"NS"},
	]

func _build_standings() -> void:
	var sorted_teams = teams.duplicate()
	sorted_teams.sort_custom(func(a, b): return a["total_points"] > b["total_points"])
	standings = []
	for i in sorted_teams.size():
		var t = sorted_teams[i]
		standings.append({
			"rank": i + 1,
			"team_id": t["id"],
			"team_name": t["name"],
			"manager": t["manager"],
			"total_points": t["total_points"],
			"gw_points": t["gameweek_points"],
			"prev_rank": t["prev_rank"],
		})

func get_team(id: int) -> Dictionary:
	for t in teams:
		if t["id"] == id:
			return t
	return {}

func get_player(id: int) -> Dictionary:
	for p in players:
		if p["id"] == id:
			return p
	return {}

func get_league(id: int) -> Dictionary:
	for l in leagues:
		if l["id"] == id:
			return l
	return {}

func get_players_for_team(team_id: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var team = get_team(team_id)
	if team.is_empty():
		return result
	for pid in team.get("player_ids", []):
		var p = get_player(pid)
		if not p.is_empty():
			result.append(p)
	return result

func get_top_scorers(count: int = 5) -> Array[Dictionary]:
	var sorted = players.duplicate()
	sorted.sort_custom(func(a, b): return a["points"] > b["points"])
	return sorted.slice(0, count)
