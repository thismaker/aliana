# RankArrow.gd
# Shows rank change arrow (up/same/down) with colour
extends HBoxContainer

@export var current_rank: int = 1
@export var prev_rank: int = 1

var _arrow: Label
var _delta: Label

func _ready() -> void:
	add_theme_constant_override("separation", 2)
	_arrow = Label.new()
	_arrow.add_theme_font_size_override("font_size", 12)
	add_child(_arrow)
	_delta = Label.new()
	_delta.add_theme_font_size_override("font_size", 11)
	add_child(_delta)
	_update()

func setup(cur: int, prev: int) -> void:
	current_rank = cur
	prev_rank = prev
	_update()

func _update() -> void:
	if _arrow == null:
		return
	var diff = prev_rank - current_rank
	if diff > 0:
		_arrow.text = "▲"
		_arrow.add_theme_color_override("font_color", Color(0.18, 0.75, 0.45))
		_delta.text = str(diff)
		_delta.add_theme_color_override("font_color", Color(0.18, 0.75, 0.45))
	elif diff < 0:
		_arrow.text = "▼"
		_arrow.add_theme_color_override("font_color", Color(0.93, 0.26, 0.26))
		_delta.text = str(abs(diff))
		_delta.add_theme_color_override("font_color", Color(0.93, 0.26, 0.26))
	else:
		_arrow.text = "—"
		_arrow.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
		_delta.text = ""
