# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node
class_name SpellLoadout

signal slot_changed(slot_index: int, spell_id: StringName)

const SLOT_COUNT := 5
const EMPTY_SPELL: StringName = &""

@export var progression_path: NodePath = ^"../SpellProgression"

var _progression: PlayerSpellProgression
var _slots: Array[StringName] = [EMPTY_SPELL, EMPTY_SPELL, EMPTY_SPELL, EMPTY_SPELL, EMPTY_SPELL]


func _ready() -> void:
	_progression = get_node_or_null(progression_path) as PlayerSpellProgression
	if _progression == null:
		push_error("SpellLoadout requires a PlayerSpellProgression.")
		return
	_progression.spell_revoked.connect(_on_spell_revoked)


func assign_spell(slot_index: int, spell_id: StringName) -> bool:
	if not _is_valid_slot(slot_index) or _progression == null:
		return false
	if not SpellCatalogue.has_spell(spell_id) or not _progression.has_spell(spell_id):
		return false
	if _slots[slot_index] == spell_id:
		return true
	_slots[slot_index] = spell_id
	slot_changed.emit(slot_index, spell_id)
	return true


func clear_slot(slot_index: int) -> bool:
	if not _is_valid_slot(slot_index) or _slots[slot_index].is_empty():
		return false
	_slots[slot_index] = EMPTY_SPELL
	slot_changed.emit(slot_index, EMPTY_SPELL)
	return true


func get_spell_id(slot_index: int) -> StringName:
	if not _is_valid_slot(slot_index):
		return EMPTY_SPELL
	return _slots[slot_index]


func get_slots() -> Array[StringName]:
	var result: Array[StringName] = []
	result.assign(_slots)
	return result


func get_assigned_slots(spell_id: StringName) -> Array[int]:
	var result: Array[int] = []
	for index in range(SLOT_COUNT):
		if _slots[index] == spell_id:
			result.append(index)
	return result


func _is_valid_slot(slot_index: int) -> bool:
	return slot_index >= 0 and slot_index < SLOT_COUNT


func _on_spell_revoked(spell_id: StringName) -> void:
	for index in range(SLOT_COUNT):
		if _slots[index] == spell_id:
			_slots[index] = EMPTY_SPELL
			slot_changed.emit(index, EMPTY_SPELL)
