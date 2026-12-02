# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends PanelContainer
class_name HUDHotbarSlot

const HUDTextStyle = preload("res://scripts/ui/hud_text_style.gd")

var _icon_label: Label
var _caption_label: Label


func configure(caption: String, symbol: String, accent: Color) -> void:
	custom_minimum_size = Vector2(64, 68)
	add_theme_stylebox_override("panel", _make_panel_style())
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 0)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(content)

	_icon_label = Label.new()
	_icon_label.text = symbol
	_icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_icon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	HUDTextStyle.apply_outline(_icon_label)
	_icon_label.add_theme_font_size_override("font_size", 28)
	_icon_label.add_theme_color_override("font_color", accent)
	content.add_child(_icon_label)

	_caption_label = Label.new()
	_caption_label.text = caption
	_caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HUDTextStyle.apply_outline(_caption_label, HUDTextStyle.SMALL_OUTLINE_SIZE)
	_caption_label.add_theme_font_size_override("font_size", 11)
	_caption_label.add_theme_color_override("font_color", Color("#F7E8C9"))
	content.add_child(_caption_label)


func _make_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#34262A")
	style.border_color = Color("#D6B77C")
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	style.shadow_size = 4
	return style
