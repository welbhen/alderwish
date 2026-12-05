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

	_assert(not spell_book.visible, "Spell Book is closed on startup")
	_assert(not paused, "gameplay is not paused while the Spell Book is closed")
	interaction.inventory_toggle_requested.emit()
	_assert(spell_book.visible, "existing inventory input opens the Spell Book")
	_assert(paused, "opening the Spell Book pauses gameplay")
	_assert(spell_book.find_child("EmptyStateTitle", true, false) != null, "undiscovered collection displays the empty state")

	_assert(progression.discover_spell(&"fireball"), "test discovers a spell while the menu is open")
	var spell_row := spell_book.find_child("SpellRow_fireball", true, false)
	_assert(spell_row != null, "discovered spell appears in its category")
	if spell_row != null:
		var selector := spell_row.find_child("SlotSelector", true, false) as OptionButton
		var equip_button := spell_row.find_child("EquipButton", true, false) as Button
		_assert(selector != null and equip_button != null, "spell row exposes slot selection and equip action")
		if selector != null and equip_button != null:
			selector.select(2)
			equip_button.pressed.emit()
			_assert(loadout.get_spell_id(1) == &"fireball", "Spell Book equips the selected spell into the chosen hotbar slot")
	var casting := main.get_node("Player/SpellCastingController") as SpellCastingController
	var fireball := SpellCatalogue.get_spell(&"fireball")
	casting.set_casting(2, true)
	var assigned_hud_slot := main.get_node("HUDLayer/PlayerHUD/Hotbar").get_child(1) as HUDHotbarSlot
	_assert(assigned_hud_slot._icon_texture.texture == fireball.icon_active, "HUD uses the active icon only while the spell is casting")
	casting.set_casting(2, false)
	_assert(assigned_hud_slot._icon_texture.texture == fireball.icon_idle, "HUD returns to the idle icon when casting ends")

	var hud_hotbar_slot := main.get_node("HUDLayer/PlayerHUD/Hotbar").get_child(1) as HUDHotbarSlot
	_assert(hud_hotbar_slot != null and not hud_hotbar_slot.tooltip_text.is_empty(), "HUD hotbar exposes slot tooltip text")
	spell_book._select_category(&"ice")
	spell_book._close_book()
	_assert(not paused, "closing the Spell Book restores the previous unpaused state")
	interaction.inventory_toggle_requested.emit()
	_assert(spell_book.visible and paused, "Spell Book can be reopened through the same menu input")
	_assert(spell_book._last_category == &"ice", "last viewed category is restored when the menu is reopened")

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
