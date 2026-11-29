# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node

@export var regular_enemy_health_path: NodePath
@export var boss_enemy_health_path: NodePath

@onready var _regular_health: HealthComponent = get_node_or_null(regular_enemy_health_path) as HealthComponent
@onready var _boss_health: HealthComponent = get_node_or_null(boss_enemy_health_path) as HealthComponent


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	match key_event.keycode:
		KEY_1:
			_damage(_regular_health, 15.0)
		KEY_2:
			_damage(_boss_health, 50.0)
		KEY_3:
			_heal(_regular_health, 10.0)
			_heal(_boss_health, 25.0)


func _damage(health: HealthComponent, amount: float) -> void:
	if is_instance_valid(health):
		health.receive_damage(amount, &"physical")


func _heal(health: HealthComponent, amount: float) -> void:
	if is_instance_valid(health):
		health.heal(amount)
