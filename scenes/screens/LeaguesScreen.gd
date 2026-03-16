# LeaguesScreen.gd
# Shows all leagues with standings tables and ability to drill into a league
extends VBoxContainer

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 20)
	_build()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func setup(_params: Dictionary = {}) -> void:
	pass

func _build() -> void:
	# Page header
	var hdr_vbox = VBoxContainer.new()
	hdr_vbox.add_theme_constant_override("separation", 2)
	add_child(hdr_vbox)

	var title = Label.new()
	title.text = "Leagues"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	title.name = "PageTitle"
	hdr_vbox.add_child(title)

	var sub = Label.new()
	sub.text = "Your leagues and standings"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	sub.name = "PageSub"
	hdr_vbox.add_child(sub)

	# League cards
	for league in DataManager.leagues:
		_build_league_card(league)

func _build_league_card(league: Dictionary) -> void:
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(card)

	var content = card.get_content()

	# League header
	var league_hdr = HBoxContainer.new()
	league_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	league_hdr.add_theme_constant_override("separation", 12)
	content.add_child(league_hdr)

	# Accent bar
	var accent = ColorRect.new()
	accent.custom_minimum_size = Vector2(4, 48)
	accent.color = ThemeManager.c("accent")
	league_hdr.add_child(accent)

	var info_vbox = VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 2)
	league_hdr.add_child(info_vbox)

	var league_name = Label.new()
	league_name.text = league["name"]
	league_name.add_theme_font_size_override("font_size", 18)
	league_name.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	info_vbox.add_child(league_name)

	var league_meta = Label.new()
	league_meta.text = "%d teams  •  GW %d/%d  •  Code: %s" % [league["team_ids"].size(), league["gameweek"], league["total_gameweeks"], league["code"]]
	league_meta.add_theme_font_size_override("font_size", 12)
	league_meta.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	info_vbox.add_child(league_meta)

	var league_desc = Label.new()
	league_desc.text = league["description"]
	league_desc.add_theme_font_size_override("font_size", 12)
	league_desc.add_theme_color_override("font_color", ThemeManager.c("text_secondary"))
	league_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(league_desc)

	# View button
	var btn_script = load("res://scenes/components/AppButton.gd")
	var view_btn = btn_script.new()
	view_btn.text = "View League"
	view_btn.custom_minimum_size.x = 120
	var lid = league["id"]
	view_btn.pressed.connect(func(): NavigationManager.navigate_to(NavigationManager.Screen.LEAGUE_DETAIL, {"league_id": lid}))
	league_hdr.add_child(view_btn)

	# Divider
	content.add_child(_make_divider())

	# Standings table header
	var tbl_hdr = _make_standings_header()
	content.add_child(tbl_hdr)

	content.add_child(_make_light_divider())

	# Top 5 standings
	var count = 0
	for entry in DataManager.standings:
		if count >= 5:
			break
		var team = DataManager.get_team(entry["team_id"])
		if team.is_empty() or not team["league_id"] == league["id"]:
			continue
		content.add_child(_make_standings_row(entry))
		content.add_child(_make_light_divider())
		count += 1

func _make_standings_header() -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 32

	var cols = [{"text": "#", "min_x": 28}, {"text": "", "min_x": 32}, {"text": "Team", "expand": true}, {"text": "Manager", "expand": true}, {"text": "GW", "min_x": 44}, {"text": "Total", "min_x": 56}]
	for col in cols:
		var lbl = Label.new()
		lbl.text = col["text"]
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		if col.has("expand"):
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			lbl.custom_minimum_size.x = col.get("min_x", 0)
		row.add_child(lbl)

	return row

func _make_standings_row(entry: Dictionary) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 44

	var rank_lbl = Label.new()
	rank_lbl.text = str(entry["rank"])
	rank_lbl.custom_minimum_size.x = 28
	rank_lbl.add_theme_font_size_override("font_size", 13)
	rank_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(rank_lbl)

	var arrow_script = load("res://scenes/components/RankArrow.gd")
	var arrow = arrow_script.new()
	arrow.setup(entry["rank"], entry["prev_rank"])
	arrow.custom_minimum_size.x = 32
	row.add_child(arrow)

	var team_lbl = Label.new()
	team_lbl.text = entry["team_name"]
	team_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	team_lbl.add_theme_font_size_override("font_size", 13)
	team_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	team_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(team_lbl)

	var manager_lbl = Label.new()
	manager_lbl.text = entry["manager"]
	manager_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	manager_lbl.add_theme_font_size_override("font_size", 12)
	manager_lbl.add_theme_color_override("font_color", ThemeManager.c("text_secondary"))
	manager_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(manager_lbl)

	var gw_lbl = Label.new()
	gw_lbl.text = str(entry["gw_points"])
	gw_lbl.custom_minimum_size.x = 44
	gw_lbl.add_theme_font_size_override("font_size", 13)
	gw_lbl.add_theme_color_override("font_color", ThemeManager.c("text_secondary"))
	gw_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gw_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(gw_lbl)

	var pts_lbl = Label.new()
	pts_lbl.text = str(entry["total_points"])
	pts_lbl.custom_minimum_size.x = 56
	pts_lbl.add_theme_font_size_override("font_size", 14)
	pts_lbl.add_theme_color_override("font_color", ThemeManager.c("accent"))
	pts_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pts_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(pts_lbl)

	return row

func _make_divider() -> Control:
	var script = load("res://scenes/components/Divider.gd")
	return script.new()

func _make_light_divider() -> Control:
	var c = Control.new()
	c.custom_minimum_size.y = 1
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

func _apply_theme() -> void:
	var p = ThemeManager.palette
	var t = find_child("PageTitle", true, false) as Label
	if t: t.add_theme_color_override("font_color", p["text_primary"])
	var s = find_child("PageSub", true, false) as Label
	if s: s.add_theme_color_override("font_color", p["text_muted"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
