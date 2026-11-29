# Copyright 2026 Welbherth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends RefCounted
class_name DamageTypes

## Central registry for damage category identifiers.
## Add future categories here rather than scattering identifiers through gameplay code.

const PHYSICAL: StringName = &"physical"
const FIRE: StringName = &"fire"
const ICE: StringName = &"ice"
const BOLT_SPARK: StringName = &"bolt_spark"
const POISON: StringName = &"poison"

const DEFINITIONS: Dictionary = {
	PHYSICAL: "Physical Damage",
	FIRE: "Fire Damage",
	ICE: "Ice Damage",
	BOLT_SPARK: "Bolt / Spark Damage",
	POISON: "Poison Damage",
}


static func is_valid(damage_type: StringName) -> bool:
	return DEFINITIONS.has(damage_type)


static func get_display_name(damage_type: StringName) -> String:
	return String(DEFINITIONS.get(damage_type, ""))
