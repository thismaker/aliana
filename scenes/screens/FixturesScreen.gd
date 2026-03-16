# FixturesScreen.gd
# Shows real-club fixtures grouped by gameweek with FT scores and upcoming fixtures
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
	title.text = "Fixtures"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	title.name = "PageTitle"
	hdr.add_child(title)

	var sub = Label.new()
	sub.text = "Match results and upcoming games"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	sub.name = "PageSub"
	hdr.add_child(sub)

	# Group fixtures by gameweek
	var gw_map: Dictionary = {}
	for fix in DataManager.fixtures:
		var gw = fix["gw"]
		if not gw_map.has(gw):
			gw_map[gw] = []
		gw_map[gw].append(fix)

	var gw_keys = gw_map.keys()
	gw_keys.sort()

	for gw in gw_keys:
		_build_gw_section(gw, gw_map[gw])

func _build_gw_section(gw: int, fixtures: Array) -> void:
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(card)

	var content = card.get_content()

	# GW header
	var gw_hdr = HBoxContainer.new()
	gw_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gw_hdr.add_theme_constant_override("separation", 12)
	content.add_child(gw_hdr)

	var gw_lbl = Label.new()
	gw_lbl.text = "Gameweek %d" % gw
	gw_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gw_lbl.add_theme_font_size_override("font_size", 16)
	gw_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	gw_hdr.add_child(gw_lbl)

	# Status chip
	var all_ft = fixtures.all(func(f): return f["status"] == "FT")
	var has_live = fixtures.any(func(f): return f["status"] == "LIVE")
	var chip_text = "Full Time" if all_ft else ("Live" if has_live else "Upcoming")
	var chip_color = ThemeManager.c("text_muted") if all_ft else (ThemeManager.c("success") if has_live else ThemeManager.c("warning"))
	var chip = _make_status_chip(chip_text, chip_color)
	gw_hdr.add_child(chip)

	var div_script = load("res://scenes/components/Divider.gd")
	content.add_child(div_script.new())

	# Fixture rows
	for i in fixtures.size():
		var fix = fixtures[i]
		var row = _make_fixture_row(fix)
		content.add_child(row)
		if i < fixtures.size() - 1:
			var ld = Control.new()
			ld.custom_minimum_size.y = 1
			ld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			content.add_child(ld)

func _make_fixture_row(fix: Dictionary) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 52

	# Home team
	var home_hbox = HBoxContainer.new()
	home_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_hbox.add_theme_constant_override("separation", 8)
	row.add_child(home_hbox)

	var home_spacer = Control.new()
	home_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_hbox.add_child(home_spacer)

	var home_lbl = Label.new()
	home_lbl.text = fix["home"]
	home_lbl.add_theme_font_size_override("font_size", 14)
	home_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	home_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	home_hbox.add_child(home_lbl)

	# Score / vs
	var score_area = VBoxContainer.new()
	score_area.custom_minimum_size.x = 100
	score_area.add_theme_constant_override("separation", 2)
	row.add_child(score_area)

	if fix["status"] == "FT":
		var score_bg = StyleBoxFlat.new()
		score_bg.bg_color = ThemeManager.c("bg_elevated")
		score_bg.corner_radius_top_left = 6
		score_bg.corner_radius_top_right = 6
		score_bg.corner_radius_bottom_left = 6
		score_bg.corner_radius_bottom_right = 6
		score_bg.content_margin_left = 14
		score_bg.content_margin_right = 14
		score_bg.content_margin_top = 6
		score_bg.content_margin_bottom = 6
		var score_panel = PanelContainer.new()
		score_panel.add_theme_stylebox_override("panel", score_bg)
		score_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var score_lbl = Label.new()
		score_lbl.text = "%d — %d" % [fix["home_score"], fix["away_score"]]
		score_lbl.add_theme_font_size_override("font_size", 16)
		score_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
		score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		score_panel.add_child(score_lbl)
		score_area.add_child(score_panel)

		var ft_lbl = Label.new()
		ft_lbl.text = "FT"
		ft_lbl.add_theme_font_size_override("font_size", 10)
		ft_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		ft_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		score_area.add_child(ft_lbl)
	else:
		var vs_bg = StyleBoxFlat.new()
		vs_bg.bg_color = ThemeManager.c("warning")
		vs_bg.bg_color.a = 0.15
		vs_bg.border_color = ThemeManager.c("warning")
		vs_bg.border_color.a = 0.4
		vs_bg.border_width_left = 1
		vs_bg.border_width_right = 1
		vs_bg.border_width_top = 1
		vs_bg.border_width_bottom = 1
		vs_bg.corner_radius_top_left = 6
		vs_bg.corner_radius_top_right = 6
		vs_bg.corner_radius_bottom_left = 6
		vs_bg.corner_radius_bottom_right = 6
		vs_bg.content_margin_left = 14
		vs_bg.content_margin_right = 14
		vs_bg.content_margin_top = 6
		vs_bg.content_margin_bottom = 6
		var vs_panel = PanelContainer.new()
		vs_panel.add_theme_stylebox_override("panel", vs_bg)
		vs_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var vs_lbl = Label.new()
		vs_lbl.text = "vs"
		vs_lbl.add_theme_font_size_override("font_size", 14)
		vs_lbl.add_theme_color_override("font_color", ThemeManager.c("warning"))
		vs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vs_panel.add_child(vs_lbl)
		score_area.add_child(vs_panel)

		var upcoming_lbl = Label.new()
		upcoming_lbl.text = "Upcoming"
		upcoming_lbl.add_theme_font_size_override("font_size", 10)
		upcoming_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		upcoming_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		score_area.add_child(upcoming_lbl)

	# Away team
	var away_hbox = HBoxContainer.new()
	away_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	away_hbox.add_theme_constant_override("separation", 8)
	row.add_child(away_hbox)

	var away_lbl = Label.new()
	away_lbl.text = fix["away"]
	away_lbl.add_theme_font_size_override("font_size", 14)
	away_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	away_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	away_hbox.add_child(away_lbl)

	var away_spacer = Control.new()
	away_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	away_hbox.add_child(away_spacer)

	return row

func _make_status_chip(text: String, color: Color) -> PanelContainer:
	var bg = StyleBoxFlat.new()
	bg.bg_color = color
	bg.bg_color.a = 0.15
	bg.border_color = color
	bg.border_color.a = 0.5
	bg.border_width_left = 1
	bg.border_width_right = 1
	bg.border_width_top = 1
	bg.border_width_bottom = 1
	bg.corner_radius_top_left = 12
	bg.corner_radius_top_right = 12
	bg.corner_radius_bottom_left = 12
	bg.corner_radius_bottom_right = 12
	bg.content_margin_left = 10
	bg.content_margin_right = 10
	bg.content_margin_top = 4
	bg.content_margin_bottom = 4
	var panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", bg)
	var lbl = Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", color)
	panel.add_child(lbl)
	return panel

func _apply_theme() -> void:
	var p = ThemeManager.palette
	var t = find_child("PageTitle", true, false) as Label
	if t: t.add_theme_color_override("font_color", p["text_primary"])
	var s = find_child("PageSub", true, false) as Label
	if s: s.add_theme_color_override("font_color", p["text_muted"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
