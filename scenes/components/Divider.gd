# Divider.gd
# Thin horizontal separator line
extends Control

func _ready() -> void:
	custom_minimum_size.y = 1
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _draw() -> void:
	var p = ThemeManager.palette
	draw_line(Vector2(0, 0), Vector2(size.x, 0), p["border"], 1.0)

func _apply_theme() -> void:
	queue_redraw()

func _on_theme_changed(_is_dark: bool) -> void:
	queue_redraw()
