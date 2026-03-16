# TeamDetailScreen.gd
# Shows full squad, captain, formation, budget and player stats for one team
extends VBoxContainer

var _team_id: int = 1

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 20)

func setup(params: Dictionary) -> void:
	_team_id = params.get("team_id", 1)
	_build()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _build() -> void:
	var team = DataManager.get_team(_team_id)
	if team.is_empty():
		var err = Label.new()
		err.text = "Team not found."
		add_child(err)
		return

	# Back + title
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
	title.text = team["name"]
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	title_vbox.add_child(title)

	var meta = Label.new()
	meta.text = "Managed by %s  •  Rank #%d  •  %s" % [team["manager"], team["rank"], team["formation"]]
	meta.add_theme_font_size_override("font_size", 13)
	meta.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	title_vbox.add_child(meta)

	# Hero stats bar
	_build_team_hero_stats(team)

	# Main two-column layout
	var main_hbox = HBoxContainer.new()
	main_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_hbox.add_theme_constant_override("separation", 16)
	add_child(main_hbox)

	var left_col = VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 12)
	main_hbox.add_child(left_col)

	var right_col = VBoxContainer.new()
	right_col.custom_minimum_size.x = 280
	right_col.add_theme_constant_override("separation", 12)
	main_hbox.add_child(right_col)

	_build_squad_card(left_col, team)
	_build_team_info_card(right_col, team)

func _build_team_hero_stats(team: Dictionary) -> void:
	var grid = GridContainer.new()
	grid.columns = 5
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	add_child(grid)

	var stats = [
		{"label": "TOTAL PTS",  "value": str(team["total_points"]),        "highlight": true},
		{"label": "GW POINTS",  "value": str(team["gameweek_points"]),     "highlight": false},
		{"label": "RANK",       "value": "#" + str(team["rank"]),          "highlight": false},
		{"label": "BUDGET",     "value": "£" + str(team["budget"]) + "m", "highlight": false},
		{"label": "TRANSFERS",  "value": str(team["transfers_made"]),      "highlight": false},
	]
	for stat in stats:
		var badge_script = load("res://scenes/components/StatBadge.gd")
		var b = badge_script.new()
		b.label_text = stat["label"]
		b.value_text = stat["value"]
		b.highlight = stat["highlight"]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)

func _build_squad_card(parent: VBoxContainer, team: Dictionary) -> void:
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.show_title = true
	card.title = "Squad"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(card)

	var content = card.get_content()

	# Table header
	var hdr = HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 8)
	hdr.custom_minimum_size.y = 28
	content.add_child(hdr)

	var hdr_cols = [
		{"text": "", "min_x": 44},
		{"text": "Player", "expand": true},
		{"text": "Club", "expand": true},
		{"text": "Goals", "min_x": 48},
		{"text": "Assists", "min_x": 56},
		{"text": "Form", "min_x": 44},
		{"text": "Pts", "min_x": 44},
		{"text": "Price", "min_x": 52},
	]
	for col in hdr_cols:
		var lbl = Label.new()
		lbl.text = col["text"]
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		if col.has("expand"):
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			lbl.custom_minimum_size.x = col.get("min_x", 0)
		hdr.add_child(lbl)

	var div_script = load("res://scenes/components/Divider.gd")
	content.add_child(div_script.new())

	var players = DataManager.get_players_for_team(team["id"])
	# Sort by position order
	var pos_order = {"GKP": 0, "DEF": 1, "MID": 2, "FWD": 3}
	players.sort_custom(func(a, b): return pos_order.get(a["position"], 9) < pos_order.get(b["position"], 9))

	var current_pos = ""
	for player in players:
		# Position group header
		if player["position"] != current_pos:
			current_pos = player["position"]
			var pos_hdr = HBoxContainer.new()
			pos_hdr.custom_minimum_size.y = 24
			content.add_child(pos_hdr)
			var pos_lbl = Label.new()
			match current_pos:
				"GKP": pos_lbl.text = "Goalkeeper"
				"DEF": pos_lbl.text = "Defenders"
				"MID": pos_lbl.text = "Midfielders"
				"FWD": pos_lbl.text = "Forwards"
			pos_lbl.add_theme_font_size_override("font_size", 11)
			pos_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
			pos_hdr.add_child(pos_lbl)

		var row = _make_player_row(player, team)
		content.add_child(row)

		var ld = Control.new()
		ld.custom_minimum_size.y = 1
		ld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		content.add_child(ld)

func _make_player_row(player: Dictionary, team: Dictionary) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 48

	# Avatar
	var avatar_script = load("res://scenes/components/PlayerAvatar.gd")
	var av = avatar_script.new()
	av.player_name = player["name"]
	av.position_tag = player["position"]
	av.avatar_size = 36
	var av_container = Control.new()
	av_container.custom_minimum_size = Vector2(44, 44)
	av_container.add_child(av)
	av.position = Vector2(4, 4)
	row.add_child(av_container)

	# Name + captain badge
	var name_vbox = VBoxContainer.new()
	name_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_vbox.add_theme_constant_override("separation", 2)
	row.add_child(name_vbox)

	var name_hbox = HBoxContainer.new()
	name_hbox.add_theme_constant_override("separation", 6)
	name_vbox.add_child(name_hbox)

	var name_lbl = Label.new()
	name_lbl.text = player["name"]
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	name_hbox.add_child(name_lbl)

	# Captain / vice badge
	if player["id"] == team.get("captain_id", -1):
		var cap = _make_mini_badge("C", ThemeManager.c("accent"))
		name_hbox.add_child(cap)
	elif player["id"] == team.get("vice_captain_id", -1):
		var vc = _make_mini_badge("V", ThemeManager.c("text_secondary"))
		name_hbox.add_child(vc)

	var pos_script = load("res://scenes/components/PositionChip.gd")
	var pos_chip = pos_script.new()
	pos_chip.pos_tag = player["position"]
	name_vbox.add_child(pos_chip)

	# Club
	var club_lbl = Label.new()
	club_lbl.text = player["club"]
	club_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	club_lbl.add_theme_font_size_override("font_size", 12)
	club_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	club_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(club_lbl)

	var stats_data = [
		{"value": str(player["goals"]), "min_x": 48},
		{"value": str(player["assists"]), "min_x": 56},
		{"value": "%.1f" % player["form"], "min_x": 44},
		{"value": str(player["points"]), "min_x": 44, "accent": true},
		{"value": "£%.1fm" % player["price"], "min_x": 52},
	]
	for stat in stats_data:
		var lbl = Label.new()
		lbl.text = stat["value"]
		lbl.custom_minimum_size.x = stat["min_x"]
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", ThemeManager.c("accent") if stat.get("accent", false) else ThemeManager.c("text_secondary"))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(lbl)

	return row

func _make_mini_badge(text: String, color: Color) -> PanelContainer:
	var bg = StyleBoxFlat.new()
	bg.bg_color = color
	bg.corner_radius_top_left = 3
	bg.corner_radius_top_right = 3
	bg.corner_radius_bottom_left = 3
	bg.corner_radius_bottom_right = 3
	bg.content_margin_left = 4
	bg.content_margin_right = 4
	bg.content_margin_top = 1
	bg.content_margin_bottom = 1
	var panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", bg)
	var lbl = Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	panel.add_child(lbl)
	return panel

func _build_team_info_card(parent: VBoxContainer, team: Dictionary) -> void:
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.show_title = true
	card.title = "Team Info"
	parent.add_child(card)
	var content = card.get_content()

	var captain = DataManager.get_player(team.get("captain_id", -1))
	var vice = DataManager.get_player(team.get("vice_captain_id", -1))

	var rows = [
		["Formation",  team["formation"]],
		["Captain",    captain.get("name", "—")],
		["Vice Capt.", vice.get("name", "—")],
		["Budget",     "£%.1fm" % team["budget"]],
		["Transfers",  "%d made, %d left" % [team["transfers_made"], team["transfers_remaining"]]],
		["Overall Rank", "#" + str(team["rank"])],
	]
	for row_data in rows:
		var hbox = HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.custom_minimum_size.y = 32
		content.add_child(hbox)

		var k = Label.new()
		k.text = row_data[0]
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.add_theme_font_size_override("font_size", 13)
		k.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		hbox.add_child(k)

		var v = Label.new()
		v.text = row_data[1]
		v.add_theme_font_size_override("font_size", 13)
		v.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
		hbox.add_child(v)

		var ld = Control.new()
		ld.custom_minimum_size.y = 1
		ld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		content.add_child(ld)

func _apply_theme() -> void:
	pass

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
