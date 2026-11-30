# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const CameraController = preload("res://scripts/world/isometric_camera_controller.gd")
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var scene_root := Node3D.new()
	root.add_child(scene_root)
	var target := Node3D.new()
	target.name = "Player"
	scene_root.add_child(target)
	var rig = Node3D.new()
	rig.name = "CameraRig"
	rig.set_script(CameraController)
	rig.set("target_path", NodePath("../Player"))
	scene_root.add_child(rig)
	var camera := Camera3D.new()
	camera.name = "Camera3D"
	rig.add_child(camera)
	await process_frame

	_expect(camera.projection == Camera3D.PROJECTION_ORTHOGONAL, "camera remains orthographic")
	_expect(camera.position.is_equal_approx(Vector3(8.0, 8.0, 8.0)), "camera retains its isometric offset")

	var initial_yaw: float = rig.rotation.y
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_MIDDLE
	press.pressed = true
	rig._unhandled_input(press)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(100.0, 0.0)
	rig._unhandled_input(motion)
	_expect(rig.rotation.y < initial_yaw, "middle-mouse drag rotates camera horizontally")
	var released_yaw: float = rig.rotation.y
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_MIDDLE
	release.pressed = false
	rig._unhandled_input(release)
	rig._unhandled_input(motion)
	_expect(is_equal_approx(rig.rotation.y, released_yaw), "camera stops rotating after button release")

	rig.queue_free()
	scene_root.queue_free()
	if _failures == 0:
		print("Isometric camera controller tests passed.")
		quit(0)
	else:
		push_error("%d isometric camera controller test(s) failed." % _failures)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)
