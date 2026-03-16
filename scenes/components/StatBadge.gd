# StatBadge.gd
# Compact badge displaying a stat label + value, with optional colour tinting
extends PanelContainer

@export var label_text: String = "PTS":
	set(v):
		label_text = v
		_update()

@export var value_text: String = "0":
	set(v):
		value_text = v
		_update()

@export var highlight: bool = false:
	set(v):
		highlight = v
		_apply_theme()

var _label: Label
var _value: Label
var _bg: StyleBoxFlat

func _ready() -> void:
	_build()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _build() -> void:
	_bg = StyleBoxFlat.new()
	_bg.corner_radius_top_left = 6
	_bg.corner_radius_top_right = 6
	_bg.corner_radius_bottom_left = 6
	_bg.corner_radius_bottom_right = 6
	_bg.content_margin_left = 8
	_bg.content_margin_right = 8
	_bg.content_margin_top = 4
	_bg.content_margin_bottom = 4
	add_theme_stylebox_override("panel", _bg)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	add_child(vbox)

	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 9)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_label)

	_value = Label.new()
	_value.add_theme_font_size_override("font_size", 16)
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_value)

	_update()

func _update() -> void:
	if _label:
		_label.text = label_text
	if _value:
		_value.text = value_text

func _apply_theme() -> void:
	var p = ThemeManager.palette
	if highlight:
		_bg.bg_color = p["accent"].darkened(0.3)
		_label.add_theme_color_override("font_color", Color(1,1,1,0.7))
		_value.add_theme_color_override("font_color", Color.WHITE)
	else:
		_bg.bg_color = p["bg_elevated"]
		_label.add_theme_color_override("font_color", p["text_muted"])
		_value.add_theme_color_override("font_color", p["text_primary"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
