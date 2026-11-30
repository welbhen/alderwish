# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Area3D
class_name PointerTarget

enum TargetType { ENEMY, INTERACTABLE, NPC, ITEM }

@export var target_type: TargetType = TargetType.ENEMY
@export var action_available: bool = true
@export var in_action_range: bool = true

signal availability_changed(action_is_available: bool, target_is_in_range: bool)


func set_action_state(available: bool, in_range: bool) -> void:
	if action_available == available and in_action_range == in_range:
		return
	action_available = available
	in_action_range = in_range
	availability_changed.emit(action_available, in_action_range)


func get_target_owner() -> Node:
	return get_parent()
