# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node

## Emitted after a preference has been successfully persisted and changed.
signal enemy_health_bar_visibility_changed(enabled: bool)
signal developer_console_enabled_changed(enabled: bool)

const CONFIG_SECTION: String = "ui"
const ENEMY_HEALTH_BAR_KEY: String = "show_enemy_health_bars"
const LEGACY_CREATURE_HEALTH_BAR_KEY: String = "show_creature_health_bars"
const DEFAULT_SHOW_ENEMY_HEALTH_BARS: bool = true
const DEVELOPER_SECTION: String = "developer"
const DEVELOPER_CONSOLE_KEY: String = "developer_console_enabled"
const DEFAULT_DEVELOPER_CONSOLE_ENABLED: bool = true

var _show_enemy_health_bars: bool = DEFAULT_SHOW_ENEMY_HEALTH_BARS
var _developer_console_enabled: bool = DEFAULT_DEVELOPER_CONSOLE_ENABLED
var _config_file_path: String = "user://settings.cfg"


## Read-only preference value. Use set_show_enemy_health_bars() to change it.
var show_enemy_health_bars: bool:
	get:
		return _show_enemy_health_bars

## Developer mode suppresses achievement awards while enabled.
var developer_console_enabled: bool:
	get:
		return _developer_console_enabled

var achievements_allowed: bool:
	get:
		return not _developer_console_enabled


func _ready() -> void:
	_load_settings()


## Updates the preference and persists it. Returns false if saving fails.
func set_show_enemy_health_bars(enabled: bool) -> bool:
	if _show_enemy_health_bars == enabled:
		return true

	var previous_value := _show_enemy_health_bars
	_show_enemy_health_bars = enabled

	var config := ConfigFile.new()
	var load_error := config.load(_config_file_path)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		_show_enemy_health_bars = previous_value
		push_warning("GameSettings could not read the settings file before saving.")
		return false

	config.set_value(CONFIG_SECTION, ENEMY_HEALTH_BAR_KEY, enabled)
	var save_error := config.save(_config_file_path)
	if save_error != OK:
		_show_enemy_health_bars = previous_value
		push_warning("GameSettings could not persist the enemy health-bar preference.")
		return false

	enemy_health_bar_visibility_changed.emit(enabled)
	return true



## Enables/disables developer mode and persists the preference.
func set_developer_console_enabled(enabled: bool) -> bool:
	if _developer_console_enabled == enabled:
		return true
	var previous_value := _developer_console_enabled
	_developer_console_enabled = enabled
	var config := ConfigFile.new()
	var load_error := config.load(_config_file_path)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		_developer_console_enabled = previous_value
		push_warning("GameSettings could not read settings before saving developer mode.")
		return false
	config.set_value(DEVELOPER_SECTION, DEVELOPER_CONSOLE_KEY, enabled)
	var save_error := config.save(_config_file_path)
	if save_error != OK:
		_developer_console_enabled = previous_value
		push_warning("GameSettings could not persist developer mode.")
		return false
	developer_console_enabled_changed.emit(enabled)
	return true


func _load_settings() -> void:
	var config := ConfigFile.new()
	var load_error := config.load(_config_file_path)

	if load_error == ERR_FILE_NOT_FOUND:
		return
	if load_error != OK:
		push_warning("GameSettings could not load the settings file; defaults will be used.")
		return

	if config.has_section_key(CONFIG_SECTION, ENEMY_HEALTH_BAR_KEY):
		var stored_value: Variant = config.get_value(
			CONFIG_SECTION,
			ENEMY_HEALTH_BAR_KEY
		)
		if typeof(stored_value) != TYPE_BOOL:
			push_warning("GameSettings found an invalid enemy health-bar preference; default will be used.")
			return

		_show_enemy_health_bars = stored_value
	else:
		_migrate_legacy_preference(config)

	if config.has_section_key(DEVELOPER_SECTION, DEVELOPER_CONSOLE_KEY):
		var developer_value: Variant = config.get_value(DEVELOPER_SECTION, DEVELOPER_CONSOLE_KEY)
		if typeof(developer_value) == TYPE_BOOL:
			_developer_console_enabled = developer_value
		else:
			push_warning("GameSettings found an invalid developer-mode preference; default will be used.")


func _migrate_legacy_preference(config: ConfigFile) -> void:
	if not config.has_section_key(CONFIG_SECTION, LEGACY_CREATURE_HEALTH_BAR_KEY):
		return

	var legacy_value: Variant = config.get_value(
		CONFIG_SECTION,
		LEGACY_CREATURE_HEALTH_BAR_KEY
	)
	if typeof(legacy_value) != TYPE_BOOL:
		push_warning("GameSettings found an invalid legacy creature health-bar preference; default will be used.")
		return

	_show_enemy_health_bars = legacy_value
	config.set_value(CONFIG_SECTION, ENEMY_HEALTH_BAR_KEY, _show_enemy_health_bars)
	config.erase_section_key(CONFIG_SECTION, LEGACY_CREATURE_HEALTH_BAR_KEY)

	var save_error := config.save(_config_file_path)
	if save_error != OK:
		# Keep the migrated value for this session; the legacy key remains on disk
		# and will be retried the next time settings are loaded.
		push_warning("GameSettings could not persist the enemy health-bar preference migration.")
