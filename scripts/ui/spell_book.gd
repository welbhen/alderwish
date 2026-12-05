# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Control
class_name SpellBookUI

const HotbarSlotScript = preload("res://scripts/ui/hotbar_slot.gd")
const SpellBookRowScript = preload("res://scripts/ui/spell_book_row.gd")

const PANEL_BACKGROUND := Color("#E9E2CC")
const PANEL_BORDER := Color("#6D573E")
const INK_COLOR := Color("#342A24")
const MUTED_INK_COLOR := Color("#6E6254")
const GOLD_COLOR := Color("#F0D9A8")
const CATEGORY_LABELS := {
	"fire": "Fire",
	"ice": "Ice",
	"spark": "Spark",
	"poison": "Poison",
}

@export var progression_path: NodePath = ^"../../Player/SpellProgression"
@export var loadout_path: NodePath = ^"../../Player/SpellLoadout"
@export var casting_controller_path: NodePath = ^"../../Player/SpellCastingController"
@export var interaction_controller_path: NodePath = ^"../../Player/PlayerInteractionController"
@export var pointer_presenter_path: NodePath = ^"../PointerPresenter"

var _progression: PlayerSpellProgression
var _loadout: SpellLoadout
var _casting_controller: SpellCastingController
var _interaction_controller: PlayerInteractionController
var _pointer_presenter: PointerPresenter

var _spell_list: VBoxContainer
var _type_filter: OptionButton
var _learned_count_label: Label
var _hotbar_container: HBoxContainer
var _feedback_label: Label
var _selected_type_filter: String = "all"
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

	var collection_toolbar := HBoxContainer.new()
	collection_toolbar.name = "CollectionToolbar"
	collection_toolbar.add_theme_constant_override("separation", 12)
	layout.add_child(collection_toolbar)

	var collection_label := Label.new()
	collection_label.text = "SPELL COLLECTION"
	collection_label.add_theme_font_size_override("font_size", 12)
	collection_label.add_theme_color_override("font_color", MUTED_INK_COLOR)
	collection_toolbar.add_child(collection_label)

	_learned_count_label = Label.new()
	_learned_count_label.name = "LearnedCount"
	_learned_count_label.add_theme_font_size_override("font_size", 12)
	_learned_count_label.add_theme_color_override("font_color", INK_COLOR)
	collection_toolbar.add_child(_learned_count_label)

	var toolbar_spacer := Control.new()
	toolbar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection_toolbar.add_child(toolbar_spacer)

	var filter_label := Label.new()
	filter_label.text = "TYPE"
	filter_label.add_theme_font_size_override("font_size", 11)
	filter_label.add_theme_color_override("font_color", MUTED_INK_COLOR)
	collection_toolbar.add_child(filter_label)

	_type_filter = OptionButton.new()
	_type_filter.name = "TypeFilter"
	_type_filter.custom_minimum_size = Vector2(150.0, 34.0)
	_type_filter.add_item("All Types", 0)
	for index in range(SpellCatalogue.CATEGORIES.size()):
		var category: String = SpellCatalogue.CATEGORIES[index]
		_type_filter.add_item(_category_name(category), index + 1)
	_type_filter.item_selected.connect(_on_type_filter_selected)
	collection_toolbar.add_child(_type_filter)

	var scroll := ScrollContainer.new()
	scroll.name = "SpellScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	layout.add_child(scroll)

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
	_pointer_presenter = get_node_or_null(pointer_presenter_path) as PointerPresenter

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
	if _pointer_presenter != null:
		_pointer_presenter.set_ui_interaction_active(true)
	get_tree().paused = true
	_feedback_label.text = ""
	_refresh()


func _close_book() -> void:
	if not visible:
		return
	visible = false
	if _pointer_presenter != null:
		_pointer_presenter.set_ui_interaction_active(false)
	get_tree().paused = _previous_paused_state


func _on_inventory_toggle_requested() -> void:
	if visible:
		_close_book()
	else:
		_open_book()


func _on_type_filter_selected(selected_index: int) -> void:
	if selected_index < 0 or selected_index > SpellCatalogue.CATEGORIES.size():
		return
	_type_filter.select(selected_index)
	_selected_type_filter = "all" if selected_index == 0 else SpellCatalogue.CATEGORIES[selected_index - 1]
	_selected_spell_id = &""
	_feedback_label.text = ""
	_refresh_spell_list()


func _select_spell(spell_id: StringName) -> void:
	_selected_spell_id = spell_id
	_refresh_spell_list()
	var selected_row := _spell_list.find_child("SpellRow_%s" % String(spell_id), false, false) as Control
	if selected_row != null:
		selected_row.grab_focus()


func _equip_spell(spell_id: StringName, slot_index: int) -> void:
	if _loadout == null:
		return
	if slot_index < 0:
		_feedback_label.text = "Choose a hotbar slot first."
		return
	if not _loadout.assign_spell(slot_index, spell_id):
		_feedback_label.text = "That spell cannot be equipped. Discover it first."
		return
	var spell := SpellCatalogue.get_spell(spell_id)
	_feedback_label.text = "Equipped %s in slot %d." % [spell.display_name, slot_index + 1]
	_selected_spell_id = spell_id
	_refresh()


func _refresh() -> void:
	if _progression == null or _loadout == null:
		return
	_refresh_collection_summary()
	_refresh_spell_list()
	_refresh_hotbar()


func _refresh_collection_summary() -> void:
	var learned_count := _progression.get_discovered_spell_ids().size()
	_learned_count_label.text = "%d / %d learned" % [learned_count, SpellCatalogue.get_all_spells().size()]


func _refresh_spell_list() -> void:
	for child in _spell_list.get_children():
		_spell_list.remove_child(child)
		child.queue_free()

	var visible_spells: Array[SpellDefinition] = []
	for spell in SpellCatalogue.get_all_spells():
		if _selected_type_filter != "all" and spell.category != _selected_type_filter:
			continue
		visible_spells.append(spell)

	if visible_spells.is_empty():
		_add_empty_state()
		return

	var selected_exists := false
	for spell in visible_spells:
		if spell.spell_id == _selected_spell_id:
			selected_exists = true
		var is_learned := _progression.has_spell(spell.spell_id)
		_spell_list.add_child(_build_spell_row(spell, is_learned, spell.spell_id == _selected_spell_id))
	if not selected_exists:
		_selected_spell_id = &""


func _build_spell_row(spell: SpellDefinition, is_learned: bool, is_selected: bool) -> Control:
	var row: SpellBookRow = SpellBookRowScript.new()
	row.configure(spell, _loadout.get_assigned_slots(spell.spell_id), is_learned, is_selected)
	row.selected.connect(_select_spell)
	row.equip_requested.connect(_equip_spell)
	return row


func _add_empty_state() -> void:
	var empty_state := VBoxContainer.new()
	empty_state.name = "EmptyState"
	empty_state.custom_minimum_size = Vector2(0.0, 160.0)
	empty_state.alignment = BoxContainer.ALIGNMENT_CENTER
	empty_state.add_theme_constant_override("separation", 8)
	_spell_list.add_child(empty_state)

	var heading := Label.new()
	heading.name = "EmptyStateTitle"
	heading.text = "No spells in this type"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 21)
	heading.add_theme_color_override("font_color", INK_COLOR)
	empty_state.add_child(heading)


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


func _category_name(category: String) -> String:
	return String(CATEGORY_LABELS.get(category, String(category).capitalize()))


func _on_spell_progression_changed(_spell_id: StringName) -> void:
	_refresh()


func _on_loadout_changed(_slot_index: int, _spell_id: StringName) -> void:
	_refresh()


func _exit_tree() -> void:
	if visible:
		if _pointer_presenter != null:
			_pointer_presenter.set_ui_interaction_active(false)
		if get_tree() != null:
			get_tree().paused = _previous_paused_state
