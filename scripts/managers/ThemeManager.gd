# ThemeManager.gd
# Autoload singleton managing dark/light theme switching
extends Node

signal theme_changed(is_dark: bool)

const CRIMSON := Color(0.863, 0.078, 0.235)       # #DC143C
const CRIMSON_DARK := Color(0.698, 0.047, 0.173)  # #B20B2C
const CRIMSON_LIGHT := Color(1.0, 0.231, 0.349)   # #FF3B59

# --- Dark theme palette ---
const DARK := {
	"bg_primary":    Color(0.09, 0.09, 0.11),   # #171719
	"bg_secondary":  Color(0.13, 0.13, 0.15),   # #212125
	"bg_card":       Color(0.16, 0.16, 0.19),   # #29292F
	"bg_elevated":   Color(0.20, 0.20, 0.23),   # #33333A
	"text_primary":  Color(0.95, 0.95, 0.97),   # #F2F2F8
	"text_secondary":Color(0.62, 0.62, 0.68),   # #9E9EAD
	"text_muted":    Color(0.40, 0.40, 0.46),   # #666676
	"border":        Color(0.24, 0.24, 0.28),   # #3D3D47
	"accent":        CRIMSON,
	"accent_hover":  CRIMSON_LIGHT,
	"accent_pressed":CRIMSON_DARK,
	"success":       Color(0.18, 0.75, 0.45),   # #2EBF72
	"warning":       Color(0.95, 0.65, 0.14),   # #F2A623
	"danger":        Color(0.93, 0.26, 0.26),   # #ED4242
}

# --- Light theme palette ---
const LIGHT := {
	"bg_primary":    Color(0.97, 0.97, 0.98),   # #F7F7FA
	"bg_secondary":  Color(0.93, 0.93, 0.95),   # #EDEDED
	"bg_card":       Color(1.0, 1.0, 1.0),      # #FFFFFF
	"bg_elevated":   Color(0.95, 0.95, 0.97),   # #F2F2F8
	"text_primary":  Color(0.09, 0.09, 0.11),   # #171719
	"text_secondary":Color(0.35, 0.35, 0.40),   # #595966
	"text_muted":    Color(0.58, 0.58, 0.63),   # #949494
	"border":        Color(0.84, 0.84, 0.87),   # #D6D6DE
	"accent":        CRIMSON,
	"accent_hover":  CRIMSON_DARK,
	"accent_pressed":Color(0.58, 0.02, 0.11),   # #94051C
	"success":       Color(0.09, 0.62, 0.35),   # #179E59
	"warning":       Color(0.79, 0.52, 0.0),    # #CA8500
	"danger":        Color(0.78, 0.14, 0.14),   # #C72424
}

var is_dark_mode: bool = true
var palette: Dictionary = DARK

func _ready() -> void:
	_apply_palette()

func toggle_theme() -> void:
	is_dark_mode = !is_dark_mode
	_apply_palette()
	theme_changed.emit(is_dark_mode)

func set_dark_mode(dark: bool) -> void:
	if is_dark_mode == dark:
		return
	is_dark_mode = dark
	_apply_palette()
	theme_changed.emit(is_dark_mode)

func _apply_palette() -> void:
	palette = DARK if is_dark_mode else LIGHT

func get_color(key: String) -> Color:
	return palette.get(key, Color.WHITE)

func c(key: String) -> Color:
	return get_color(key)
