# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const CombatMath = preload("res://scripts/combat/combat_math.gd")
const DamageTypes = preload("res://scripts/combat/damage_types.gd")
const HealthComponent = preload("res://scripts/combat/health_component.gd")
const StatusEffectData = preload("res://scripts/combat/status_effect_data.gd")

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_rounding_and_damage_math()
	_test_initialization_and_health_boundaries()
	_test_invalid_numeric_inputs_are_rejected()
	_test_health_modifiers_and_overkill()
	_test_healing_and_death()
	_test_effect_timing_and_refresh()
	_test_multiple_effects_and_modifier_changes()
	_test_effect_removal_during_tick()
	_test_effect_refresh_during_tick()
	_test_hot_and_ten_second_duration()
	_test_effect_validation_and_cleanup()

	if _failures == 0:
		print("Health foundation tests passed.")
		quit(0)
	else:
		push_error("%d health foundation test(s) failed." % _failures)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)


func _make_health(maximum: float = 100.0, initial: float = 100.0) -> HealthComponent:
	var component := HealthComponent.new()
	_expect(component.initialize(maximum, initial), "health component initializes")
	root.add_child(component)
	_expect(is_equal_approx(component.current_health, minf(initial, maximum)), "configured initial health survives tree entry")
	return component


func _make_effect(
	id: StringName,
	behavior: int,
	magnitude: float,
	duration: float,
	damage_type: StringName = DamageTypes.PHYSICAL
) -> StatusEffectData:
	var effect := StatusEffectData.new()
	effect.effect_id = id
	effect.category = (
		StatusEffectData.EffectCategory.BUFF
		if behavior == StatusEffectData.EffectBehavior.HEAL_OVER_TIME
		else StatusEffectData.EffectCategory.DEBUFF
	)
	effect.behavior = behavior
	effect.magnitude = magnitude
	effect.duration_seconds = duration
	effect.damage_type = damage_type
	return effect


func _test_rounding_and_damage_math() -> void:
	_expect(is_equal_approx(CombatMath.round_to_tenth(100.12), 100.1), "round down to tenth")
	_expect(is_equal_approx(CombatMath.round_to_tenth(100.25), 100.3), "round half up")
	_expect(is_equal_approx(CombatMath.round_to_tenth(100.28), 100.3), "round up to tenth")
	_expect(is_equal_approx(CombatMath.calculate_damage(20.0, -10.0), 18.0), "negative modifier")
	_expect(is_equal_approx(CombatMath.calculate_damage(20.0, 10.0), 22.0), "positive modifier")
	_expect(is_equal_approx(CombatMath.calculate_damage(10.0, -100.0), 0.0), "full resistance")


func _test_health_modifiers_and_overkill() -> void:
	var component := _make_health(10.0, 5.0)
	var damage_events: Array[float] = []
	component.damage_received.connect(func(amount: float) -> void: damage_events.append(amount))

	_expect(component.set_damage_modifier(DamageTypes.PHYSICAL, 20.0), "set modifier")
	_expect(component.set_damage_modifier(DamageTypes.PHYSICAL, -20.0), "replace same-category modifier")
	_expect(component.set_damage_modifier(DamageTypes.FIRE, 50.0), "different category modifier")
	component.receive_damage(10.0, DamageTypes.PHYSICAL)
	_expect(is_equal_approx(component.current_health, 0.0), "overkill clamps health to zero")
	_expect(damage_events.size() == 1 and is_equal_approx(damage_events[0], 8.0), "overkill signal reports calculated damage")
	_expect(not component.set_damage_modifier(DamageTypes.PHYSICAL, -100.1), "reject modifier below -100")
	_expect(not component.set_damage_modifier(&"unknown", 0.0), "reject unknown category")
	component.queue_free()


func _test_healing_and_death() -> void:
	var component := _make_health(10.0, 8.0)
	var healed_events: Array[float] = []
	var death_events: Array[bool] = []
	component.healed.connect(func(amount: float) -> void: healed_events.append(amount))
	component.died.connect(func() -> void: death_events.append(true))

	component.heal(5.0)
	_expect(is_equal_approx(component.current_health, 10.0), "healing capped at maximum")
	_expect(healed_events.size() == 1 and is_equal_approx(healed_events[0], 2.0), "healed signal reports actual restored health")
	component.receive_damage(10.0, DamageTypes.PHYSICAL)
	component.receive_damage(1.0, DamageTypes.PHYSICAL)
	component.heal(5.0)
	_expect(component.is_dead, "zero health enters terminal dead state")
	_expect(death_events.size() == 1, "death signal emitted once")
	_expect(is_equal_approx(component.current_health, 0.0), "dead actor cannot be healed")
	component.queue_free()


func _test_effect_timing_and_refresh() -> void:
	var component := _make_health(100.0, 50.0)
	var dot := _make_effect(
		&"test_dot",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		3.0,
		3.0,
		DamageTypes.POISON
	)
	_expect(component.set_damage_modifier(DamageTypes.POISON, -10.0), "set poison modifier")
	_expect(component.apply_effect(dot), "apply valid DOT")
	component.advance_time(0.99)
	_expect(is_equal_approx(component.current_health, 50.0), "first tick waits one full second")
	component.advance_time(0.01)
	_expect(is_equal_approx(component.current_health, 47.3), "first DOT tick uses current modifier")

	var refreshed_dot := dot.duplicate(true) as StatusEffectData
	refreshed_dot.magnitude = 2.0
	refreshed_dot.duration_seconds = 2.0
	_expect(component.apply_effect(refreshed_dot), "reapply same effect ID")
	component.advance_time(0.99)
	_expect(is_equal_approx(component.current_health, 47.3), "reapplication restarts tick delay")
	component.advance_time(0.01)
	_expect(is_equal_approx(component.current_health, 45.5), "refreshed potency applies")
	component.advance_time(2.0)
	_expect(is_equal_approx(component.current_health, 43.7), "refreshed duration produces exactly two ticks")
	component.queue_free()


func _test_multiple_effects_and_modifier_changes() -> void:
	var component := _make_health(100.0, 50.0)
	var hot := _make_effect(
		&"coexisting_hot",
		StatusEffectData.EffectBehavior.HEAL_OVER_TIME,
		2.0,
		2.0
	)
	var dot := _make_effect(
		&"coexisting_dot",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		3.0,
		2.0,
		DamageTypes.POISON
	)
	_expect(component.apply_effect(hot), "apply HOT alongside another effect")
	_expect(component.apply_effect(dot), "apply DOT alongside another effect")
	component.advance_time(1.0)
	_expect(is_equal_approx(component.current_health, 49.0), "different effect IDs coexist and both tick")
	component.advance_time(1.0)
	_expect(is_equal_approx(component.current_health, 48.0), "coexisting effects complete their second tick")
	component.queue_free()

	var modifier_component := _make_health(100.0, 100.0)
	var modifier_dot := _make_effect(
		&"changing_modifier_dot",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		10.0,
		2.0,
		DamageTypes.FIRE
	)
	_expect(modifier_component.set_damage_modifier(DamageTypes.FIRE, -50.0), "set initial DOT modifier")
	_expect(modifier_component.apply_effect(modifier_dot), "apply modifier test DOT")
	modifier_component.advance_time(1.0)
	_expect(is_equal_approx(modifier_component.current_health, 95.0), "first DOT tick uses initial modifier")
	_expect(modifier_component.set_damage_modifier(DamageTypes.FIRE, 20.0), "replace modifier between DOT ticks")
	modifier_component.advance_time(1.0)
	_expect(is_equal_approx(modifier_component.current_health, 83.0), "next DOT tick uses updated modifier")
	modifier_component.queue_free()


func _test_effect_removal_during_tick() -> void:
	var component := _make_health(100.0, 100.0)
	var dot := _make_effect(
		&"remove_during_tick",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		1.0,
		5.0
	)
	_expect(component.apply_effect(dot), "apply effect before removal callback")
	component.damage_received.connect(
		func(_amount: float) -> void:
			component.remove_effect(&"remove_during_tick")
	)
	component.advance_time(5.0)
	_expect(is_equal_approx(component.current_health, 99.0), "removing effect during its tick prevents remaining ticks")
	component.advance_time(5.0)
	_expect(is_equal_approx(component.current_health, 99.0), "removed effect never ticks again")
	component.queue_free()


func _test_effect_refresh_during_tick() -> void:
	var component := _make_health(100.0, 100.0)
	var original_dot := _make_effect(
		&"refresh_during_tick",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		1.0,
		5.0
	)
	var refreshed_dot := _make_effect(
		&"refresh_during_tick",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		2.0,
		2.0
	)
	_expect(component.apply_effect(original_dot), "apply effect before refresh callback")
	component.damage_received.connect(
		func(_amount: float) -> void:
			component.apply_effect(refreshed_dot)
	)
	component.advance_time(5.0)
	_expect(is_equal_approx(component.current_health, 99.0), "refresh during tick stops processing the previous instance")
	component.advance_time(1.0)
	_expect(is_equal_approx(component.current_health, 97.0), "refreshed instance starts a new one-second tick schedule")
	component.queue_free()


func _test_hot_and_ten_second_duration() -> void:
	var component := _make_health(100.0, 50.0)
	var healed_events: Array[float] = []
	component.healed.connect(func(amount: float) -> void: healed_events.append(amount))

	var hot := _make_effect(
		&"test_hot",
		StatusEffectData.EffectBehavior.HEAL_OVER_TIME,
		1.0,
		10.0
	)
	_expect(component.apply_effect(hot), "apply valid HOT")
	component.advance_time(9.0)
	_expect(is_equal_approx(component.current_health, 59.0), "nine seconds produce nine HOT ticks")
	component.advance_time(1.0)
	_expect(is_equal_approx(component.current_health, 60.0), "ten-second effect produces exactly ten ticks")
	_expect(healed_events.size() == 10, "ten-second HOT emits ten healing events")
	component.queue_free()


func _test_initialization_and_health_boundaries() -> void:
	var component := HealthComponent.new()
	_expect(not component.initialize(0.0, 0.0), "reject zero maximum health")
	_expect(not component.initialize(NAN, 10.0), "reject NaN maximum health")
	_expect(not component.initialize(10.0, -1.0), "reject negative starting health")
	_expect(not component.initialize(10.0, INF), "reject infinite starting health")
	_expect(component.initialize(10.26, 12.35), "valid initialization succeeds after rejected attempts")
	_expect(is_equal_approx(component.maximum_health, 10.3), "maximum health rounds to one decimal")
	_expect(is_equal_approx(component.current_health, 10.3), "starting health is rounded then clamped")
	component.queue_free()

	var terminal_component := _make_health(10.0, 1.0)
	terminal_component.receive_damage(1.0, DamageTypes.PHYSICAL)
	_expect(terminal_component.is_dead, "lethal damage enters dead state")
	_expect(not terminal_component.initialize(100.0, 100.0), "dead component cannot be reinitialized")
	_expect(terminal_component.is_dead, "reinitialization cannot revive a dead component")
	_expect(is_equal_approx(terminal_component.current_health, 0.0), "terminal health remains zero")
	terminal_component.queue_free()


func _test_invalid_numeric_inputs_are_rejected() -> void:
	var component := _make_health(20.0, 10.0)
	var initial_health := component.current_health

	component.receive_damage(-1.0, DamageTypes.PHYSICAL)
	component.receive_damage(NAN, DamageTypes.PHYSICAL)
	component.receive_damage(INF, DamageTypes.PHYSICAL)
	component.receive_damage(1.0, &"unknown")
	component.heal(-1.0)
	component.heal(NAN)
	component.heal(INF)
	_expect(not component.set_damage_modifier(DamageTypes.FIRE, NAN), "reject NaN damage modifier")
	_expect(not component.set_damage_modifier(DamageTypes.FIRE, INF), "reject infinite damage modifier")
	var timing_effect := _make_effect(
		&"invalid_delta_guard",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		1.0,
		2.0
	)
	_expect(component.apply_effect(timing_effect), "apply effect before validating time deltas")
	component.advance_time(-1.0)
	component.advance_time(NAN)
	component.advance_time(INF)
	_expect(is_equal_approx(component.current_health, initial_health), "invalid time deltas do not advance effects")
	component.advance_time(1.0)
	_expect(is_equal_approx(component.current_health, initial_health - 1.0), "valid time still produces exactly the first effect tick")

	var invalid_effect := _make_effect(
		&"invalid_magnitude",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		1.0,
		2.0
	)
	invalid_effect.magnitude = NAN
	_expect(not component.apply_effect(invalid_effect), "reject effect with NaN magnitude")
	_expect(is_equal_approx(component.current_health, initial_health - 1.0), "invalid numeric inputs do not mutate health beyond the valid DOT tick")
	_expect(not component.is_dead, "invalid numeric inputs do not kill actor")
	component.queue_free()


func _test_effect_validation_and_cleanup() -> void:
	var component := _make_health(10.0, 5.0)
	var fractional := _make_effect(
		&"fractional",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		1.0,
		2.5
	)
	_expect(not fractional.is_valid(), "fractional DOT duration is invalid")
	_expect(not component.apply_effect(fractional), "fractional DOT is rejected")

	var dot := _make_effect(
		&"fatal_dot",
		StatusEffectData.EffectBehavior.DAMAGE_OVER_TIME,
		5.0,
		5.0
	)
	_expect(component.apply_effect(dot), "apply lethal DOT")
	component.advance_time(1.0)
	_expect(component.is_dead, "lethal DOT enters dead state")
	component.advance_time(10.0)
	_expect(is_equal_approx(component.current_health, 0.0), "death removes active effects")
	component.queue_free()
