# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node

@export var boss_health_path: NodePath
@export var boss_health_bar_path: NodePath
@export var boss_display_name: String = ""

var _boss_health: HealthComponent
var _boss_health_bar: BossHealthBar


func _ready() -> void:
	_boss_health_bar = get_node_or_null(boss_health_bar_path) as BossHealthBar
	var configured_health := get_node_or_null(boss_health_path) as HealthComponent
	if is_instance_valid(configured_health):
		begin_encounter(configured_health, boss_display_name)
	elif not is_instance_valid(_boss_health_bar):
		push_warning("Boss encounter UI could not find its configured BossHealthBar.")


## Called by the encounter owner when a boss encounter becomes active.
func begin_encounter(health_component: HealthComponent, display_name: String = "") -> void:
	if not is_instance_valid(_boss_health_bar):
		push_warning("Boss encounter UI cannot begin without a configured BossHealthBar.")
		return
	if not is_instance_valid(health_component):
		push_warning("Boss encounter UI cannot begin without a valid HealthComponent.")
		return

	_disconnect_boss_health()
	_boss_health = health_component
	_boss_health_bar.set_display_name(display_name)
	_boss_health_bar.bind_health_component(_boss_health)
	_boss_health.died.connect(_on_boss_defeated)
	_boss_health_bar.set_encounter_active(true)


## Called by the encounter owner when the encounter ends for any reason.
func end_encounter() -> void:
	if is_instance_valid(_boss_health_bar):
		_boss_health_bar.set_encounter_active(false)
	_disconnect_boss_health()


func _disconnect_boss_health() -> void:
	if is_instance_valid(_boss_health):
		var callback := Callable(self, "_on_boss_defeated")
		if _boss_health.died.is_connected(callback):
			_boss_health.died.disconnect(callback)
	_boss_health = null


func _on_boss_defeated() -> void:
	end_encounter()
