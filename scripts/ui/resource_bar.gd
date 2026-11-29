# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends VBoxContainer
class_name HUDResourceBar

var resource_label: Label
var value_label: Label
var bar: ProgressBar


func configure(label_text: String, fill_color: Color, current: float, maximum: float) -> void:
	resource_label = Label.new()
	resource_label.text = label_text
	resource_label.add_theme_font_size_override("font_size", 15)
	resource_label.add_theme_color_override("font_color", Color("#E9E2CC"))
	add_child(resource_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)

	bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(300, 24)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.min_value = 0.0
	bar.max_value = maxf(maximum, 0.1)
	bar.value = clampf(current, 0.0, bar.max_value)
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _make_bar_style(Color("#382B31"), Color("#D6B77C")))
	bar.add_theme_stylebox_override("fill", _make_bar_style(fill_color, fill_color.lightened(0.18)))
	row.add_child(bar)

	value_label = Label.new()
	value_label.custom_minimum_size = Vector2(94, 24)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.add_theme_color_override("font_color", Color("#FFF8E8"))
	value_label.add_theme_font_size_override("font_size", 14)
	row.add_child(value_label)
	set_values(current, maximum)


func set_values(current: float, maximum: float) -> void:
	if bar == null or value_label == null:
		return
	bar.max_value = maxf(maximum, 0.1)
	bar.value = clampf(current, 0.0, bar.max_value)
	value_label.text = "%s / %s" % [_format_value(current), _format_value(maximum)]


func _format_value(value: float) -> String:
	return str(int(value)) if is_equal_approx(value, roundf(value)) else ("%.1f" % value)


func _make_bar_style(fill_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 6
	style.content_margin_right = 6
	return style
