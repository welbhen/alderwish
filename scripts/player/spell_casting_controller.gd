# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node
class_name SpellCastingController

signal spell_cast_requested(spell_id: StringName, slot: int)
signal cast_state_changed(slot: int, is_casting: bool)

const SLOT_COUNT := SpellLoadout.SLOT_COUNT

@export var interaction_controller_path: NodePath = ^"../PlayerInteractionController"
@export var loadout_path: NodePath = ^"../SpellLoadout"

var _interaction_controller: PlayerInteractionController
var _loadout: SpellLoadout
var _casting_slots: Array[bool] = [false, false, false, false, false]


func _ready() -> void:
	_interaction_controller = get_node_or_null(interaction_controller_path) as PlayerInteractionController
	_loadout = get_node_or_null(loadout_path) as SpellLoadout
	if _interaction_controller == null:
		push_error("SpellCastingController requires a PlayerInteractionController.")
		return
	if _loadout == null:
		push_error("SpellCastingController requires a SpellLoadout.")
		return
	_interaction_controller.skill_requested.connect(_on_skill_requested)
	_loadout.slot_changed.connect(_on_loadout_slot_changed)


func set_casting(slot: int, is_casting: bool) -> void:
	if not _is_valid_slot(slot) or _loadout == null:
		return
	var index := slot - 1
	if is_casting and _loadout.get_spell_id(index).is_empty():
		return
	if _casting_slots[index] == is_casting:
		return
	_casting_slots[index] = is_casting
	cast_state_changed.emit(slot, is_casting)


func is_casting(slot: int) -> bool:
	if not _is_valid_slot(slot):
		return false
	return _casting_slots[slot - 1]


func _on_skill_requested(slot: int) -> void:
	if not _is_valid_slot(slot) or _loadout == null:
		return
	var spell_id := _loadout.get_spell_id(slot - 1)
	if spell_id.is_empty():
		return
	# The spell runtime subscribes to this request; this controller does not own effects.
	spell_cast_requested.emit(spell_id, slot)


func _on_loadout_slot_changed(slot_index: int, _spell_id: StringName) -> void:
	set_casting(slot_index + 1, false)


func _is_valid_slot(slot: int) -> bool:
	return slot >= 1 and slot <= SLOT_COUNT
