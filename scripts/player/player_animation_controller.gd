# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node
class_name PlayerAnimationController

enum LocomotionState { IDLE, WALK, RUN }

signal parameters_changed(speed: float, normalized_speed: float, local_direction: Vector3, is_grounded: bool, locomotion_state: LocomotionState)
signal locomotion_state_changed(state: LocomotionState)

@export var player_path: NodePath = NodePath("..")
@export var visual_root_path: NodePath = NodePath("../VisualRoot")
@export_range(0.1, 20.0, 0.1) var walk_speed_reference: float = 5.0
@export_range(0.1, 30.0, 0.1) var run_speed_threshold: float = 6.0
@export_range(0.0, 1.0, 0.01) var idle_speed_threshold: float = 0.05

var locomotion_speed: float = 0.0
var normalized_speed: float = 0.0
var local_movement_direction: Vector3 = Vector3.ZERO
var is_grounded: bool = false
var locomotion_state: LocomotionState = LocomotionState.IDLE

var _player: CharacterBody3D
var _visual_root: Node3D


func _ready() -> void:
	_player = get_node_or_null(player_path) as CharacterBody3D
	_visual_root = get_node_or_null(visual_root_path) as Node3D
	if _player == null:
		push_warning("PlayerAnimationController requires a CharacterBody3D at player_path.")
	if _visual_root == null:
		push_warning("PlayerAnimationController could not resolve visual_root_path.")


func _physics_process(_delta: float) -> void:
	update_animation_parameters()


func update_animation_parameters() -> void:
	if _player == null:
		return

	var horizontal_velocity := Vector3(_player.velocity.x, 0.0, _player.velocity.z)
	locomotion_speed = horizontal_velocity.length()
	is_grounded = _player.is_on_floor()

	if locomotion_speed > idle_speed_threshold:
		if _visual_root != null:
			local_movement_direction = _visual_root.global_basis.inverse() * horizontal_velocity.normalized()
		else:
			local_movement_direction = horizontal_velocity.normalized()
		local_movement_direction.y = 0.0
		local_movement_direction = local_movement_direction.normalized()
	else:
		local_movement_direction = Vector3.ZERO

	normalized_speed = clampf(locomotion_speed / maxf(walk_speed_reference, 0.001), 0.0, 1.0)
	var next_state := LocomotionState.IDLE
	if locomotion_speed > idle_speed_threshold:
		next_state = LocomotionState.RUN if locomotion_speed >= run_speed_threshold else LocomotionState.WALK
	if next_state != locomotion_state:
		locomotion_state = next_state
		locomotion_state_changed.emit(locomotion_state)

	parameters_changed.emit(locomotion_speed, normalized_speed, local_movement_direction, is_grounded, locomotion_state)
