# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Resource
class_name SpellDefinition

const DamageTypes = preload("res://scripts/combat/damage_types.gd")
const CATEGORIES: Array[StringName] = [&"fire", &"ice", &"spark", &"poison"]
const DELIVERY_TYPES: Array[StringName] = [&"projectile", &"cone_area", &"radial_area", &"chain", &"placed_area"]

@export var spell_id: StringName = &""
@export var display_name: String = ""
@export_enum("fire", "ice", "spark", "poison") var category: StringName = &"fire"
@export var damage_type: StringName = DamageTypes.FIRE
@export_enum("projectile", "cone_area", "radial_area", "chain", "placed_area") var delivery_type: StringName = &"projectile"
@export_multiline var short_description: String = ""
@export_multiline var combat_explanation: String = ""
@export var icon_idle: Texture2D
@export var icon_active: Texture2D


func is_valid() -> bool:
	return (
		not spell_id.is_empty()
		and not display_name.strip_edges().is_empty()
		and not short_description.strip_edges().is_empty()
		and not combat_explanation.strip_edges().is_empty()
		and CATEGORIES.has(category)
		and DELIVERY_TYPES.has(delivery_type)
		and DamageTypes.is_valid(damage_type)
		and icon_idle != null
		and icon_active != null
	)
