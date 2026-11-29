# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const BossHealthBarScene = preload("res://scenes/ui/boss_health_bar.tscn")
const HealthComponent = preload("res://scripts/combat/health_component.gd")
const DamageTypes = preload("res://scripts/combat/damage_types.gd")

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_layout()
	_test_encounter_visibility()
	_test_health_presentation()
	_test_independence_from_regular_enemy_preference()
	_test_boss_name_updates()

	if _failures == 0:
		print("Boss health bar tests passed.")
		quit(0)
	else:
		push_error("%d boss health bar test(s) failed." % _failures)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)


func _make_health(initial: float = 500.0) -> HealthComponent:
	var health := HealthComponent.new()
	_expect(health.initialize(500.0, initial), "boss health component initializes")
	root.add_child(health)
	return health


func _make_bar(health: HealthComponent) -> BossHealthBar:
	var bar := BossHealthBarScene.instantiate() as BossHealthBar
	bar.health_transition_duration = 0.0
	root.add_child(bar)
	bar.bind_health_component(health)
	return bar


func _test_layout() -> void:
	var bar := BossHealthBarScene.instantiate() as BossHealthBar
	_expect(is_equal_approx(bar.anchor_left, 0.5), "bar is anchored to horizontal center")
	_expect(is_equal_approx(bar.anchor_right, 0.5), "bar keeps both horizontal anchors centered")
	_expect(is_equal_approx(bar.offset_left, -320.0), "bar begins 320 px left of center")
	_expect(is_equal_approx(bar.offset_right, 320.0), "bar ends 320 px right of center")
	_expect(is_equal_approx(bar.offset_top, 36.0), "name label starts 36 px below viewport top")
	_expect(is_equal_approx(bar.offset_bottom, 80.0), "name plus bar total height is 44 px")
	bar.free()


func _test_encounter_visibility() -> void:
	var health := _make_health()
	var bar := _make_bar(health)

	_expect(not bar.visible, "bar starts hidden before encounter activation")
	bar.set_encounter_active(true)
	_expect(bar.visible, "bar appears when encounter becomes active")
	bar.set_encounter_active(false)
	_expect(not bar.visible, "bar hides when encounter ends")
	bar.set_encounter_active(true)
	_expect(bar.visible, "bar can be shown for a subsequent active encounter")
	bar.queue_free()
	health.queue_free()


func _test_health_presentation() -> void:
	var health := _make_health()
	var bar := _make_bar(health)
	bar.set_encounter_active(true)

	_expect(is_equal_approx(bar._health_fill.value, 1.0), "full health renders as a full bar")
	health.receive_damage(125.0, DamageTypes.PHYSICAL)
	_expect(
		is_equal_approx(bar._health_fill.value, 0.75),
		"health fill represents current health divided by maximum health"
	)
	_expect(bar.visible, "bar remains visible after boss takes damage")
	health.receive_damage(500.0, DamageTypes.PHYSICAL)
	_expect(not bar.visible, "bar hides when the boss dies")
	bar.queue_free()
	health.queue_free()


func _test_independence_from_regular_enemy_preference() -> void:
	var health := _make_health()
	var bar := _make_bar(health)
	bar.set_encounter_active(true)

	# The boss component has no dependency on GameSettings or the regular-bar preference.
	_expect(bar.visible, "active boss bar is visible without a regular enemy preference")
	bar.set_encounter_active(false)
	_expect(not bar.visible, "boss encounter state alone controls boss-bar visibility")
	bar.queue_free()
	health.queue_free()


func _test_boss_name_updates() -> void:
	var health := _make_health()
	var bar := _make_bar(health)
	bar.set_display_name("Ancient Warden")
	_expect(bar._name_label.text == "Ancient Warden", "boss bar displays its supplied name")
	_expect(bar._name_label.visible, "non-empty boss name label is visible")
	bar.set_display_name("Forest Colossus")
	_expect(bar._name_label.text == "Forest Colossus", "boss name changes update the existing label")
	bar.set_display_name("")
	_expect(not bar._name_label.visible, "empty boss names hide the label")
	bar.queue_free()
	health.queue_free()
