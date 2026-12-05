# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node
class_name PlayerSpellProgression

signal spell_discovered(spell_id: StringName)
signal spell_revoked(spell_id: StringName)

var _discovered_spell_ids: Array[StringName] = []


func discover_spell(spell_id: StringName) -> bool:
	if not SpellCatalogue.has_spell(spell_id) or has_spell(spell_id):
		return false
	_discovered_spell_ids.append(spell_id)
	spell_discovered.emit(spell_id)
	return true


func discover_all() -> int:
	var discovered_count := 0
	for spell in SpellCatalogue.get_all_spells():
		if discover_spell(spell.spell_id):
			discovered_count += 1
	return discovered_count


func revoke_spell(spell_id: StringName) -> bool:
	var index := _discovered_spell_ids.find(spell_id)
	if index < 0:
		return false
	_discovered_spell_ids.remove_at(index)
	spell_revoked.emit(spell_id)
	return true


func has_spell(spell_id: StringName) -> bool:
	return _discovered_spell_ids.has(spell_id)


func get_discovered_spell_ids() -> Array[StringName]:
	var result: Array[StringName] = []
	result.assign(_discovered_spell_ids)
	return result


func get_discovered_spells() -> Array[SpellDefinition]:
	var result: Array[SpellDefinition] = []
	for spell_id in _discovered_spell_ids:
		var spell := SpellCatalogue.get_spell(spell_id)
		if spell != null:
			result.append(spell)
	return result
