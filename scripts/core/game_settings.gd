# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node

## Emitted after a preference has been successfully persisted and changed.
signal creature_health_bar_visibility_changed(enabled: bool)

const CONFIG_SECTION: String = "ui"
const CREATURE_HEALTH_BAR_KEY: String = "show_creature_health_bars"
const DEFAULT_SHOW_CREATURE_HEALTH_BARS: bool = false

var _show_creature_health_bars: bool = DEFAULT_SHOW_CREATURE_HEALTH_BARS
var _config_file_path: String = "user://settings.cfg"


## Read-only preference value. Use set_show_creature_health_bars() to change it.
var show_creature_health_bars: bool:
	get:
		return _show_creature_health_bars


func _ready() -> void:
	_load_settings()


## Updates the preference and persists it. Returns false if saving fails.
func set_show_creature_health_bars(enabled: bool) -> bool:
	if _show_creature_health_bars == enabled:
		return true

	var previous_value := _show_creature_health_bars
	_show_creature_health_bars = enabled

	var config := ConfigFile.new()
	var load_error := config.load(_config_file_path)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		_show_creature_health_bars = previous_value
		push_warning("GameSettings could not read the settings file before saving.")
		return false

	config.set_value(CONFIG_SECTION, CREATURE_HEALTH_BAR_KEY, enabled)
	var save_error := config.save(_config_file_path)
	if save_error != OK:
		_show_creature_health_bars = previous_value
		push_warning("GameSettings could not persist the creature health-bar preference.")
		return false

	creature_health_bar_visibility_changed.emit(enabled)
	return true


func _load_settings() -> void:
	var config := ConfigFile.new()
	var load_error := config.load(_config_file_path)

	if load_error == ERR_FILE_NOT_FOUND:
		return
	if load_error != OK:
		push_warning("GameSettings could not load the settings file; defaults will be used.")
		return

	if not config.has_section_key(CONFIG_SECTION, CREATURE_HEALTH_BAR_KEY):
		return

	var stored_value: Variant = config.get_value(
		CONFIG_SECTION,
		CREATURE_HEALTH_BAR_KEY
	)
	if typeof(stored_value) != TYPE_BOOL:
		push_warning("GameSettings found an invalid creature health-bar preference; default will be used.")
		return

	_show_creature_health_bars = stored_value
