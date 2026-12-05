# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Control
class_name SpellBookUI

const HotbarSlotScript = preload("res://scripts/ui/hotbar_slot.gd")

const PANEL_BACKGROUND := Color("#E9E2CC")
const PANEL_BORDER := Color("#6D573E")
const INK_COLOR := Color("#342A24")
const MUTED_INK_COLOR := Color("#6E6254")
const GOLD_COLOR := Color("#F0D9A8")
const CATEGORY_LABELS := {
	&"fire": "Fire",
	&"ice": "Ice",
	&"spark": "Spark",
	&"poison": "Poison",
}

@export var progression_path: NodePath = ^"../../Player/SpellProgression"
@export var loadout_path: NodePath = ^"../../Player/SpellLoadout"
@export var casting_controller_path: NodePath = ^"../../Player/SpellCastingController"
@export var interaction_controller_path: NodePath = ^"../../Player/PlayerInteractionController"

var _progression: PlayerSpellProgression
var _loadout: SpellLoadout
var _casting_controller: SpellCastingController
var _interaction_controller: PlayerInteractionController

var _category_buttons: Dictionary = {}
var _spell_list: VBoxContainer
var _hotbar_container: HBoxContainer
var _feedback_label: Label
var _last_category: StringName = &"fire"
var _selected_spell_id: StringName = &""
var _previous_paused_state: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	_connect_player_systems()


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.keycode == KEY_ESCAPE:
		_close_book()
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = Color(0.015, 0.025, 0.02, 0.76)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)

	var panel := PanelContainer.new()
	panel.name = "SpellBookPanel"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -580.0
	panel.offset_top = -330.0
	panel.offset_right = 580.0
	panel.offset_bottom = 330.0
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL_BACKGROUND
	panel_style.border_color = PANEL_BORDER
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(16)
	panel_style.content_margin_left = 22.0
	panel_style.content_margin_right = 22.0
	panel_style.content_margin_top = 18.0
	panel_style.content_margin_bottom = 18.0
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	panel_style.shadow_size = 12
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	layout.add_child(header)

	var title_column := VBoxContainer.new()
	title_column.add_theme_constant_override("separation", 2)
	title_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_column)

	var title := Label.new()
	title.text = "SPELL BOOK"
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", INK_COLOR)
	title_column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "A record of the magic you have discovered"
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", MUTED_INK_COLOR)
	title_column.add_child(subtitle)

	var close_button := Button.new()
	close_button.name = "CloseButton"
	close_button.text = "CLOSE"
	close_button.custom_minimum_size = Vector2(94.0, 38.0)
	close_button.pressed.connect(_close_book)
	header.add_child(close_button)

	var body := HBoxContainer.new()
	body.name = "BookContent"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	layout.add_child(body)

	var category_panel := PanelContainer.new()
	category_panel.custom_minimum_size = Vector2(170.0, 0.0)
	var category_style := StyleBoxFlat.new()
	category_style.bg_color = Color("#DED1B7")
	category_style.set_corner_radius_all(10)
	category_style.content_margin_left = 10.0
	category_style.content_margin_right = 10.0
	category_style.content_margin_top = 12.0
	category_style.content_margin_bottom = 12.0
	category_panel.add_theme_stylebox_override("panel", category_style)
	body.add_child(category_panel)

	var category_column := VBoxContainer.new()
	category_column.add_theme_constant_override("separation", 8)
	category_panel.add_child(category_column)

	var category_heading := Label.new()
	category_heading.text = "DISCIPLINES"
	category_heading.add_theme_font_size_override("font_size", 12)
	category_heading.add_theme_color_override("font_color", MUTED_INK_COLOR)
	category_column.add_child(category_heading)

	for category in SpellCatalogue.CATEGORIES:
		var category_button := Button.new()
		category_button.name = "Category_%s" % String(category)
		category_button.custom_minimum_size = Vector2(0.0, 46.0)
		category_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		category_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		category_button.pressed.connect(_select_category.bind(category))
		category_column.add_child(category_button)
		_category_buttons[category] = category_button

	var scroll := ScrollContainer.new()
	scroll.name = "SpellScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	body.add_child(scroll)

	_spell_list = VBoxContainer.new()
	_spell_list.name = "SpellList"
	_spell_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_spell_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_spell_list)

	_feedback_label = Label.new()
	_feedback_label.name = "Feedback"
	_feedback_label.add_theme_font_size_override("font_size", 12)
	_feedback_label.add_theme_color_override("font_color", MUTED_INK_COLOR)
	layout.add_child(_feedback_label)

	var hotbar_heading := Label.new()
	hotbar_heading.text = "EQUIPPED SPELLS"
	hotbar_heading.add_theme_font_size_override("font_size", 12)
	hotbar_heading.add_theme_color_override("font_color", MUTED_INK_COLOR)
	layout.add_child(hotbar_heading)

	_hotbar_container = HBoxContainer.new()
	_hotbar_container.name = "SpellBookHotbar"
	_hotbar_container.add_theme_constant_override("separation", 10)
	layout.add_child(_hotbar_container)


func _connect_player_systems() -> void:
	_progression = get_node_or_null(progression_path) as PlayerSpellProgression
	_loadout = get_node_or_null(loadout_path) as SpellLoadout
	_casting_controller = get_node_or_null(casting_controller_path) as SpellCastingController
	_interaction_controller = get_node_or_null(interaction_controller_path) as PlayerInteractionController

	if _progression == null or _loadout == null or _interaction_controller == null:
		push_error("SpellBookUI requires player spell progression, loadout, and interaction components.")
		return

	_progression.spell_discovered.connect(_on_spell_progression_changed)
	_progression.spell_revoked.connect(_on_spell_progression_changed)
	_loadout.slot_changed.connect(_on_loadout_changed)
	_interaction_controller.inventory_toggle_requested.connect(_on_inventory_toggle_requested)
	_refresh()


func _open_book() -> void:
	if _progression == null or _loadout == null:
		return
	_previous_paused_state = get_tree().paused
	visible = true
	get_tree().paused = true
	_feedback_label.text = ""
	_refresh()


func _close_book() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = _previous_paused_state


func _on_inventory_toggle_requested() -> void:
	if visible:
		_close_book()
	else:
		_open_book()


func _select_category(category: StringName) -> void:
	if not SpellCatalogue.CATEGORIES.has(category):
		return
	if _last_category == category:
		return
	_last_category = category
	_selected_spell_id = &""
	_feedback_label.text = ""
	_refresh()


func _select_spell(spell_id: StringName) -> void:
	_selected_spell_id = spell_id
	_refresh_spell_list()


func _equip_spell(spell_id: StringName, slot_selector: OptionButton) -> void:
	if _loadout == null:
		return
	var slot_index := slot_selector.get_selected_id()
	if slot_index < 0:
		_feedback_label.text = "Choose a hotbar slot first."
		return
	if not _loadout.assign_spell(slot_index, spell_id):
		_feedback_label.text = "That spell cannot be equipped in the selected slot."
		return
	var spell := SpellCatalogue.get_spell(spell_id)
	_feedback_label.text = "Equipped %s in slot %d." % [spell.display_name, slot_index + 1]
	_selected_spell_id = spell_id
	_refresh()


func _refresh() -> void:
	if _progression == null or _loadout == null:
		return
	_refresh_categories()
	_refresh_spell_list()
	_refresh_hotbar()


func _refresh_categories() -> void:
	var discovered := _progression.get_discovered_spells()
	for category in SpellCatalogue.CATEGORIES:
		var count := 0
		for spell in discovered:
			if spell.category == category:
				count += 1
		var button := _category_buttons.get(category) as Button
		if button == null:
			continue
		button.text = "%s  (%d)" % [_category_name(category), count]
		_apply_category_style(button, category == _last_category)


func _refresh_spell_list() -> void:
	for child in _spell_list.get_children():
		_spell_list.remove_child(child)
		child.queue_free()

	var category_spells: Array[SpellDefinition] = []
	for spell in _progression.get_discovered_spells():
		if spell.category == _last_category:
			category_spells.append(spell)

	if category_spells.is_empty():
		_add_empty_state(_progression.get_discovered_spell_ids().is_empty())
		return

	var selected_exists := false
	for spell in category_spells:
		if spell.spell_id == _selected_spell_id:
			selected_exists = true
		_spell_list.add_child(_build_spell_row(spell, spell.spell_id == _selected_spell_id))
	if not selected_exists:
		_selected_spell_id = &""


func _build_spell_row(spell: SpellDefinition, is_selected: bool) -> Control:
	var row := PanelContainer.new()
	row.name = "SpellRow_%s" % String(spell.spell_id)
	row.focus_mode = Control.FOCUS_ALL
	row.gui_input.connect(_on_spell_row_gui_input.bind(spell.spell_id))
	row.custom_minimum_size = Vector2(0.0, 116.0)
	var row_style := StyleBoxFlat.new()
	row_style.bg_color = Color("#F4EBD8") if not is_selected else Color("#F8F0DD")
	row_style.border_color = GOLD_COLOR if is_selected else Color("#C8B99E")
	row_style.set_border_width_all(2 if is_selected else 1)
	row_style.set_corner_radius_all(9)
	row_style.content_margin_left = 10.0
	row_style.content_margin_right = 10.0
	row_style.content_margin_top = 8.0
	row_style.content_margin_bottom = 8.0
	row.add_theme_stylebox_override("panel", row_style)

	var row_layout := HBoxContainer.new()
	row_layout.add_theme_constant_override("separation", 12)
	row.add_child(row_layout)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(64.0, 64.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = spell.icon_idle
	row_layout.add_child(icon)

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 3)
	row_layout.add_child(details)

	var name_button := Button.new()
	name_button.name = "SelectButton"
	name_button.text = spell.display_name
	name_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_button.flat = true
	name_button.add_theme_font_size_override("font_size", 18)
	name_button.add_theme_color_override("font_color", INK_COLOR)
	name_button.pressed.connect(_select_spell.bind(spell.spell_id))
	details.add_child(name_button)

	var description := Label.new()
	description.text = spell.short_description
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 12)
	description.add_theme_color_override("font_color", INK_COLOR)
	details.add_child(description)

	var effect_summary := Label.new()
	effect_summary.text = "Combat: " + spell.combat_explanation
	effect_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	effect_summary.add_theme_font_size_override("font_size", 11)
	effect_summary.add_theme_color_override("font_color", MUTED_INK_COLOR)
	details.add_child(effect_summary)

	var assigned_slots := _loadout.get_assigned_slots(spell.spell_id)
	var assigned_text := "Not equipped"
	if not assigned_slots.is_empty():
		var slot_numbers: Array[String] = []
		for slot_index in assigned_slots:
			slot_numbers.append(str(slot_index + 1))
		var slot_text := ""
		for slot_number in slot_numbers:
			if not slot_text.is_empty():
				slot_text += ", "
			slot_text += slot_number
		assigned_text = "Equipped in slot(s): " + slot_text
	var equipped_label := Label.new()
	equipped_label.text = assigned_text
	equipped_label.add_theme_font_size_override("font_size", 10)
	equipped_label.add_theme_color_override("font_color", MUTED_INK_COLOR)
	details.add_child(equipped_label)

	var actions := VBoxContainer.new()
	actions.custom_minimum_size = Vector2(132.0, 0.0)
	actions.add_theme_constant_override("separation", 6)
	row_layout.add_child(actions)

	var discovered_label := Label.new()
	discovered_label.text = "LEARNED"
	discovered_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	discovered_label.add_theme_font_size_override("font_size", 10)
	discovered_label.add_theme_color_override("font_color", Color("#4F7650"))
	actions.add_child(discovered_label)

	var slot_selector := OptionButton.new()
	slot_selector.name = "SlotSelector"
	slot_selector.custom_minimum_size = Vector2(126.0, 30.0)
	slot_selector.add_item("Choose slot…", -1)
	for slot_index in range(SpellLoadout.SLOT_COUNT):
		slot_selector.add_item("Slot %d" % (slot_index + 1), slot_index)
	slot_selector.select(0)
	actions.add_child(slot_selector)

	var equip_button := Button.new()
	equip_button.name = "EquipButton"
	equip_button.text = "EQUIP"
	equip_button.custom_minimum_size = Vector2(126.0, 30.0)
	equip_button.pressed.connect(_equip_spell.bind(spell.spell_id, slot_selector))
	actions.add_child(equip_button)
	return row


func _on_spell_row_gui_input(event: InputEvent, spell_id: StringName) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			_select_spell(spell_id)
			accept_event()


func _add_empty_state(is_collection_empty: bool) -> void:
	var empty_state := VBoxContainer.new()
	empty_state.name = "EmptyState"
	empty_state.custom_minimum_size = Vector2(0.0, 260.0)
	empty_state.alignment = BoxContainer.ALIGNMENT_CENTER
	empty_state.add_theme_constant_override("separation", 8)
	_spell_list.add_child(empty_state)

	var heading := Label.new()
	heading.name = "EmptyStateTitle"
	heading.text = "Your collection is empty" if is_collection_empty else "No %s spells discovered yet" % _category_name(_last_category)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 21)
	heading.add_theme_color_override("font_color", INK_COLOR)
	empty_state.add_child(heading)

	var explanation := Label.new()
	explanation.text = (
		"Spells discovered throughout your journey will be recorded here."
		if is_collection_empty
		else "Discover spells during your journey to add them to this discipline."
	)
	explanation.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.add_theme_font_size_override("font_size", 13)
	explanation.add_theme_color_override("font_color", MUTED_INK_COLOR)
	empty_state.add_child(explanation)


func _refresh_hotbar() -> void:
	for child in _hotbar_container.get_children():
		_hotbar_container.remove_child(child)
		child.queue_free()

	for slot_index in range(SpellLoadout.SLOT_COUNT):
		var slot: HUDHotbarSlot = HotbarSlotScript.new()
		slot.configure(str(slot_index + 1), "◇", GOLD_COLOR)
		slot.set_spell_data(SpellCatalogue.get_spell(_loadout.get_spell_id(slot_index)))
		if _casting_controller != null:
			slot.set_casting(_casting_controller.is_casting(slot_index + 1))
		_hotbar_container.add_child(slot)


func _apply_category_style(button: Button, is_selected: bool) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#CFC1A6") if not is_selected else Color("#6A7651")
	normal.border_color = PANEL_BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(7)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#D9CBAF") if not is_selected else Color("#78865C")
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", INK_COLOR if not is_selected else Color("#FFF6E4"))
	button.add_theme_color_override("font_hover_color", INK_COLOR if not is_selected else Color("#FFF6E4"))


func _category_name(category: StringName) -> String:
	return String(CATEGORY_LABELS.get(category, String(category).capitalize()))


func _on_spell_progression_changed(_spell_id: StringName) -> void:
	_refresh()


func _on_loadout_changed(_slot_index: int, _spell_id: StringName) -> void:
	_refresh()


func _exit_tree() -> void:
	if visible and get_tree() != null:
		get_tree().paused = _previous_paused_state
