# DashboardScreen.gd
# Overview screen: league summary, top performers, recent fixtures, standings snapshot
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
	_build_page_header()
	_build_hero_stats()
	_build_main_grid()

func _build_page_header() -> void:
	var hdr = HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(hdr)

	var title_vbox = VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vbox.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vbox)

	var title = Label.new()
	title.text = "Dashboard"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	title.name = "PageTitle"
	title_vbox.add_child(title)

	var subtitle = Label.new()
	subtitle.text = "Gameweek 28 • Premier Fantasy League"
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	subtitle.name = "PageSubtitle"
	title_vbox.add_child(subtitle)

func _build_hero_stats() -> void:
	var grid = GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	add_child(grid)

	var stats = [
		{"label": "My Points",     "value": "87",    "sub": "+15 this GW",  "highlight": true},
		{"label": "League Rank",   "value": "#3",    "sub": "▲ 1 place",    "highlight": false},
		{"label": "Top Score GW",  "value": "91",    "sub": "Neon Falcons", "highlight": false},
		{"label": "Avg Score GW",  "value": "67.0",  "sub": "This gameweek","highlight": false},
	]

	for stat in stats:
		var card = _make_stat_hero_card(stat["label"], stat["value"], stat["sub"], stat["highlight"])
		grid.add_child(card)

func _make_stat_hero_card(label: String, value: String, sub: String, highlight: bool) -> PanelContainer:
	var bg = StyleBoxFlat.new()
	bg.corner_radius_top_left = 10
	bg.corner_radius_top_right = 10
	bg.corner_radius_bottom_left = 10
	bg.corner_radius_bottom_right = 10
	bg.content_margin_left = 16
	bg.content_margin_right = 16
	bg.content_margin_top = 16
	bg.content_margin_bottom = 16
	if highlight:
		bg.bg_color = ThemeManager.c("accent")
		bg.shadow_color = ThemeManager.c("accent")
		bg.shadow_color.a = 0.35
		bg.shadow_size = 8
		bg.shadow_offset = Vector2(0, 4)
	else:
		bg.bg_color = ThemeManager.c("bg_card")
		bg.border_color = ThemeManager.c("border")
		bg.border_width_left = 1
		bg.border_width_right = 1
		bg.border_width_top = 1
		bg.border_width_bottom = 1
		bg.shadow_color = Color(0, 0, 0, 0.12)
		bg.shadow_size = 4
		bg.shadow_offset = Vector2(0, 2)

	var card = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", bg)
	card.set_meta("bg_style", bg)
	card.set_meta("is_highlight", highlight)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	card.add_child(vbox)

	var lbl = Label.new()
	lbl.text = label
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color.WHITE if highlight else ThemeManager.c("text_muted"))
	lbl.name = "HeroCardLabel"
	vbox.add_child(lbl)

	var val_lbl = Label.new()
	val_lbl.text = value
	val_lbl.add_theme_font_size_override("font_size", 32)
	val_lbl.add_theme_color_override("font_color", Color.WHITE if highlight else ThemeManager.c("text_primary"))
	val_lbl.name = "HeroCardValue"
	vbox.add_child(val_lbl)

	var sub_lbl = Label.new()
	sub_lbl.text = sub
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", Color(1,1,1,0.7) if highlight else ThemeManager.c("text_muted"))
	sub_lbl.name = "HeroCardSub"
	vbox.add_child(sub_lbl)

	return card

func _build_main_grid() -> void:
	var hbox = HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 16)
	add_child(hbox)

	# Left column: standings
	var left_col = VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 16)
	hbox.add_child(left_col)

	_build_standings_card(left_col)

	# Right column: top players + fixtures
	var right_col = VBoxContainer.new()
	right_col.custom_minimum_size.x = 320
	right_col.add_theme_constant_override("separation", 16)
	hbox.add_child(right_col)

	_build_top_players_card(right_col)
	_build_recent_fixtures_card(right_col)

func _build_standings_card(parent: VBoxContainer) -> void:
	var card = _make_card("League Standings", parent)
	var content = card.get_content() if card.has_method("get_content") else card

	# Table header
	var header = _make_table_row(["#", "Manager", "Team", "GW", "Total"], true)
	content.add_child(header)

	var div = _make_divider()
	content.add_child(div)

	for entry in DataManager.standings:
		var row = _make_standings_row(entry)
		content.add_child(row)
		if entry != DataManager.standings[-1]:
			content.add_child(_make_light_divider())

	# View all button
	var btn_container = HBoxContainer.new()
	btn_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_container.add_child(spacer)
	var view_all = Button.new()
	view_all.flat = true
	view_all.text = "View full table →"
	view_all.add_theme_font_size_override("font_size", 13)
	view_all.add_theme_color_override("font_color", ThemeManager.c("accent"))
	view_all.pressed.connect(func(): NavigationManager.navigate_to(NavigationManager.Screen.LEAGUES))
	btn_container.add_child(view_all)
	content.add_child(btn_container)

func _make_standings_row(entry: Dictionary) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 44

	var rank_lbl = Label.new()
	rank_lbl.text = str(entry["rank"])
	rank_lbl.custom_minimum_size.x = 24
	rank_lbl.add_theme_font_size_override("font_size", 13)
	rank_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(rank_lbl)

	# Rank arrow
	var arrow_script = load("res://scenes/components/RankArrow.gd")
	var arrow = arrow_script.new()
	arrow.setup(entry["rank"], entry["prev_rank"])
	arrow.custom_minimum_size.x = 32
	row.add_child(arrow)

	var manager_lbl = Label.new()
	manager_lbl.text = entry["manager"]
	manager_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	manager_lbl.add_theme_font_size_override("font_size", 13)
	manager_lbl.add_theme_color_override("font_color", ThemeManager.c("text_secondary"))
	row.add_child(manager_lbl)

	var team_lbl = Label.new()
	team_lbl.text = entry["team_name"]
	team_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	team_lbl.add_theme_font_size_override("font_size", 13)
	team_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	row.add_child(team_lbl)

	var gw_lbl = Label.new()
	gw_lbl.text = str(entry["gw_points"])
	gw_lbl.custom_minimum_size.x = 40
	gw_lbl.add_theme_font_size_override("font_size", 13)
	gw_lbl.add_theme_color_override("font_color", ThemeManager.c("text_secondary"))
	gw_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(gw_lbl)

	var pts_lbl = Label.new()
	pts_lbl.text = str(entry["total_points"])
	pts_lbl.custom_minimum_size.x = 52
	pts_lbl.add_theme_font_size_override("font_size", 14)
	pts_lbl.add_theme_color_override("font_color", ThemeManager.c("accent"))
	pts_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(pts_lbl)

	return row

func _build_top_players_card(parent: VBoxContainer) -> void:
	var card = _make_card("Top Performers", parent)
	var content = card.get_content() if card.has_method("get_content") else card

	var top = DataManager.get_top_scorers(5)
	for i in top.size():
		var player = top[i]
		var row = _make_player_row(player, i + 1)
		content.add_child(row)
		if i < top.size() - 1:
			content.add_child(_make_light_divider())

	var btn_container = HBoxContainer.new()
	btn_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_container.add_child(spacer)
	var view_all = Button.new()
	view_all.flat = true
	view_all.text = "All players →"
	view_all.add_theme_font_size_override("font_size", 13)
	view_all.add_theme_color_override("font_color", ThemeManager.c("accent"))
	view_all.pressed.connect(func(): NavigationManager.navigate_to(NavigationManager.Screen.PLAYERS))
	btn_container.add_child(view_all)
	content.add_child(btn_container)

func _make_player_row(player: Dictionary, rank: int) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	row.custom_minimum_size.y = 48

	var rank_lbl = Label.new()
	rank_lbl.text = str(rank)
	rank_lbl.custom_minimum_size.x = 16
	rank_lbl.add_theme_font_size_override("font_size", 12)
	rank_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(rank_lbl)

	var avatar_script = load("res://scenes/components/PlayerAvatar.gd")
	var avatar = avatar_script.new()
	avatar.player_name = player["name"]
	avatar.position_tag = player["position"]
	avatar.avatar_size = 36
	row.add_child(avatar)

	var info_vbox = VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 2)
	row.add_child(info_vbox)

	var name_hbox = HBoxContainer.new()
	name_hbox.add_theme_constant_override("separation", 6)
	info_vbox.add_child(name_hbox)

	var name_lbl = Label.new()
	name_lbl.text = player["name"]
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	name_hbox.add_child(name_lbl)

	var pos_script = load("res://scenes/components/PositionChip.gd")
	var pos_chip = pos_script.new()
	pos_chip.pos_tag = player["position"]
	name_hbox.add_child(pos_chip)

	var club_lbl = Label.new()
	club_lbl.text = player["club"]
	club_lbl.add_theme_font_size_override("font_size", 11)
	club_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	info_vbox.add_child(club_lbl)

	var pts_lbl = Label.new()
	pts_lbl.text = str(player["points"]) + " pts"
	pts_lbl.add_theme_font_size_override("font_size", 14)
	pts_lbl.add_theme_color_override("font_color", ThemeManager.c("accent"))
	pts_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(pts_lbl)

	return row

func _build_recent_fixtures_card(parent: VBoxContainer) -> void:
	var card = _make_card("Recent Fixtures", parent)
	var content = card.get_content() if card.has_method("get_content") else card

	var recent = DataManager.fixtures.filter(func(f): return f["status"] == "FT")
	for i in recent.size():
		var fix = recent[i]
		var row = _make_fixture_row(fix)
		content.add_child(row)
		if i < recent.size() - 1:
			content.add_child(_make_light_divider())

func _make_fixture_row(fix: Dictionary) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)
	row.custom_minimum_size.y = 40

	var home = Label.new()
	home.text = fix["home"]
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	home.add_theme_font_size_override("font_size", 12)
	home.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	row.add_child(home)

	var score_bg = StyleBoxFlat.new()
	score_bg.bg_color = ThemeManager.c("bg_elevated")
	score_bg.corner_radius_top_left = 4
	score_bg.corner_radius_top_right = 4
	score_bg.corner_radius_bottom_left = 4
	score_bg.corner_radius_bottom_right = 4
	score_bg.content_margin_left = 8
	score_bg.content_margin_right = 8
	score_bg.content_margin_top = 4
	score_bg.content_margin_bottom = 4
	var score_panel = PanelContainer.new()
	score_panel.add_theme_stylebox_override("panel", score_bg)
	var score_lbl = Label.new()
	score_lbl.text = str(fix["home_score"]) + " - " + str(fix["away_score"])
	score_lbl.add_theme_font_size_override("font_size", 12)
	score_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	score_panel.add_child(score_lbl)
	row.add_child(score_panel)

	var away = Label.new()
	away.text = fix["away"]
	away.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	away.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	away.add_theme_font_size_override("font_size", 12)
	away.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	row.add_child(away)

	return row

# -------------------------------------------------------------------------
# Helpers
# -------------------------------------------------------------------------
func _make_card(title: String, parent: Node) -> PanelContainer:
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.show_title = true
	card.title = title
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(card)
	return card

func _make_table_row(cols: Array, is_header: bool) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	var color = ThemeManager.c("text_muted") if is_header else ThemeManager.c("text_primary")
	var sizes = [24, 32, -1, -1, 40, 52]
	for i in cols.size():
		var lbl = Label.new()
		lbl.text = cols[i]
		lbl.add_theme_font_size_override("font_size", 11 if is_header else 13)
		lbl.add_theme_color_override("font_color", color)
		if i < sizes.size() and sizes[i] > 0:
			lbl.custom_minimum_size.x = sizes[i]
		else:
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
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
	var title_node = find_child("PageTitle", true, false) as Label
	if title_node:
		title_node.add_theme_color_override("font_color", p["text_primary"])
	var sub_node = find_child("PageSubtitle", true, false) as Label
	if sub_node:
		sub_node.add_theme_color_override("font_color", p["text_muted"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
