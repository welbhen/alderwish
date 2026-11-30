# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const PointerTargetScript = preload("res://scripts/player/pointer_target.gd")
const InteractionControllerScript = preload("res://scripts/player/player_interaction_controller.gd")
const ResolverScript = preload("res://scripts/player/pointer_target_resolver.gd")

var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_target_availability()
	_test_action_dispatch_contract()
	if _failures.is_empty():
		print("PASS: pointer interaction tests")
		quit(0)
	else:
		for failure in _failures:
			push_error(failure)
		quit(1)


func _test_target_availability() -> void:
	var target := Area3D.new()
	target.set_script(PointerTargetScript)
	root.add_child(target)
	target.set_action_state(false, false)
	_assert(not target.action_available, "target unavailable state is retained")
	_assert(not target.in_action_range, "out-of-range state is retained")
	target.queue_free()


func _test_action_dispatch_contract() -> void:
	var controller := Node.new()
	controller.set_script(InteractionControllerScript)
	root.add_child(controller)
	var target := Area3D.new()
	target.set_script(PointerTargetScript)
	target.target_type = PointerTargetScript.TargetType.ENEMY
	controller.add_child(target)
	var owner := Node3D.new()
	target.add_child(owner)

	var attacks: Array[Node] = []
	controller.attack_requested.connect(func(actor: Node) -> void: attacks.append(actor))
	controller._resolver = _FakeResolver.new(target)
	controller._request_primary_action()
	_assert(attacks.size() == 1 and attacks[0] == owner, "enemy request emits attack request")

	target.set_action_state(true, false)
	controller._request_primary_action()
	_assert(attacks.size() == 2, "out-of-range target request is delegated for authoritative validation")

	target.set_action_state(false, true)
	controller._request_primary_action()
	_assert(attacks.size() == 2, "unavailable target does not dispatch attack")
	controller.queue_free()


class _FakeResolver:
	extends RefCounted
	var current_target: PointerTarget
	func _init(target: PointerTarget) -> void:
		current_target = target


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("FAIL: " + message)
