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
	_test_legacy_preference_migration()
	_test_invalid_stored_value_uses_default()
	_test_developer_mode_persistence()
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
		settings.show_enemy_health_bars,
		"enemy health bars default to enabled"
	)

	var changed_events: Array[bool] = []
	settings.enemy_health_bar_visibility_changed.connect(
		func(enabled: bool) -> void:
			changed_events.append(enabled)
	)

	_expect(
		settings.set_show_enemy_health_bars(false),
		"valid preference change persists"
	)
	_expect(
		not settings.show_enemy_health_bars,
		"preference getter returns updated value"
	)
	_expect(
		changed_events.size() == 1 and not changed_events[0],
		"preference change emits one typed signal"
	)

	_expect(
		settings.set_show_enemy_health_bars(false),
		"setting the current value succeeds"
	)
	_expect(
		changed_events.size() == 1,
		"setting the current value does not emit a duplicate signal"
	)
	settings.free()

	var reloaded_settings: Variant = _make_settings()
	_expect(
		not reloaded_settings.show_enemy_health_bars,
		"preference is restored from disk on startup"
	)
	reloaded_settings.free()


func _test_legacy_preference_migration() -> void:
	var config := ConfigFile.new()
	config.set_value("ui", "show_creature_health_bars", false)
	_expect(
		config.save(TEST_CONFIG_PATH) == OK,
		"test can write a legacy preference fixture"
	)

	var settings: Variant = _make_settings()
	_expect(
		not settings.show_enemy_health_bars,
		"legacy preference value is preserved during migration"
	)
	settings.free()

	var migrated_config := ConfigFile.new()
	_expect(
		migrated_config.load(TEST_CONFIG_PATH) == OK,
		"migrated settings file can be loaded"
	)
	_expect(
		migrated_config.has_section_key("ui", "show_enemy_health_bars"),
		"migration writes the new preference key"
	)
	_expect(
		not migrated_config.get_value("ui", "show_enemy_health_bars", true),
		"migration preserves the legacy boolean value"
	)
	_expect(
		not migrated_config.has_section_key("ui", "show_creature_health_bars"),
		"migration removes the legacy preference key"
	)


func _test_invalid_stored_value_uses_default() -> void:
	# Keep this malformed preference in the shared fixture: later tests verify
	# that one invalid setting does not prevent unrelated preferences loading.
	var config := ConfigFile.new()
	config.set_value("ui", "show_enemy_health_bars", "true")
	_expect(
		config.save(TEST_CONFIG_PATH) == OK,
		"test can write an invalid preference fixture"
	)

	var settings: Variant = _make_settings()
	_expect(
		settings.show_enemy_health_bars,
		"invalid stored type falls back to the enabled default"
	)
	settings.free()


func _test_developer_mode_persistence() -> void:
	var settings: Variant = _make_settings()
	_expect(settings.developer_console_enabled, "developer console is enabled by default for development")
	_expect(not settings.achievements_allowed, "achievements are suppressed while developer mode is enabled")
	var changes: Array[bool] = []
	settings.developer_console_enabled_changed.connect(
		func(enabled: bool) -> void:
			changes.append(enabled)
	)
	_expect(settings.set_developer_console_enabled(false), "developer mode can be disabled and persisted")
	_expect(settings.achievements_allowed, "achievements are allowed when developer mode is disabled")
	_expect(changes.size() == 1 and not changes[0], "developer mode change emits one signal")
	settings.free()

	var reloaded: Variant = _make_settings()
	_expect(not reloaded.developer_console_enabled, "developer mode preference survives reload")
	_expect(reloaded.achievements_allowed, "achievement eligibility follows persisted developer mode")
	_expect(reloaded.set_developer_console_enabled(true), "developer mode can be re-enabled")
	reloaded.free()


func _remove_test_config() -> void:
	var absolute_path := ProjectSettings.globalize_path(TEST_CONFIG_PATH)
	if FileAccess.file_exists(absolute_path):
		DirAccess.remove_absolute(absolute_path)
