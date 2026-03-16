# PlayersScreen.gd
# Full player stats table with filtering by position
extends VBoxContainer

var _filter_position: String = "ALL"
var _player_rows_container: VBoxContainer
var _filter_buttons: Array[Button] = []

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
	title.text = "Players"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	title.name = "PageTitle"
	hdr.add_child(title)

	var sub = Label.new()
	sub.text = "Player statistics and rankings"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	sub.name = "PageSub"
	hdr.add_child(sub)

	# Filter bar
	_build_filter_bar()

	# Player table card
	var card_script = load("res://scenes/components/AppCard.gd")
	var card = card_script.new()
	card.show_title = false
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(card)

	var content = card.get_content()
	_build_table_header(content)

	var div_script = load("res://scenes/components/Divider.gd")
	content.add_child(div_script.new())

	_player_rows_container = VBoxContainer.new()
	_player_rows_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_player_rows_container.add_theme_constant_override("separation", 0)
	content.add_child(_player_rows_container)

	_populate_players()

func _build_filter_bar() -> void:
	var filter_hbox = HBoxContainer.new()
	filter_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_hbox.add_theme_constant_override("separation", 8)
	add_child(filter_hbox)

	var positions = ["ALL", "GKP", "DEF", "MID", "FWD"]
	for pos in positions:
		var btn = _make_filter_button(pos)
		filter_hbox.add_child(btn)
		_filter_buttons.append(btn)

	# Spacer
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_hbox.add_child(spacer)

	# Sort hint
	var sort_lbl = Label.new()
	sort_lbl.text = "Sorted by total points"
	sort_lbl.add_theme_font_size_override("font_size", 12)
	sort_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	sort_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	filter_hbox.add_child(sort_lbl)

func _make_filter_button(pos: String) -> Button:
	var is_active = pos == _filter_position

	var normal_bg = StyleBoxFlat.new()
	normal_bg.corner_radius_top_left = 6
	normal_bg.corner_radius_top_right = 6
	normal_bg.corner_radius_bottom_left = 6
	normal_bg.corner_radius_bottom_right = 6
	normal_bg.content_margin_left = 14
	normal_bg.content_margin_right = 14
	normal_bg.content_margin_top = 7
	normal_bg.content_margin_bottom = 7

	if is_active:
		normal_bg.bg_color = ThemeManager.c("accent")
	else:
		normal_bg.bg_color = ThemeManager.c("bg_elevated")
		normal_bg.border_color = ThemeManager.c("border")
		normal_bg.border_width_left = 1
		normal_bg.border_width_right = 1
		normal_bg.border_width_top = 1
		normal_bg.border_width_bottom = 1

	var btn = Button.new()
	btn.text = pos
	btn.add_theme_stylebox_override("normal", normal_bg)
	btn.add_theme_stylebox_override("hover", normal_bg)
	btn.add_theme_stylebox_override("pressed", normal_bg)
	btn.add_theme_stylebox_override("focus", normal_bg)
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", Color.WHITE if is_active else ThemeManager.c("text_secondary"))
	btn.pressed.connect(func(): _set_filter(pos))
	return btn

func _set_filter(pos: String) -> void:
	_filter_position = pos
	# Rebuild filter buttons
	for btn in _filter_buttons:
		var is_active = btn.text == pos
		var bg = btn.get_theme_stylebox("normal") as StyleBoxFlat
		if bg:
			if is_active:
				bg.bg_color = ThemeManager.c("accent")
				bg.border_width_left = 0
				bg.border_width_right = 0
				bg.border_width_top = 0
				bg.border_width_bottom = 0
			else:
				bg.bg_color = ThemeManager.c("bg_elevated")
				bg.border_color = ThemeManager.c("border")
				bg.border_width_left = 1
				bg.border_width_right = 1
				bg.border_width_top = 1
				bg.border_width_bottom = 1
		btn.add_theme_color_override("font_color", Color.WHITE if is_active else ThemeManager.c("text_secondary"))
	_populate_players()

func _build_table_header(content: VBoxContainer) -> void:
	var hdr = HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 8)
	hdr.custom_minimum_size.y = 32
	content.add_child(hdr)

	var cols = [
		{"text": "#",       "min_x": 28},
		{"text": "",        "min_x": 44},
		{"text": "Player",  "expand": true},
		{"text": "Pos",     "min_x": 44},
		{"text": "Club",    "expand": true},
		{"text": "Goals",   "min_x": 52},
		{"text": "Assists", "min_x": 56},
		{"text": "Form",    "min_x": 48},
		{"text": "Points",  "min_x": 56},
		{"text": "Price",   "min_x": 56},
	]
	for col in cols:
		var lbl = Label.new()
		lbl.text = col["text"]
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
		if col.has("expand"):
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			lbl.custom_minimum_size.x = col.get("min_x", 0)
		hdr.add_child(lbl)

func _populate_players() -> void:
	for child in _player_rows_container.get_children():
		child.queue_free()

	var sorted = DataManager.players.duplicate()
	sorted.sort_custom(func(a, b): return a["points"] > b["points"])

	var filtered = sorted.filter(func(p): return _filter_position == "ALL" or p["position"] == _filter_position)

	for i in filtered.size():
		var player = filtered[i]
		var row = _make_player_row(player, i + 1)
		_player_rows_container.add_child(row)

		if i < filtered.size() - 1:
			var ld = Control.new()
			ld.custom_minimum_size.y = 1
			ld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_player_rows_container.add_child(ld)

func _make_player_row(player: Dictionary, rank: int) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 52

	var rank_lbl = Label.new()
	rank_lbl.text = str(rank)
	rank_lbl.custom_minimum_size.x = 28
	rank_lbl.add_theme_font_size_override("font_size", 13)
	rank_lbl.add_theme_color_override("font_color", ThemeManager.c("text_muted"))
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(rank_lbl)

	var avatar_script = load("res://scenes/components/PlayerAvatar.gd")
	var av = avatar_script.new()
	av.player_name = player["name"]
	av.position_tag = player["position"]
	av.avatar_size = 38
	var av_c = Control.new()
	av_c.custom_minimum_size = Vector2(44, 44)
	av_c.add_child(av)
	av.position = Vector2(3, 3)
	row.add_child(av_c)

	var name_lbl = Label.new()
	name_lbl.text = player["name"]
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", ThemeManager.c("text_primary"))
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_lbl)

	var pos_script = load("res://scenes/components/PositionChip.gd")
	var pos_chip = pos_script.new()
	pos_chip.pos_tag = player["position"]
	var pos_c = Control.new()
	pos_c.custom_minimum_size = Vector2(44, 44)
	pos_c.add_child(pos_chip)
	pos_chip.set_position(Vector2(0, 12))
	row.add_child(pos_c)

	var club_lbl = Label.new()
	club_lbl.text = player["club"]
	club_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	club_lbl.add_theme_font_size_override("font_size", 12)
	club_lbl.add_theme_color_override("font_color", ThemeManager.c("text_secondary"))
	club_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(club_lbl)

	var num_data = [
		{"value": str(player["goals"]),    "min_x": 52},
		{"value": str(player["assists"]),  "min_x": 56},
		{"value": "%.1f" % player["form"], "min_x": 48},
		{"value": str(player["points"]),   "min_x": 56, "accent": true},
		{"value": "£%.1fm" % player["price"], "min_x": 56},
	]
	for nd in num_data:
		var lbl = Label.new()
		lbl.text = nd["value"]
		lbl.custom_minimum_size.x = nd["min_x"]
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", ThemeManager.c("accent") if nd.get("accent", false) else ThemeManager.c("text_secondary"))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(lbl)

	return row

func _apply_theme() -> void:
	var p = ThemeManager.palette
	var t = find_child("PageTitle", true, false) as Label
	if t: t.add_theme_color_override("font_color", p["text_primary"])
	var s = find_child("PageSub", true, false) as Label
	if s: s.add_theme_color_override("font_color", p["text_muted"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
