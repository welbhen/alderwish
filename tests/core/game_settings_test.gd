# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const GameSettingsScript = preload("res://scripts/core/game_settings.gd")

const TEST_CONFIG_PATH: String = "user://game_settings_test.cfg"

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_remove_test_config()
	_test_default_and_persistence()
	_test_invalid_stored_value_uses_default()
	_remove_test_config()

	if _failures == 0:
		print("Game settings tests passed.")
		quit(0)
	else:
		push_error("%d game settings test(s) failed." % _failures)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)


func _make_settings() -> Variant:
	var settings: Variant = GameSettingsScript.new()
	settings._config_file_path = TEST_CONFIG_PATH
	root.add_child(settings)
	return settings


func _test_default_and_persistence() -> void:
	var settings: Variant = _make_settings()
	_expect(
		not settings.show_creature_health_bars,
		"creature health bars default to disabled"
	)

	var changed_events: Array[bool] = []
	settings.creature_health_bar_visibility_changed.connect(
		func(enabled: bool) -> void:
			changed_events.append(enabled)
	)

	_expect(
		settings.set_show_creature_health_bars(true),
		"valid preference change persists"
	)
	_expect(
		settings.show_creature_health_bars,
		"preference getter returns updated value"
	)
	_expect(
		changed_events.size() == 1 and changed_events[0],
		"preference change emits one typed signal"
	)

	_expect(
		settings.set_show_creature_health_bars(true),
		"setting the current value succeeds"
	)
	_expect(
		changed_events.size() == 1,
		"setting the current value does not emit a duplicate signal"
	)
	settings.free()

	var reloaded_settings: Variant = _make_settings()
	_expect(
		reloaded_settings.show_creature_health_bars,
		"preference is restored from disk on startup"
	)
	reloaded_settings.free()


func _test_invalid_stored_value_uses_default() -> void:
	var config := ConfigFile.new()
	config.set_value("ui", "show_creature_health_bars", "true")
	_expect(
		config.save(TEST_CONFIG_PATH) == OK,
		"test can write an invalid preference fixture"
	)

	var settings: Variant = _make_settings()
	_expect(
		not settings.show_creature_health_bars,
		"invalid stored type falls back to the safe default"
	)
	settings.free()


func _remove_test_config() -> void:
	var absolute_path := ProjectSettings.globalize_path(TEST_CONFIG_PATH)
	if FileAccess.file_exists(absolute_path):
		DirAccess.remove_absolute(absolute_path)
