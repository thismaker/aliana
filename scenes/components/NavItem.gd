# NavItem.gd
# Sidebar navigation item with icon character, label, and active state
extends Button

@export var icon_char: String = "◆"
@export var label_text: String = "":
	set(v):
		label_text = v
		_update_text()

@export var is_active: bool = false:
	set(v):
		is_active = v
		_apply_theme()

var _normal: StyleBoxFlat
var _hover: StyleBoxFlat
var _pressed: StyleBoxFlat
var _active: StyleBoxFlat

func _ready() -> void:
	custom_minimum_size.y = 44
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_theme_constant_override("h_separation", 12)
	add_theme_font_size_override("font_size", 14)

	_normal = _make_style(Color.TRANSPARENT)
	_hover = _make_style(Color(0.5, 0.5, 0.5, 0.08))
	_pressed = _make_style(Color(0.5, 0.5, 0.5, 0.12))
	_active = _make_style(ThemeManager.c("accent").darkened(0.3))
	_active.border_color = ThemeManager.c("accent")
	_active.border_width_left = 3

	add_theme_stylebox_override("normal", _normal)
	add_theme_stylebox_override("hover", _hover)
	add_theme_stylebox_override("pressed", _pressed)
	add_theme_stylebox_override("focus", _normal)

	_update_text()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _make_style(bg: Color) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_right = 8
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func _update_text() -> void:
	text = icon_char + "  " + label_text

func _apply_theme() -> void:
	var p = ThemeManager.palette
	if is_active:
		_active.bg_color = p["accent"].darkened(0.35 if ThemeManager.is_dark_mode else 0.0)
		_active.bg_color.a = 0.18 if ThemeManager.is_dark_mode else 0.12
		_active.border_color = p["accent"]
		add_theme_stylebox_override("normal", _active)
		add_theme_stylebox_override("hover", _active)
		add_theme_color_override("font_color", p["accent"])
		add_theme_color_override("font_hover_color", p["accent"])
		add_theme_color_override("font_pressed_color", p["accent"])
	else:
		add_theme_stylebox_override("normal", _normal)
		add_theme_stylebox_override("hover", _hover)
		_hover.bg_color = p["bg_elevated"]
		add_theme_color_override("font_color", p["text_secondary"])
		add_theme_color_override("font_hover_color", p["text_primary"])
		add_theme_color_override("font_pressed_color", p["accent"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
