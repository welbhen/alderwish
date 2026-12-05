# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends PanelContainer
class_name SpellBookRow

signal selected(spell_id: StringName)
signal equip_requested(spell_id: StringName, slot_index: int)

const PANEL_BORDER := Color("#6D573E")
const INK_COLOR := Color("#342A24")
const MUTED_INK_COLOR := Color("#6E6254")
const GOLD_COLOR := Color("#F0D9A8")

var _spell: SpellDefinition
var _slot_selector: OptionButton


func configure(
	spell: SpellDefinition,
	assigned_slots: Array[int],
	is_learned: bool,
	is_selected: bool
) -> void:
	_spell = spell
	name = "SpellRow_%s" % String(spell.spell_id)
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(0.0, 116.0)
	gui_input.connect(_on_gui_input)
	_build_row(assigned_slots, is_learned, is_selected)


func _build_row(assigned_slots: Array[int], is_learned: bool, is_selected: bool) -> void:
	var row_style := StyleBoxFlat.new()
	row_style.bg_color = Color("#F4EBD8") if not is_selected else Color("#F8F0DD")
	row_style.border_color = GOLD_COLOR if is_selected else Color("#C8B99E")
	row_style.set_border_width_all(2 if is_selected else 1)
	row_style.set_corner_radius_all(9)
	row_style.content_margin_left = 10.0
	row_style.content_margin_right = 10.0
	row_style.content_margin_top = 8.0
	row_style.content_margin_bottom = 8.0
	add_theme_stylebox_override("panel", row_style)

	var row_layout := HBoxContainer.new()
	row_layout.add_theme_constant_override("separation", 12)
	add_child(row_layout)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(64.0, 64.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = _spell.icon_idle
	row_layout.add_child(icon)

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 3)
	row_layout.add_child(details)

	var name_button := Button.new()
	name_button.name = "SelectButton"
	name_button.text = _spell.display_name
	name_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_button.flat = true
	name_button.add_theme_font_size_override("font_size", 18)
	name_button.add_theme_color_override("font_color", INK_COLOR)
	name_button.add_theme_color_override("font_hover_color", MUTED_INK_COLOR)
	name_button.add_theme_color_override("font_pressed_color", MUTED_INK_COLOR)
	name_button.pressed.connect(_emit_selected)
	details.add_child(name_button)

	var description := Label.new()
	description.text = _spell.short_description
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 12)
	description.add_theme_color_override("font_color", INK_COLOR)
	details.add_child(description)

	var combat_explanation := Label.new()
	combat_explanation.text = "Combat: " + _spell.combat_explanation
	combat_explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	combat_explanation.add_theme_font_size_override("font_size", 11)
	combat_explanation.add_theme_color_override("font_color", MUTED_INK_COLOR)
	details.add_child(combat_explanation)

	var equipped_label := Label.new()
	equipped_label.text = _get_equipped_text(assigned_slots)
	equipped_label.add_theme_font_size_override("font_size", 10)
	equipped_label.add_theme_color_override("font_color", MUTED_INK_COLOR)
	details.add_child(equipped_label)

	var actions := VBoxContainer.new()
	actions.custom_minimum_size = Vector2(132.0, 0.0)
	actions.add_theme_constant_override("separation", 6)
	row_layout.add_child(actions)

	var learned_label := Label.new()
	learned_label.text = "LEARNED" if is_learned else "UNDISCOVERED"
	learned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	learned_label.add_theme_font_size_override("font_size", 10)
	learned_label.add_theme_color_override("font_color", Color("#4F7650") if is_learned else MUTED_INK_COLOR)
	actions.add_child(learned_label)

	_slot_selector = OptionButton.new()
	_slot_selector.name = "SlotSelector"
	_slot_selector.custom_minimum_size = Vector2(126.0, 30.0)
	_slot_selector.add_item("Choose slot…", -1)
	for slot_index in range(SpellLoadout.SLOT_COUNT):
		_slot_selector.add_item("Slot %d" % (slot_index + 1), slot_index)
	_slot_selector.select(0)
	_slot_selector.disabled = not is_learned
	actions.add_child(_slot_selector)

	var equip_button := Button.new()
	equip_button.name = "EquipButton"
	equip_button.text = "EQUIP"
	equip_button.custom_minimum_size = Vector2(126.0, 30.0)
	equip_button.disabled = not is_learned
	equip_button.pressed.connect(_on_equip_pressed)
	actions.add_child(equip_button)


func _get_equipped_text(assigned_slots: Array[int]) -> String:
	if assigned_slots.is_empty():
		return "Not equipped"
	var slot_text := ""
	for slot_index in assigned_slots:
		if not slot_text.is_empty():
			slot_text += ", "
		slot_text += str(slot_index + 1)
	return "Equipped in slot(s): " + slot_text


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			_emit_selected()
			accept_event()


func _emit_selected() -> void:
	if _spell != null:
		selected.emit(_spell.spell_id)


func _on_equip_pressed() -> void:
	if _spell != null and _slot_selector != null:
		equip_requested.emit(_spell.spell_id, _slot_selector.get_selected_id())
