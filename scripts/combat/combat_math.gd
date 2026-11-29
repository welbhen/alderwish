# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends RefCounted
class_name CombatMath


## Round a non-negative gameplay quantity using round-half-up to one decimal.
static func round_to_tenth(value: float) -> float:
	if not is_finite(value) or value < 0.0:
		push_warning("CombatMath.round_to_tenth expects a finite, non-negative value.")
		return 0.0

	return floor(value * 10.0 + 0.5) / 10.0


## Apply a validated category modifier and normalize the resulting damage.
static func calculate_damage(base_damage: float, modifier_percent: float) -> float:
	if not is_finite(base_damage) or base_damage < 0.0:
		push_warning("Base damage must be finite and non-negative.")
		return 0.0
	if not is_finite(modifier_percent) or modifier_percent < -100.0:
		push_warning("Damage modifier must be finite and at least -100%.")
		return 0.0

	var multiplier := 1.0 + modifier_percent / 100.0
	return round_to_tenth(base_damage * multiplier)
