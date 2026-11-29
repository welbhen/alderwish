# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const EnemyHealthBarScene = preload("res://scenes/ui/enemy_health_bar.tscn")
const HealthComponent = preload("res://scripts/combat/health_component.gd")
const DamageTypes = preload("res://scripts/combat/damage_types.gd")

class TestSettings extends Node:
	signal enemy_health_bar_visibility_changed(enabled: bool)
	var show_enemy_health_bars: bool = true

	func set_visibility(enabled: bool) -> void:
		show_enemy_health_bars = enabled
		enemy_health_bar_visibility_changed.emit(enabled)


var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_damage_visibility_lifecycle()
	_test_setting_visibility_and_reenable()
	_test_health_component_rebinding()
	_test_display_name_updates()

	if _failures == 0:
		print("Enemy health bar tests passed.")
		quit(0)
	else:
		push_error("%d enemy health bar test(s) failed." % _failures)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)


func _make_health(initial: float = 100.0) -> HealthComponent:
	var health := HealthComponent.new()
	_expect(health.initialize(100.0, initial), "test health component initializes")
	root.add_child(health)
	return health


func _make_bar(health: HealthComponent, settings: TestSettings) -> EnemyHealthBar:
	var bar := EnemyHealthBarScene.instantiate() as EnemyHealthBar
	bar.health_transition_duration = 0.0
	bar.bind_settings_source(settings)
	root.add_child(bar)
	bar.bind_health_component(health)
	return bar


func _test_damage_visibility_lifecycle() -> void:
	var settings := TestSettings.new()
	root.add_child(settings)
	var health := _make_health()
	var bar := _make_bar(health, settings)

	_expect(not bar.visible, "bar starts hidden before first damage")
	health.heal(10.0)
	_expect(not bar.visible, "healing does not reveal the bar")
	health.receive_damage(20.0, DamageTypes.PHYSICAL)
	_expect(bar.visible, "first damage reveals the bar")
	health.receive_damage(10.0, DamageTypes.PHYSICAL)
	_expect(bar.visible, "bar remains visible after subsequent damage")
	health.heal(5.0)
	_expect(bar.visible, "bar remains visible after healing")
	health.receive_damage(100.0, DamageTypes.PHYSICAL)
	_expect(not bar.visible, "death hides the bar")
	bar.queue_free()
	health.queue_free()
	settings.queue_free()


func _test_setting_visibility_and_reenable() -> void:
	var settings := TestSettings.new()
	root.add_child(settings)
	var health := _make_health()
	var bar := _make_bar(health, settings)

	health.receive_damage(10.0, DamageTypes.PHYSICAL)
	_expect(bar.visible, "bar becomes visible after damage when preference is enabled")
	settings.set_visibility(false)
	_expect(not bar.visible, "disabling preference hides an already revealed bar")
	health.receive_damage(10.0, DamageTypes.PHYSICAL)
	_expect(not bar.visible, "disabled preference keeps bar hidden after more damage")
	settings.set_visibility(true)
	_expect(bar.visible, "reenabling preference restores a previously revealed bar")
	bar.queue_free()
	health.queue_free()
	settings.queue_free()


func _test_health_component_rebinding() -> void:
	var settings := TestSettings.new()
	root.add_child(settings)
	var first_health := _make_health()
	var second_health := _make_health()
	var bar := _make_bar(first_health, settings)

	first_health.receive_damage(10.0, DamageTypes.PHYSICAL)
	_expect(bar.visible, "first bound component reveals bar after damage")
	bar.bind_health_component(second_health)
	_expect(not bar.visible, "rebinding resets the damage-revealed lifecycle")
	first_health.receive_damage(10.0, DamageTypes.PHYSICAL)
	_expect(not bar.visible, "previous component signals are disconnected")
	second_health.receive_damage(10.0, DamageTypes.PHYSICAL)
	_expect(bar.visible, "new component drives bar visibility")
	bar.queue_free()
	first_health.queue_free()
	second_health.queue_free()
	settings.queue_free()


func _test_display_name_updates() -> void:
	var settings := TestSettings.new()
	root.add_child(settings)
	var health := _make_health()
	var bar := _make_bar(health, settings)
	bar.bind_enemy(health, "Forest Guardian")
	_expect(bar._name_label.text == "Forest Guardian", "regular enemy bar displays the bound actor name")
	_expect(bar._name_label.visible, "non-empty enemy name label is visible")
	bar.set_display_name("Ancient Stag")
	_expect(bar._name_label.text == "Ancient Stag", "name changes update the existing label")
	bar.set_display_name("")
	_expect(not bar._name_label.visible, "empty names hide the label without allocating another control")
	bar.queue_free()
	health.queue_free()
	settings.queue_free()
