# LeagueDetailScreen.gd
# Detailed view for a specific league: full standings, head-to-head, mini info
extends VBoxContainer

var _league_id: int = 1

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 20)

func setup(params: Dictionary) -> void:
	_league_id = params.get("league_id", 1)
	_build()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _build() -> void:
	var league = DataManager.get_league(_league_id)
	if league.is_empty():
		var err = Label.new()
		err.text = "League not found."
		add_child(err)
		return

	# Back button + page title
	var hdr_hbox = HBoxContainer.new()
	hdr_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_hbox.add_theme_constant_override("separation", 12)
	add_child(hdr_hbox)

	var back_btn = Button.new()
	back_btn.text = "← Back"
	back_btn.flat = true
	back_btn.add_theme_font_size_override("font_size", 14)
	back_btn.add_theme_color_override("font_color", ThemeManager.c("accent"))
	back_btn.pressed.connect(func(): NavigationManager.go_back())
	hdr_hbox.add_child(back_btn)

	var title_vbox = VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vbox.add_theme_constant_override("separation", 2)
	hdr_hbox.add_child(title_vbox)

	var title = Label.new()
	title.text = league["name"]
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	title_vbox.add_child(title)

	var meta = Label.new()
	meta.text = "%d teams  •  GW %d/%d  •  Code: %s" % [league["team_ids"].size(), league["gameweek"], league["total_gameweeks"], league["code"]]
	meta.add_theme_font_size_override("font_size", 13)
	meta.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	title_vbox.add_child(meta)

	# Main layout
	var main_hbox = HBoxContainer.new()
	main_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_hbox.add_theme_constant_override("separation", 16)
	add_child(main_hbox)

	# Left: full standings
	var left_col = VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 12)
	main_hbox.add_child(left_col)

	_build_full_standings(left_col, league)

	# Right: league info + gameweek scores
	var right_col = VBoxContainer.new()
	right_col.custom_minimum_size.x = 300
	right_col.add_theme_constant_override("separation", 12)
	main_hbox.add_child(right_col)

	_build_league_info_card(right_col, league)
	_build_gw_scores_card(right_col, league)

func _build_full_standings(parent: VBoxContainer, league: Dictionary) -> void:
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.show_title = true
	card.title = "Full Standings"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(card)

	var content = card.get_content()

	# Header row
	var cols = [{"text": "#", "min_x": 28}, {"text": "", "min_x": 32}, {"text": "Team", "expand": true}, {"text": "Manager", "expand": true}, {"text": "GW Pts", "min_x": 60}, {"text": "Total", "min_x": 60}]
	var hdr_row = HBoxContainer.new()
	hdr_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_theme_constant_override("separation", 8)
	hdr_row.custom_minimum_size.y = 28
	for col in cols:
		var lbl = Label.new()
		lbl.text = col["text"]
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		if col.has("expand"):
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			lbl.custom_minimum_size.x = col.get("min_x", 0)
		hdr_row.add_child(lbl)
	content.add_child(hdr_row)

	var div_script = load("res://scenes/components/Divider.gd")
	content.add_child(div_script.new())

	for entry in DataManager.standings:
		var team = DataManager.get_team(entry["team_id"])
		if team.is_empty() or team["league_id"] != league["id"]:
			continue

		var row = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 8)
		row.custom_minimum_size.y = 52

		var rank_lbl = Label.new()
		rank_lbl.text = str(entry["rank"])
		rank_lbl.custom_minimum_size.x = 28
		rank_lbl.add_theme_font_size_override("font_size", 14)
		rank_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(rank_lbl)

		var arrow_script = load("res://scenes/components/RankArrow.gd")
		var arrow = arrow_script.new()
		arrow.setup(entry["rank"], entry["prev_rank"])
		arrow.custom_minimum_size.x = 32
		row.add_child(arrow)

		# Team vbox
		var tv = VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 2)
		row.add_child(tv)
		var tn = Label.new()
		tn.text = entry["team_name"]
		tn.add_theme_font_size_override("font_size", 13)
		tn.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
		tv.add_child(tn)
		var tid = entry["team_id"]
		var view_team_btn = Button.new()
		view_team_btn.flat = true
		view_team_btn.text = "View team →"
		view_team_btn.add_theme_font_size_override("font_size", 11)
		view_team_btn.add_theme_color_override("font_color", ThemeManager.c("accent"))
		view_team_btn.pressed.connect(func(): NavigationManager.navigate_to(NavigationManager.Screen.TEAM_DETAIL, {"team_id": tid}))
		view_team_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tv.add_child(view_team_btn)

		var mgr_lbl = Label.new()
		mgr_lbl.text = entry["manager"]
		mgr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mgr_lbl.add_theme_font_size_override("font_size", 12)
		mgr_lbl.add_theme_color_override("font_color", ThemeManager.c("text_secondary"))
		mgr_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(mgr_lbl)

		var gw_lbl = Label.new()
		gw_lbl.text = str(entry["gw_points"])
		gw_lbl.custom_minimum_size.x = 60
		gw_lbl.add_theme_font_size_override("font_size", 13)
		gw_lbl.add_theme_color_override("font_color", ThemeManager.c("text_secondary"))
		gw_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gw_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(gw_lbl)

		var pts_lbl = Label.new()
		pts_lbl.text = str(entry["total_points"])
		pts_lbl.custom_minimum_size.x = 60
		pts_lbl.add_theme_font_size_override("font_size", 15)
		pts_lbl.add_theme_color_override("font_color", ThemeManager.c("accent"))
		pts_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pts_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(pts_lbl)

		content.add_child(row)

		var light_div = Control.new()
		light_div.custom_minimum_size.y = 1
		light_div.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		content.add_child(light_div)

func _build_league_info_card(parent: VBoxContainer, league: Dictionary) -> void:
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.show_title = true
	card.title = "League Info"
	parent.add_child(card)

	var content = card.get_content()

	var rows = [
		["Teams",      str(league["team_ids"].size())],
		["Gameweek",   "GW %d / %d" % [league["gameweek"], league["total_gameweeks"]]],
		["Join Code",  league["code"]],
		["Status",     "Active"],
	]
	for row in rows:
		var hbox = HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.custom_minimum_size.y = 32
		content.add_child(hbox)

		var k = Label.new()
		k.text = row[0]
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.add_theme_font_size_override("font_size", 13)
		k.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		hbox.add_child(k)

		var v = Label.new()
		v.text = row[1]
		v.add_theme_font_size_override("font_size", 13)
		v.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
		hbox.add_child(v)

func _build_gw_scores_card(parent: VBoxContainer, league: Dictionary) -> void:
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.show_title = true
	card.title = "GW 28 Scores"
	parent.add_child(card)

	var content = card.get_content()

	var gw_entries: Array[Dictionary] = []
	for entry in DataManager.standings:
		var team = DataManager.get_team(entry["team_id"])
		if not team.is_empty() and team["league_id"] == league["id"]:
			gw_entries.append(entry)

	gw_entries.sort_custom(func(a, b): return a["gw_points"] > b["gw_points"])

	for i in gw_entries.size():
		var entry = gw_entries[i]
		var hbox = HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 8)
		hbox.custom_minimum_size.y = 36
		content.add_child(hbox)

		var pos = Label.new()
		pos.text = str(i + 1)
		pos.custom_minimum_size.x = 20
		pos.add_theme_font_size_override("font_size", 12)
		pos.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		pos.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hbox.add_child(pos)

		var name_lbl = Label.new()
		name_lbl.text = entry["team_name"]
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_font_size_override("font_size", 13)
		name_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hbox.add_child(name_lbl)

		var pts = Label.new()
		pts.text = str(entry["gw_points"])
		pts.add_theme_font_size_override("font_size", 14)
		pts.add_theme_color_override("font_color", ThemeManager.c("accent") if i == 0 else ThemeManager.c("text_primary"))
		pts.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hbox.add_child(pts)

		if i < gw_entries.size() - 1:
			var ld = Control.new()
			ld.custom_minimum_size.y = 1
			ld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			content.add_child(ld)

func _apply_theme() -> void:
	pass

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
