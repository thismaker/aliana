# TeamsScreen.gd
# Grid of team cards with manager info, points, formation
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
	var hdr = VBoxContainer.new()
	hdr.add_theme_constant_override("separation", 2)
	add_child(hdr)

	var title = Label.new()
	title.text = "Teams"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	title.name = "PageTitle"
	hdr.add_child(title)

	var sub = Label.new()
	sub.text = "All managers and their squads"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	sub.name = "PageSub"
	hdr.add_child(sub)

	# Grid of team cards
	var grid = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	add_child(grid)

	for team in DataManager.teams:
		var card = _build_team_card(team)
		grid.add_child(card)

func _build_team_card(team: Dictionary) -> PanelContainer:
	var bg = StyleBoxFlat.new()
	bg.corner_radius_top_left = 10
	bg.corner_radius_top_right = 10
	bg.corner_radius_bottom_left = 10
	bg.corner_radius_bottom_right = 10
	bg.content_margin_left = 0
	bg.content_margin_right = 0
	bg.content_margin_top = 0
	bg.content_margin_bottom = 0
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

	var outer_vbox = VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 0)
	card.add_child(outer_vbox)

	# Coloured header band
	var header_bg = StyleBoxFlat.new()
	header_bg.bg_color = ThemeManager.c("accent")
	header_bg.bg_color.a = 0.15
	header_bg.corner_radius_top_left = 10
	header_bg.corner_radius_top_right = 10
	header_bg.content_margin_left = 16
	header_bg.content_margin_right = 16
	header_bg.content_margin_top = 14
	header_bg.content_margin_bottom = 14
	var header_panel = PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", header_bg)
	outer_vbox.add_child(header_panel)

	var header_hbox = HBoxContainer.new()
	header_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_theme_constant_override("separation", 12)
	header_panel.add_child(header_hbox)

	# Team initial badge
	var badge_bg = StyleBoxFlat.new()
	badge_bg.bg_color = ThemeManager.c("accent")
	badge_bg.corner_radius_top_left = 8
	badge_bg.corner_radius_top_right = 8
	badge_bg.corner_radius_bottom_left = 8
	badge_bg.corner_radius_bottom_right = 8
	badge_bg.content_margin_left = 12
	badge_bg.content_margin_right = 12
	badge_bg.content_margin_top = 8
	badge_bg.content_margin_bottom = 8
	var badge = PanelContainer.new()
	badge.add_theme_stylebox_override("panel", badge_bg)
	var badge_lbl = Label.new()
	badge_lbl.text = team["name"].substr(0, 2).to_upper()
	badge_lbl.add_theme_font_size_override("font_size", 16)
	badge_lbl.add_theme_color_override("font_color", Color.WHITE)
	badge.add_child(badge_lbl)
	header_hbox.add_child(badge)

	var title_vbox = VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vbox.add_theme_constant_override("separation", 2)
	header_hbox.add_child(title_vbox)

	var team_name = Label.new()
	team_name.text = team["name"]
	team_name.add_theme_font_size_override("font_size", 15)
	team_name.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	title_vbox.add_child(team_name)

	var manager_lbl = Label.new()
	manager_lbl.text = "by " + team["manager"]
	manager_lbl.add_theme_font_size_override("font_size", 12)
	manager_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	title_vbox.add_child(manager_lbl)

	# Rank badge
	var rank_vbox = VBoxContainer.new()
	rank_vbox.add_theme_constant_override("separation", 2)
	header_hbox.add_child(rank_vbox)

	var rank_num = Label.new()
	rank_num.text = "#" + str(team["rank"])
	rank_num.add_theme_font_size_override("font_size", 20)
	rank_num.add_theme_color_override("font_color", ThemeManager.c("accent"))
	rank_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_vbox.add_child(rank_num)

	var rank_lbl = Label.new()
	rank_lbl.text = "Rank"
	rank_lbl.add_theme_font_size_override("font_size", 10)
	rank_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_vbox.add_child(rank_lbl)

	# Body section
	var body_margin = MarginContainer.new()
	body_margin.add_theme_constant_override("margin_left", 16)
	body_margin.add_theme_constant_override("margin_right", 16)
	body_margin.add_theme_constant_override("margin_top", 12)
	body_margin.add_theme_constant_override("margin_bottom", 16)
	outer_vbox.add_child(body_margin)

	var body_vbox = VBoxContainer.new()
	body_vbox.add_theme_constant_override("separation", 12)
	body_margin.add_child(body_vbox)

	# Stats row
	var stats_hbox = HBoxContainer.new()
	stats_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_hbox.add_theme_constant_override("separation", 8)
	body_vbox.add_child(stats_hbox)

	var stat_data = [
		{"label": "TOTAL", "value": str(team["total_points"])},
		{"label": "GW PTS", "value": str(team["gameweek_points"])},
		{"label": "BUDGET", "value": "£" + str(team["budget"]) + "m"},
		{"label": "FORM", "value": team["formation"]},
	]
	for stat in stat_data:
		var badge_script = load("res://scenes/components/StatBadge.gd")
		var stat_badge = badge_script.new()
		stat_badge.label_text = stat["label"]
		stat_badge.value_text = stat["value"]
		stat_badge.highlight = stat["label"] == "TOTAL"
		stat_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stats_hbox.add_child(stat_badge)

	# Action buttons
	var btn_hbox = HBoxContainer.new()
	btn_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_hbox.add_theme_constant_override("separation", 8)
	body_vbox.add_child(btn_hbox)

	var btn_script = load("res://scenes/components/AppButton.gd")
	var view_btn = btn_script.new()
	view_btn.text = "View Squad"
	view_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tid = team["id"]
	view_btn.pressed.connect(func(): NavigationManager.navigate_to(NavigationManager.Screen.TEAM_DETAIL, {"team_id": tid}))
	btn_hbox.add_child(view_btn)

	var transfers_btn = btn_script.new()
	transfers_btn.text = "Transfers: %d" % team["transfers_made"]
	transfers_btn.variant = 1  # SECONDARY
	transfers_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_hbox.add_child(transfers_btn)

	return card

func _apply_theme() -> void:
	var p = ThemeManager.palette
	var t = find_child("PageTitle", true, false) as Label
	if t: t.add_theme_color_override("font_color", p["text_primary"])
	var s = find_child("PageSub", true, false) as Label
	if s: s.add_theme_color_override("font_color", p["text_muted"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
