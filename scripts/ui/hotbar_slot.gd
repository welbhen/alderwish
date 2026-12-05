# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends PanelContainer
class_name HUDHotbarSlot

const HUDTextStyle = preload("res://scripts/ui/hud_text_style.gd")
var _icon_label: Label
var _icon_frame: PanelContainer
var _icon_texture: TextureRect
var _caption_label: Label
var _slot_caption: String = ""
var _current_spell: SpellDefinition
var _is_casting: bool = false


func configure(caption: String, symbol: String, accent: Color) -> void:
	_slot_caption = caption
	custom_minimum_size = Vector2(64, 68)
	add_theme_stylebox_override("panel", _make_panel_style())
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 0)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(content)

	_icon_frame = PanelContainer.new()
	_icon_frame.custom_minimum_size = Vector2(44, 44)
	_icon_frame.add_theme_stylebox_override("panel", _make_icon_style())
	content.add_child(_icon_frame)

	var icon_center := CenterContainer.new()
	icon_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_frame.add_child(icon_center)

	_icon_label = Label.new()
	_icon_label.text = symbol
	_icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_icon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	HUDTextStyle.apply_outline(_icon_label)
	_icon_label.add_theme_font_size_override("font_size", 25)
	_icon_label.add_theme_color_override("font_color", accent)
	icon_center.add_child(_icon_label)

	_icon_texture = TextureRect.new()
	_icon_texture.custom_minimum_size = Vector2(40, 40)
	_icon_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_texture.visible = false
	icon_center.add_child(_icon_texture)

	_caption_label = Label.new()
	_caption_label.text = caption
	_caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption_label.clip_text = true
	HUDTextStyle.apply_outline(_caption_label, HUDTextStyle.SMALL_OUTLINE_SIZE)
	_caption_label.add_theme_font_size_override("font_size", 11)
	_caption_label.add_theme_color_override("font_color", Color("#F7E8C9"))
	content.add_child(_caption_label)
	tooltip_text = "Slot %s — empty" % caption


func set_spell_data(spell: SpellDefinition) -> void:
	_current_spell = spell
	if spell == null:
		_icon_label.visible = true
		_icon_texture.visible = false
		_caption_label.text = _slot_caption
		_caption_label.add_theme_font_size_override("font_size", 11)
		tooltip_text = "Slot %s — empty" % _slot_caption
		set_casting(false)
		return

	_icon_label.visible = spell.icon_idle == null
	_icon_texture.visible = spell.icon_idle != null
	_icon_texture.texture = spell.icon_active if _is_casting and spell.icon_active != null else spell.icon_idle
	_caption_label.text = spell.display_name
	_caption_label.add_theme_font_size_override("font_size", 8)
	tooltip_text = "Slot %s — %s" % [_slot_caption, spell.display_name]


func set_casting(is_casting: bool) -> void:
	_is_casting = is_casting and _current_spell != null
	if _current_spell != null:
		_icon_texture.texture = (
			_current_spell.icon_active
			if _is_casting and _current_spell.icon_active != null
			else _current_spell.icon_idle
		)


func _make_icon_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#34262A")
	style.set_corner_radius_all(8)
	return style


func _make_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#34262A")
	style.border_color = Color("#D6B77C")
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	style.shadow_size = 4
	return style
