# PositionChip.gd
# Small pill showing player position with colour coding
extends PanelContainer

@export var pos_tag: String = "FWD":
	set(v):
		pos_tag = v
		_update()

var _label: Label
var _bg: StyleBoxFlat

func _ready() -> void:
	_build()
	_update()

func _build() -> void:
	_bg = StyleBoxFlat.new()
	_bg.corner_radius_top_left = 4
	_bg.corner_radius_top_right = 4
	_bg.corner_radius_bottom_left = 4
	_bg.corner_radius_bottom_right = 4
	_bg.content_margin_left = 6
	_bg.content_margin_right = 6
	_bg.content_margin_top = 2
	_bg.content_margin_bottom = 2
	add_theme_stylebox_override("panel", _bg)

	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 10)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label)

func _update() -> void:
	if _label == null:
		return
	_label.text = pos_tag
	match pos_tag:
		"FWD":
			_bg.bg_color = Color(0.863, 0.078, 0.235, 0.25)
			_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.5))
		"MID":
			_bg.bg_color = Color(0.20, 0.52, 0.88, 0.25)
			_label.add_theme_color_override("font_color", Color(0.4, 0.7, 1.0))
		"DEF":
			_bg.bg_color = Color(0.18, 0.70, 0.45, 0.25)
			_label.add_theme_color_override("font_color", Color(0.3, 0.9, 0.6))
		"GKP":
			_bg.bg_color = Color(0.95, 0.65, 0.14, 0.25)
			_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		_:
			_bg.bg_color = Color(0.4, 0.4, 0.5, 0.25)
			_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.8))
