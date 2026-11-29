# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node

@export var boss_health_path: NodePath
@export var boss_health_bar_path: NodePath

var _boss_health: HealthComponent
var _boss_health_bar: BossHealthBar


func _ready() -> void:
	_boss_health = get_node_or_null(boss_health_path) as HealthComponent
	_boss_health_bar = get_node_or_null(boss_health_bar_path) as BossHealthBar

	if not is_instance_valid(_boss_health):
		push_warning("Boss encounter UI could not find its configured HealthComponent.")
		return
	if not is_instance_valid(_boss_health_bar):
		push_warning("Boss encounter UI could not find its configured BossHealthBar.")
		return

	_boss_health_bar.bind_health_component(_boss_health)
	_boss_health_bar.set_encounter_active(true)
	_boss_health.died.connect(_on_boss_defeated)


## Called by the encounter owner when the encounter ends for any reason.
func end_encounter() -> void:
	if is_instance_valid(_boss_health_bar):
		_boss_health_bar.set_encounter_active(false)


func _on_boss_defeated() -> void:
	end_encounter()
