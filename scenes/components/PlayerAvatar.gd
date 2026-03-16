# PlayerAvatar.gd
# Circular avatar placeholder with initials for a player
extends Control

@export var player_name: String = "":
	set(v):
		player_name = v
		_update()

@export var avatar_size: int = 48:
	set(v):
		avatar_size = v
		custom_minimum_size = Vector2(v, v)
		_update()

@export var position_tag: String = "":
	set(v):
		position_tag = v
		_update()

var _bg_color: Color

func _ready() -> void:
	custom_minimum_size = Vector2(avatar_size, avatar_size)
	_bg_color = _pick_color()
	queue_redraw()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _update() -> void:
	_bg_color = _pick_color()
	queue_redraw()

func _pick_color() -> Color:
	match position_tag:
		"FWD": return Color(0.863, 0.078, 0.235, 0.85)  # crimson
		"MID": return Color(0.20, 0.52, 0.88, 0.85)     # blue
		"DEF": return Color(0.18, 0.70, 0.45, 0.85)     # green
		"GKP": return Color(0.95, 0.65, 0.14, 0.85)     # amber
	return Color(0.4, 0.4, 0.5, 0.85)

func _draw() -> void:
	var cx = avatar_size * 0.5
	var cy = avatar_size * 0.5
	var r = avatar_size * 0.5
	draw_circle(Vector2(cx, cy), r, _bg_color)
	var initials = _get_initials()
	var font = ThemeDB.fallback_font
	var fs = int(avatar_size * 0.38)
	var text_size = font.get_string_size(initials, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
	draw_string(font, Vector2(cx - text_size.x * 0.5, cy + text_size.y * 0.3), initials, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)

func _get_initials() -> String:
	if player_name.strip_edges() == "":
		return "?"
	var parts = player_name.strip_edges().split(" ")
	if parts.size() == 1:
		return parts[0].substr(0, 2).to_upper()
	return (parts[0].substr(0, 1) + parts[-1].substr(0, 1)).to_upper()

func _on_theme_changed(_is_dark: bool) -> void:
	queue_redraw()
