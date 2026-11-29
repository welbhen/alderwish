# Copyright 2026 Welbherth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Resource
class_name StatusEffectData

const DamageTypes = preload("res://scripts/combat/damage_types.gd")

enum EffectCategory {
	BUFF,
	DEBUFF,
}

enum EffectBehavior {
	HEAL_OVER_TIME,
	DAMAGE_OVER_TIME,
}

@export var effect_id: StringName = &""
@export var category: EffectCategory = EffectCategory.BUFF
@export var behavior: EffectBehavior = EffectBehavior.HEAL_OVER_TIME
@export_range(0.1, 100000.0, 0.1) var magnitude: float = 1.0
## Stored as a float so fractional authored values can be rejected explicitly.
@export_range(0.0, 100000.0, 0.1) var duration_seconds: float = 1.0
@export var damage_type: StringName = DamageTypes.PHYSICAL


func is_valid() -> bool:
	if effect_id.is_empty():
		return false
	if not is_finite(magnitude) or magnitude <= 0.0:
		return false
	if not is_finite(duration_seconds) or duration_seconds <= 0.0:
		return false
	if not is_equal_approx(duration_seconds, roundf(duration_seconds)):
		return false

	if category == EffectCategory.BUFF:
		return behavior == EffectBehavior.HEAL_OVER_TIME

	if category == EffectCategory.DEBUFF:
		return (
			behavior == EffectBehavior.DAMAGE_OVER_TIME
			and DamageTypes.is_valid(damage_type)
		)

	return false


func get_duration_ticks() -> int:
	if not is_valid():
		return 0
	return int(roundf(duration_seconds))
