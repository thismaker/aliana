# SectionHeader.gd
# Reusable section header with title, optional subtitle and optional action button
extends HBoxContainer

@export var title: String = "":
	set(v):
		title = v
		_update()

@export var subtitle: String = "":
	set(v):
		subtitle = v
		_update()

@export var action_label: String = "":
	set(v):
		action_label = v
		_update()

signal action_pressed()

var _title_label: Label
var _subtitle_label: Label
var _action_btn: Button

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 8)

	var text_vbox = VBoxContainer.new()
	text_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(text_vbox)

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 18)
	text_vbox.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.add_theme_font_size_override("font_size", 12)
	text_vbox.add_child(_subtitle_label)

	_action_btn = Button.new()
	_action_btn.flat = true
	_action_btn.add_theme_font_size_override("font_size", 13)
	_action_btn.pressed.connect(func(): action_pressed.emit())
	add_child(_action_btn)

	_apply_theme()
	_update()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _update() -> void:
	if _title_label == null:
		return
	_title_label.text = title
	_subtitle_label.text = subtitle
	_subtitle_label.visible = subtitle != ""
	_action_btn.text = action_label
	_action_btn.visible = action_label != ""

func _apply_theme() -> void:
	var p = ThemeManager.palette
	if _title_label:
		_title_label.add_theme_color_override("font_color", p["text_primary"])
	if _subtitle_label:
		_subtitle_label.add_theme_color_override("font_color", p["text_muted"])
	if _action_btn:
		_action_btn.add_theme_color_override("font_color", p["accent"])

func _on_theme_changed(_is_dark: bool) -> void:
	_apply_theme()
