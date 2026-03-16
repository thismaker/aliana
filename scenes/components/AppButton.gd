# AppButton.gd
# Reusable styled button with variant support (primary, secondary, ghost, danger)
extends Button

enum Variant { PRIMARY, SECONDARY, GHOST, DANGER, SUCCESS }

@export var variant: Variant = Variant.PRIMARY:
	set(v):
		variant = v
		_apply_theme()

@export var icon_text: String = "":
	set(v):
		icon_text = v
		_update_icon()

var _normal_style: StyleBoxFlat
var _hover_style: StyleBoxFlat
var _pressed_style: StyleBoxFlat
var _disabled_style: StyleBoxFlat

func _ready() -> void:
	custom_minimum_size.y = 40
	add_theme_font_size_override("font_size", 14)
	_build_styles()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _build_styles() -> void:
	_normal_style = StyleBoxFlat.new()
	_hover_style = StyleBoxFlat.new()
	_pressed_style = StyleBoxFlat.new()
	_disabled_style = StyleBoxFlat.new()
	for s in [_normal_style, _hover_style, _pressed_style, _disabled_style]:
		s.corner_radius_top_left = 6
		s.corner_radius_top_right = 6
		s.corner_radius_bottom_left = 6
		s.corner_radius_bottom_right = 6
		s.content_margin_left = 16
		s.content_margin_right = 16
		s.content_margin_top = 8
		s.content_margin_bottom = 8
	add_theme_stylebox_override("normal", _normal_style)
	add_theme_stylebox_override("hover", _hover_style)
	add_theme_stylebox_override("pressed", _pressed_style)
	add_theme_stylebox_override("disabled", _disabled_style)
	add_theme_stylebox_override("focus", _normal_style)

func _apply_theme() -> void:
	var p = ThemeManager.palette
	match variant:
		Variant.PRIMARY:
			_normal_style.bg_color = p["accent"]
			_hover_style.bg_color = p["accent_hover"]
			_pressed_style.bg_color = p["accent_pressed"]
			_disabled_style.bg_color = p["accent"].darkened(0.4)
			add_theme_color_override("font_color", Color.WHITE)
			add_theme_color_override("font_hover_color", Color.WHITE)
			add_theme_color_override("font_pressed_color", Color.WHITE)
			add_theme_color_override("font_disabled_color", Color(1,1,1,0.4))
		Variant.SECONDARY:
			_normal_style.bg_color = p["bg_elevated"]
			_normal_style.border_color = p["border"]
			_normal_style.border_width_left = 1
			_normal_style.border_width_right = 1
			_normal_style.border_width_top = 1
			_normal_style.border_width_bottom = 1
			_hover_style.bg_color = p["bg_elevated"].lightened(0.05)
			_hover_style.border_color = p["accent"]
			for s in [_hover_style, _pressed_style, _disabled_style]:
				s.border_width_left = 1
				s.border_width_right = 1
				s.border_width_top = 1
				s.border_width_bottom = 1
			_pressed_style.bg_color = p["bg_elevated"].darkened(0.05)
			_pressed_style.border_color = p["accent_pressed"]
			_disabled_style.bg_color = p["bg_elevated"]
			_disabled_style.border_color = p["border"]
			add_theme_color_override("font_color", p["text_primary"])
			add_theme_color_override("font_hover_color", p["accent"])
			add_theme_color_override("font_pressed_color", p["accent_pressed"])
			add_theme_color_override("font_disabled_color", p["text_muted"])
		Variant.GHOST:
			for s in [_normal_style, _hover_style, _pressed_style, _disabled_style]:
				s.bg_color = Color.TRANSPARENT
			_hover_style.bg_color = p["bg_elevated"]
			_pressed_style.bg_color = p["bg_secondary"]
			add_theme_color_override("font_color", p["text_secondary"])
			add_theme_color_override("font_hover_color", p["text_primary"])
			add_theme_color_override("font_pressed_color", p["accent"])
			add_theme_color_override("font_disabled_color", p["text_muted"])
		Variant.DANGER:
			_normal_style.bg_color = p["danger"]
			_hover_style.bg_color = p["danger"].lightened(0.1)
			_pressed_style.bg_color = p["danger"].darkened(0.1)
			_disabled_style.bg_color = p["danger"].darkened(0.4)
			add_theme_color_override("font_color", Color.WHITE)
			add_theme_color_override("font_hover_color", Color.WHITE)
			add_theme_color_override("font_pressed_color", Color.WHITE)
		Variant.SUCCESS:
			_normal_style.bg_color = p["success"]
			_hover_style.bg_color = p["success"].lightened(0.1)
			_pressed_style.bg_color = p["success"].darkened(0.1)
			_disabled_style.bg_color = p["success"].darkened(0.4)
			add_theme_color_override("font_color", Color.WHITE)
			add_theme_color_override("font_hover_color", Color.WHITE)
			add_theme_color_override("font_pressed_color", Color.WHITE)

func _update_icon() -> void:
	if icon_text != "" and not icon_text in text:
		text = icon_text + "  " + text

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
