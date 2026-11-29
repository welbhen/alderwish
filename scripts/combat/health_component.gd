# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node
class_name HealthComponent

const CombatMath = preload("res://scripts/combat/combat_math.gd")
const DamageTypes = preload("res://scripts/combat/damage_types.gd")
const StatusEffectData = preload("res://scripts/combat/status_effect_data.gd")

signal health_changed(current: float, maximum: float)
## Emits calculated damage after modifiers, before health is clamped for overkill.
signal damage_received(amount: float)
## Emits the actual amount of health restored after normalization and the maximum-health cap.
signal healed(amount: float)
signal died

@export_range(0.1, 100000.0, 0.1) var maximum_health: float = 100.0
@export_range(0.1, 100000.0, 0.1) var starting_health: float = 100.0

var current_health: float = 0.0
var is_dead: bool = false

var _damage_modifiers: Dictionary = {}
var _active_effects: Dictionary = {}
var _initialized: bool = false


class ActiveEffect:
	extends RefCounted

	var definition: StatusEffectData
	var elapsed_since_tick: float = 0.0
	var ticks_remaining: int = 0

	func _init(effect_definition: StatusEffectData) -> void:
		definition = effect_definition
		ticks_remaining = effect_definition.get_duration_ticks()


func _ready() -> void:
	if not _initialized and not initialize(maximum_health, starting_health):
		push_error("HealthComponent could not initialize; check its exported health values.")


## Explicit initialization also makes the component straightforward to test in isolation.
func initialize(maximum: float, initial: float) -> bool:
	# Initialization is a one-time lifecycle transition. In particular, a dead
	# component must never be revived by resetting its health values.
	if _initialized:
		return false
	if not is_finite(maximum) or maximum <= 0.0:
		return false
	if not is_finite(initial) or initial < 0.0:
		return false

	maximum_health = CombatMath.round_to_tenth(maximum)
	starting_health = initial
	if maximum_health <= 0.0:
		return false

	current_health = minf(CombatMath.round_to_tenth(initial), maximum_health)
	is_dead = is_zero_approx(current_health)
	_damage_modifiers.clear()
	_active_effects.clear()
	_initialized = true
	return true


func receive_damage(base_damage: float, damage_type: StringName) -> void:
	if is_dead:
		return
	if not is_finite(base_damage) or base_damage < 0.0:
		push_warning("HealthComponent rejected invalid base damage.")
		return
	if not DamageTypes.is_valid(damage_type):
		push_warning("HealthComponent rejected an unknown damage category.")
		return

	var modifier := float(_damage_modifiers.get(damage_type, 0.0))
	var calculated_damage := CombatMath.calculate_damage(base_damage, modifier)
	damage_received.emit(calculated_damage)

	var previous_health := current_health
	current_health = CombatMath.round_to_tenth(maxf(0.0, current_health - calculated_damage))
	if not is_equal_approx(previous_health, current_health):
		health_changed.emit(current_health, maximum_health)

	if current_health <= 0.0:
		_enter_dead_state()


func heal(amount: float) -> void:
	if is_dead:
		return
	if not is_finite(amount) or amount <= 0.0:
		push_warning("HealthComponent rejected invalid healing.")
		return

	var normalized_amount := CombatMath.round_to_tenth(amount)
	if normalized_amount <= 0.0:
		return

	var previous_health := current_health
	current_health = minf(
		maximum_health,
		CombatMath.round_to_tenth(current_health + normalized_amount)
	)
	var actual_healing := CombatMath.round_to_tenth(current_health - previous_health)

	if actual_healing > 0.0:
		healed.emit(actual_healing)
		health_changed.emit(current_health, maximum_health)


func set_damage_modifier(damage_type: StringName, modifier_percent: float) -> bool:
	if not DamageTypes.is_valid(damage_type):
		push_warning("HealthComponent rejected an unknown damage category.")
		return false
	if not is_finite(modifier_percent) or modifier_percent < -100.0:
		push_warning("HealthComponent rejected an invalid damage modifier.")
		return false

	_damage_modifiers[damage_type] = modifier_percent
	return true


func apply_effect(effect: StatusEffectData) -> bool:
	if is_dead:
		return false
	if effect == null or not effect.is_valid():
		push_warning("HealthComponent rejected an invalid status effect.")
		return false

	# Replacing the record resets both duration and the first-tick delay.
	_active_effects[effect.effect_id] = ActiveEffect.new(effect.duplicate(true))
	return true


func remove_effect(effect_id: StringName) -> bool:
	if not _active_effects.has(effect_id):
		return false
	_active_effects.erase(effect_id)
	return true


## Advance effect time deterministically; _process delegates to this method.
func advance_time(delta: float) -> void:
	if is_dead or _active_effects.is_empty():
		return
	if not is_finite(delta) or delta < 0.0:
		push_warning("HealthComponent rejected an invalid time delta.")
		return
	if delta == 0.0:
		return

	for effect_id in _active_effects.keys():
		if not _active_effects.has(effect_id):
			continue

		var active_effect: ActiveEffect = _active_effects[effect_id]
		active_effect.elapsed_since_tick += delta

		while (
			active_effect.elapsed_since_tick >= 1.0
			and active_effect.ticks_remaining > 0
			and not is_dead
		):
			active_effect.elapsed_since_tick -= 1.0
			active_effect.ticks_remaining -= 1
			_apply_effect_tick(active_effect.definition)
			# A signal listener may remove or refresh this effect during the tick.
			if _active_effects.get(effect_id) != active_effect:
				break

		if _active_effects.get(effect_id) == active_effect and active_effect.ticks_remaining <= 0:
			_active_effects.erase(effect_id)

		if is_dead:
			break


func _process(delta: float) -> void:
	advance_time(delta)


func _apply_effect_tick(effect: StatusEffectData) -> void:
	match effect.behavior:
		StatusEffectData.EffectBehavior.HEAL_OVER_TIME:
			heal(effect.magnitude)
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME:
			receive_damage(effect.magnitude, effect.damage_type)


func _enter_dead_state() -> void:
	if is_dead:
		return

	is_dead = true
	_active_effects.clear()
	died.emit()
