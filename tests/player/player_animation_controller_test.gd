# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const AnimationController = preload("res://scripts/player/player_animation_controller.gd")
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	root.add_child(player)
	var visual_root := Node3D.new()
	visual_root.name = "VisualRoot"
	player.add_child(visual_root)
	var controller := Node.new()
	controller.name = "PlayerAnimationController"
	controller.set_script(AnimationController)
	player.add_child(controller)
	await process_frame

	var states: Array[int] = []
	controller.locomotion_state_changed.connect(func(state: int) -> void: states.append(state))
	player.velocity = Vector3.ZERO
	controller.update_animation_parameters()
	_expect(controller.locomotion_state == AnimationController.LocomotionState.IDLE, "stationary actor is idle")

	player.velocity = Vector3(3.0, 0.0, 0.0)
	controller.update_animation_parameters()
	_expect(controller.locomotion_state == AnimationController.LocomotionState.WALK, "normal movement maps to walk")
	_expect(is_equal_approx(controller.locomotion_speed, 3.0), "horizontal speed is exposed")
	_expect(is_equal_approx(controller.normalized_speed, 0.6), "normalized speed uses configured reference")
	_expect(controller.local_movement_direction.is_equal_approx(Vector3.RIGHT), "direction is relative to visual orientation")

	player.velocity = Vector3(6.0, 0.0, 0.0)
	controller.update_animation_parameters()
	_expect(controller.locomotion_state == AnimationController.LocomotionState.RUN, "higher speed maps to run state")
	_expect(states.size() == 2, "state signal fires only on state transitions")

	controller.queue_free()
	player.queue_free()
	if _failures == 0:
		print("Player animation controller tests passed.")
		quit(0)
	else:
		push_error("%d player animation controller test(s) failed." % _failures)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)
