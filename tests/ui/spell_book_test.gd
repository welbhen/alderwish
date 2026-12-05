# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const MainScene = preload("res://scenes/main/main.tscn")

var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	await process_frame

	var spell_book := main.get_node("HUDLayer/SpellBook") as SpellBookUI
	var interaction := main.get_node("Player/PlayerInteractionController") as PlayerInteractionController
	var progression := main.get_node("Player/SpellProgression") as PlayerSpellProgression
	var loadout := main.get_node("Player/SpellLoadout") as SpellLoadout
	var pointer := main.get_node("HUDLayer/PointerPresenter") as PointerPresenter

	_assert(not spell_book.visible, "Spell Book is closed on startup")
	_assert(not paused, "gameplay is not paused while the Spell Book is closed")
	interaction.inventory_toggle_requested.emit()
	_assert(spell_book.visible, "existing inventory input opens the Spell Book")
	_assert(paused, "opening the Spell Book pauses gameplay")
	_assert(pointer._ui_interaction_active, "opening the Spell Book activates native UI cursor mode")
	_assert(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "native mouse cursor is visible over the Spell Book")
	_assert(spell_book.find_child("LearnedCount", true, false) != null, "collection header displays a learned-spell counter")
	_assert(spell_book.find_child("TypeFilter", true, false) is OptionButton, "collection exposes a type dropdown instead of a category sidebar")
	_assert(spell_book.find_child("Category_fire", true, false) == null, "category sidebar is not present")
	_assert(spell_book.find_child("EmptyStateTitle", true, false) == null, "complete catalogue is visible even when no spells are learned")
	_assert(spell_book.find_child("SpellRow_fireball", true, false) != null, "undiscovered Fireball remains visible")
	_assert(spell_book.find_child("SpellRow_venom_dart", true, false) != null, "all catalogue entries are displayed")
	_assert(spell_book._learned_count_label.text == "0 / 8 learned", "learned counter starts at zero")

	var locked_row := spell_book.find_child("SpellRow_fireball", true, false)
	if locked_row != null:
		var locked_selector := locked_row.find_child("SlotSelector", true, false) as OptionButton
		var locked_equip_button := locked_row.find_child("EquipButton", true, false) as Button
		_assert(locked_selector != null and locked_selector.disabled, "undiscovered spells cannot select a hotbar slot")
		_assert(locked_equip_button != null and locked_equip_button.disabled, "undiscovered spells cannot be equipped")

	_assert(progression.discover_spell(&"fireball"), "test discovers a spell while the menu is open")
	_assert(spell_book._learned_count_label.text == "1 / 8 learned", "learned counter updates after discovery")
	var spell_row := spell_book.find_child("SpellRow_fireball", true, false)
	_assert(spell_row != null, "discovered spell remains visible in the catalogue")
	if spell_row != null:
		var selector := spell_row.find_child("SlotSelector", true, false) as OptionButton
		var equip_button := spell_row.find_child("EquipButton", true, false) as Button
		_assert(selector != null and equip_button != null, "spell row exposes slot selection and equip action")
		if selector != null and equip_button != null:
			_assert(not selector.disabled and not equip_button.disabled, "learned spell can be equipped")
			selector.select(2)
			equip_button.pressed.emit()
			_assert(loadout.get_spell_id(1) == &"fireball", "Spell Book equips the selected spell into the chosen hotbar slot")

	var casting := main.get_node("Player/SpellCastingController") as SpellCastingController
	var fireball := SpellCatalogue.get_spell(&"fireball")
	casting.set_casting(2, true)
	var assigned_hud_slot := main.get_node("HUDLayer/PlayerHUD/Hotbar").get_child(1) as HUDHotbarSlot
	_assert(assigned_hud_slot._icon_texture.texture == fireball.icon_active, "HUD uses the active icon only while the spell is casting")
	_assert(not assigned_hud_slot._caption_label.visible, "equipped hotbar slot hides the spell name and displays only its icon")
	casting.set_casting(2, false)
	_assert(assigned_hud_slot._icon_texture.texture == fireball.icon_idle, "HUD returns to the idle icon when casting ends")

	var hud_hotbar_slot := main.get_node("HUDLayer/PlayerHUD/Hotbar").get_child(1) as HUDHotbarSlot
	_assert(hud_hotbar_slot != null and not hud_hotbar_slot.tooltip_text.is_empty(), "HUD hotbar exposes slot tooltip text")
	var type_filter := spell_book.find_child("TypeFilter", true, false) as OptionButton
	type_filter.select(2)
	type_filter.item_selected.emit(2)
	_assert(spell_book._selected_type_filter == "ice", "type dropdown filters the catalogue by spell type")
	_assert(spell_book.find_child("SpellRow_ice_pick", true, false) != null, "selected type shows matching spells")
	_assert(spell_book.find_child("SpellRow_fireball", true, false) == null, "selected type hides nonmatching spells")
	spell_book._close_book()
	_assert(not paused, "closing the Spell Book restores the previous unpaused state")
	_assert(not pointer._ui_interaction_active, "closing the Spell Book restores gameplay cursor mode")
	interaction.inventory_toggle_requested.emit()
	_assert(spell_book.visible and paused, "Spell Book can be reopened through the same menu input")
	_assert(spell_book._selected_type_filter == "ice", "last viewed type filter is restored when the menu is reopened")

	var escape_event := InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	escape_event.pressed = true
	spell_book._input(escape_event)
	_assert(not spell_book.visible and not paused, "Escape closes the Spell Book and resumes gameplay")

	main.queue_free()
	current_scene = null
	await process_frame
	if _failures.is_empty():
		print("PASS: spell book UI tests")
		quit(0)
	else:
		for failure in _failures:
			push_error(failure)
		quit(1)


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("FAIL: " + message)
