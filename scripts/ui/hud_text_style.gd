# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends RefCounted
class_name HUDTextStyle

const OUTLINE_COLOR := Color("#101811")
const OUTLINE_SIZE := 4
const SMALL_OUTLINE_SIZE := 3
const SHADOW_COLOR := Color("#07100A")
const SHADOW_OFFSET_X := 1
const SHADOW_OFFSET_Y := 2
const SHADOW_OUTLINE_SIZE := 1


static func apply_outline(label: Label, outline_size: int = OUTLINE_SIZE) -> void:
	if not is_instance_valid(label):
		return
	label.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	label.add_theme_constant_override("outline_size", maxi(1, outline_size))
	label.add_theme_color_override("font_shadow_color", SHADOW_COLOR)
	label.add_theme_constant_override("shadow_offset_x", SHADOW_OFFSET_X)
	label.add_theme_constant_override("shadow_offset_y", SHADOW_OFFSET_Y)
	label.add_theme_constant_override("shadow_outline_size", SHADOW_OUTLINE_SIZE)
