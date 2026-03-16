# AppCard.gd
# Reusable themed card container with optional title and shadow
extends PanelContainer

@export var title: String = "":
	set(v):
		title = v
		_update_title()

@export var show_title: bool = false:
	set(v):
		show_title = v
		_update_title()

@export var padding: int = 16

var _title_label: Label
var _content_vbox: VBoxContainer
var _bg: StyleBoxFlat

func _ready() -> void:
	_build_layout()
	_update_title()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _build_layout() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bg = StyleBoxFlat.new()
	_bg.corner_radius_top_left = 10
	_bg.corner_radius_top_right = 10
	_bg.corner_radius_bottom_left = 10
	_bg.corner_radius_bottom_right = 10
	_bg.content_margin_left = padding
	_bg.content_margin_right = padding
	_bg.content_margin_top = padding
	_bg.content_margin_bottom = padding
	add_theme_stylebox_override("panel", _bg)

	var outer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	add_child(outer)

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 14)
	_title_label.visible = false
	outer.add_child(_title_label)

	_content_vbox = VBoxContainer.new()
	_content_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(_content_vbox)

func _update_title() -> void:
	if _title_label == null:
		return
	_title_label.text = title
	_title_label.visible = show_title and title != ""

func _apply_theme() -> void:
	var p = ThemeManager.palette
	_bg.bg_color = p["bg_card"]
	_bg.border_color = p["border"]
	_bg.border_width_left = 1
	_bg.border_width_right = 1
	_bg.border_width_top = 1
	_bg.border_width_bottom = 1
	_bg.shadow_color = Color(0, 0, 0, 0.18)
	_bg.shadow_size = 4
	_bg.shadow_offset = Vector2(0, 2)
	if _title_label:
		_title_label.add_theme_color_override("font_color", p["text_secondary"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()

func get_content() -> VBoxContainer:
	return _content_vbox
