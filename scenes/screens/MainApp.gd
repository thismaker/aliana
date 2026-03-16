# MainApp.gd
# Root application scene - manages the app shell: sidebar, topbar, content area
extends Control

const NAV_ITEMS = [
	{"icon": "⌂",  "label": "Dashboard",  "screen": NavigationManager.Screen.DASHBOARD},
	{"icon": "◎",  "label": "Leagues",    "screen": NavigationManager.Screen.LEAGUES},
	{"icon": "◈",  "label": "Teams",      "screen": NavigationManager.Screen.TEAMS},
	{"icon": "◉",  "label": "Players",    "screen": NavigationManager.Screen.PLAYERS},
	{"icon": "◷",  "label": "Fixtures",   "screen": NavigationManager.Screen.FIXTURES},
]

var _bg: StyleBoxFlat
var _sidebar_bg: StyleBoxFlat
var _topbar_bg: StyleBoxFlat
var _root_vbox: VBoxContainer
var _content_hbox: HBoxContainer
var _sidebar: VBoxContainer
var _topbar: PanelContainer
var _content_area: MarginContainer
var _nav_buttons: Array = []
var _theme_toggle: Button
var _current_screen_node: Control

# Screen script paths
const SCREEN_PATHS = {
	NavigationManager.Screen.DASHBOARD:    "res://scenes/screens/DashboardScreen.gd",
	NavigationManager.Screen.LEAGUES:      "res://scenes/screens/LeaguesScreen.gd",
	NavigationManager.Screen.LEAGUE_DETAIL:"res://scenes/screens/LeagueDetailScreen.gd",
	NavigationManager.Screen.TEAMS:        "res://scenes/screens/TeamsScreen.gd",
	NavigationManager.Screen.TEAM_DETAIL:  "res://scenes/screens/TeamDetailScreen.gd",
	NavigationManager.Screen.PLAYERS:      "res://scenes/screens/PlayersScreen.gd",
	NavigationManager.Screen.FIXTURES:     "res://scenes/screens/FixturesScreen.gd",
}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_layout()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)
	NavigationManager.screen_changed.connect(_on_screen_changed)
	# Start on dashboard
	_load_screen(NavigationManager.Screen.DASHBOARD, {})
	_update_nav_active(NavigationManager.Screen.DASHBOARD)

# -------------------------------------------------------------------------
# Layout construction
# -------------------------------------------------------------------------
func _build_layout() -> void:
	# Root background
	_bg = StyleBoxFlat.new()
	var root_panel = PanelContainer.new()
	root_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_panel.add_theme_stylebox_override("panel", _bg)
	add_child(root_panel)

	_root_vbox = VBoxContainer.new()
	_root_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_vbox.add_theme_constant_override("separation", 0)
	root_panel.add_child(_root_vbox)

	_build_topbar()
	_build_body()

func _build_topbar() -> void:
	_topbar_bg = StyleBoxFlat.new()
	_topbar = PanelContainer.new()
	_topbar.custom_minimum_size.y = 56
	_topbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_topbar.add_theme_stylebox_override("panel", _topbar_bg)
	_root_vbox.add_child(_topbar)

	var hbox = HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 0)
	_topbar.add_child(hbox)

	# Logo area
	var logo_container = HBoxContainer.new()
	logo_container.custom_minimum_size.x = 220
	logo_container.add_theme_constant_override("separation", 8)
	logo_container.add_theme_constant_override("margin_left", 16)
	hbox.add_child(logo_container)

	var logo_accent = ColorRect.new()
	logo_accent.custom_minimum_size = Vector2(4, 32)
	logo_container.add_child(logo_accent)
	logo_accent.color = ThemeManager.c("accent")

	var logo_vbox = VBoxContainer.new()
	logo_vbox.add_theme_constant_override("separation", 0)
	logo_container.add_child(logo_vbox)

	var logo_label = Label.new()
	logo_label.text = "ALIANA"
	logo_label.add_theme_font_size_override("font_size", 20)
	logo_label.name = "LogoLabel"
	logo_vbox.add_child(logo_label)

	var logo_sub = Label.new()
	logo_sub.text = "Fantasy Football"
	logo_sub.add_theme_font_size_override("font_size", 10)
	logo_sub.name = "LogoSub"
	logo_vbox.add_child(logo_sub)

	# Spacer
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)

	# Gameweek indicator
	var gw_container = HBoxContainer.new()
	gw_container.add_theme_constant_override("separation", 4)
	hbox.add_child(gw_container)

	var gw_label = Label.new()
	gw_label.text = "GW 28"
	gw_label.add_theme_font_size_override("font_size", 13)
	gw_label.name = "GwLabel"
	gw_container.add_child(gw_label)

	var gw_chip_bg = StyleBoxFlat.new()
	gw_chip_bg.bg_color = ThemeManager.c("accent")
	gw_chip_bg.corner_radius_top_left = 4
	gw_chip_bg.corner_radius_top_right = 4
	gw_chip_bg.corner_radius_bottom_left = 4
	gw_chip_bg.corner_radius_bottom_right = 4
	gw_chip_bg.content_margin_left = 8
	gw_chip_bg.content_margin_right = 8
	gw_chip_bg.content_margin_top = 3
	gw_chip_bg.content_margin_bottom = 3
	var gw_chip = PanelContainer.new()
	gw_chip.add_theme_stylebox_override("panel", gw_chip_bg)
	var gw_chip_label = Label.new()
	gw_chip_label.text = "LIVE"
	gw_chip_label.add_theme_font_size_override("font_size", 10)
	gw_chip_label.add_theme_color_override("font_color", Color.WHITE)
	gw_chip.add_child(gw_chip_label)
	gw_container.add_child(gw_chip)

	# Right margin spacer
	var right_spacer = Control.new()
	right_spacer.custom_minimum_size.x = 16
	hbox.add_child(right_spacer)

	# Theme toggle
	_theme_toggle = Button.new()
	_theme_toggle.text = "☀"
	_theme_toggle.flat = true
	_theme_toggle.custom_minimum_size = Vector2(44, 44)
	_theme_toggle.add_theme_font_size_override("font_size", 18)
	_theme_toggle.pressed.connect(_on_theme_toggle_pressed)
	hbox.add_child(_theme_toggle)

	var right_spacer2 = Control.new()
	right_spacer2.custom_minimum_size.x = 8
	hbox.add_child(right_spacer2)

func _build_body() -> void:
	_content_hbox = HBoxContainer.new()
	_content_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_hbox.add_theme_constant_override("separation", 0)
	_root_vbox.add_child(_content_hbox)

	_build_sidebar()
	_build_content_area()

func _build_sidebar() -> void:
	_sidebar_bg = StyleBoxFlat.new()
	var sidebar_panel = PanelContainer.new()
	sidebar_panel.custom_minimum_size.x = 220
	sidebar_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebar_panel.add_theme_stylebox_override("panel", _sidebar_bg)
	_content_hbox.add_child(sidebar_panel)

	_sidebar = VBoxContainer.new()
	_sidebar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_sidebar.add_theme_constant_override("separation", 2)
	sidebar_panel.add_child(_sidebar)

	# Top padding
	var top_pad = Control.new()
	top_pad.custom_minimum_size.y = 12
	_sidebar.add_child(top_pad)

	# Nav section label
	var nav_section = Label.new()
	nav_section.text = "  NAVIGATION"
	nav_section.add_theme_font_size_override("font_size", 10)
	nav_section.name = "NavSectionLabel"
	_sidebar.add_child(nav_section)

	var nav_pad = Control.new()
	nav_pad.custom_minimum_size.y = 4
	_sidebar.add_child(nav_pad)

	# Nav items
	for item in NAV_ITEMS:
		var nav_btn = _create_nav_button(item["icon"], item["label"], item["screen"])
		_sidebar.add_child(nav_btn)
		_nav_buttons.append(nav_btn)

	# Spacer
	var spacer = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_sidebar.add_child(spacer)

	# Divider
	var div_bg = StyleBoxFlat.new()
	div_bg.bg_color = ThemeManager.c("border")
	div_bg.content_margin_left = 16
	div_bg.content_margin_right = 16
	div_bg.content_margin_top = 1
	div_bg.content_margin_bottom = 1
	var div = PanelContainer.new()
	div.add_theme_stylebox_override("panel", div_bg)
	div.custom_minimum_size.y = 1
	_sidebar.add_child(div)

	# Bottom info
	var bottom_pad = Control.new()
	bottom_pad.custom_minimum_size.y = 8
	_sidebar.add_child(bottom_pad)

	var version_label = Label.new()
	version_label.text = "   v1.0.0  •  GW 28/38"
	version_label.add_theme_font_size_override("font_size", 10)
	version_label.name = "VersionLabel"
	_sidebar.add_child(version_label)

	var bot_pad2 = Control.new()
	bot_pad2.custom_minimum_size.y = 12
	_sidebar.add_child(bot_pad2)

func _create_nav_button(icon: String, label: String, screen: NavigationManager.Screen) -> Button:
	var btn_script = load("res://scenes/components/NavItem.gd")
	var btn = btn_script.new()
	btn.icon_char = icon
	btn.label_text = label
	btn.set_meta("target_screen", screen)
	btn.pressed.connect(func(): NavigationManager.navigate_to(screen))
	return btn

func _build_content_area() -> void:
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_content_hbox.add_child(scroll)

	_content_area = MarginContainer.new()
	_content_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_area.add_theme_constant_override("margin_left", 24)
	_content_area.add_theme_constant_override("margin_right", 24)
	_content_area.add_theme_constant_override("margin_top", 24)
	_content_area.add_theme_constant_override("margin_bottom", 24)
	scroll.add_child(_content_area)

# -------------------------------------------------------------------------
# Theme application
# -------------------------------------------------------------------------
func _apply_theme() -> void:
	var p = ThemeManager.palette
	_bg.bg_color = p["bg_primary"]
	_topbar_bg.bg_color = p["bg_secondary"]
	_topbar_bg.border_color = p["border"]
	_topbar_bg.border_width_bottom = 1
	_sidebar_bg.bg_color = p["bg_secondary"]
	_sidebar_bg.border_color = p["border"]
	_sidebar_bg.border_width_right = 1

	# Update topbar labels
	if _topbar:
		_update_topbar_colours(p)

	# Update sidebar labels
	if _sidebar:
		_update_sidebar_colours(p)

	_update_theme_toggle()

func _update_topbar_colours(p: Dictionary) -> void:
	var logo = _topbar.find_child("LogoLabel", true, false) as Label
	if logo:
		logo.add_theme_color_override("font_color", p["accent"])
	var sub = _topbar.find_child("LogoSub", true, false) as Label
	if sub:
		sub.add_theme_color_override("font_color", p["text_muted"])
	var gw = _topbar.find_child("GwLabel", true, false) as Label
	if gw:
		gw.add_theme_color_override("font_color", p["text_secondary"])
	_theme_toggle.add_theme_color_override("font_color", p["text_secondary"])

func _update_sidebar_colours(p: Dictionary) -> void:
	var nav_sec = _sidebar.find_child("NavSectionLabel", true, false) as Label
	if nav_sec:
		nav_sec.add_theme_color_override("font_color", p["text_muted"])
	var ver = _sidebar.find_child("VersionLabel", true, false) as Label
	if ver:
		ver.add_theme_color_override("font_color", p["text_muted"])

func _update_theme_toggle() -> void:
	_theme_toggle.text = "☀" if ThemeManager.is_dark_mode else "☾"

# -------------------------------------------------------------------------
# Screen loading
# -------------------------------------------------------------------------
func _load_screen(screen: NavigationManager.Screen, params: Dictionary) -> void:
	# Remove old screen
	if _current_screen_node:
		_current_screen_node.queue_free()
		_current_screen_node = null

	var path = SCREEN_PATHS.get(screen, "")
	if path == "":
		return

	var script = load(path)
	if script == null:
		return

	var node = script.new()
	if node is Control:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if node.has_method("setup"):
		node.setup(params)
	_content_area.add_child(node)
	_current_screen_node = node

func _update_nav_active(active_screen: NavigationManager.Screen) -> void:
	for btn in _nav_buttons:
		if btn.has_meta("target_screen"):
			var target = btn.get_meta("target_screen")
			btn.is_active = (int(target) == int(active_screen))

# -------------------------------------------------------------------------
# Signal handlers
# -------------------------------------------------------------------------
func _on_theme_toggle_pressed() -> void:
	ThemeManager.toggle_theme()

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()

func _on_screen_changed(screen_name: String, params: Dictionary) -> void:
	var screen_enum: NavigationManager.Screen = NavigationManager.Screen.DASHBOARD
	for key in NavigationManager.Screen.keys():
		if key == screen_name:
			screen_enum = NavigationManager.Screen[key]
			break
	_load_screen(screen_enum, params)
	_update_nav_active(screen_enum)
