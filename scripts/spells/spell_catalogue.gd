# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends RefCounted
class_name SpellCatalogue

const _SPELLS: Array[SpellDefinition] = [
	preload("res://resources/spells/fireball.tres"),
	preload("res://resources/spells/fire_breath.tres"),
	preload("res://resources/spells/ice_pick.tres"),
	preload("res://resources/spells/radial_ice.tres"),
	preload("res://resources/spells/bolt.tres"),
	preload("res://resources/spells/chain_lightning.tres"),
	preload("res://resources/spells/poison_cloud.tres"),
	preload("res://resources/spells/venom_dart.tres"),
]

const CATEGORIES: Array[StringName] = [&"fire", &"ice", &"spark", &"poison"]


static func get_all_spells() -> Array[SpellDefinition]:
	var result: Array[SpellDefinition] = []
	for spell in _SPELLS:
		result.append(spell)
	return result


static func get_spell(spell_id: StringName) -> SpellDefinition:
	for spell in _SPELLS:
		if spell.spell_id == spell_id and spell.is_valid():
			return spell
	return null


static func get_spells_for_category(category: StringName) -> Array[SpellDefinition]:
	var result: Array[SpellDefinition] = []
	for spell in _SPELLS:
		if spell.category == category and spell.is_valid():
			result.append(spell)
	return result


static func has_spell(spell_id: StringName) -> bool:
	return get_spell(spell_id) != null
