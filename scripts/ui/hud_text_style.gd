# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends RefCounted
class_name HUDTextStyle

const OUTLINE_COLOR := Color("#171C18")
const OUTLINE_SIZE := 3


static func apply_outline(label: Label) -> void:
	if not is_instance_valid(label):
		return
	label.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	label.add_theme_constant_override("outline_size", OUTLINE_SIZE)
