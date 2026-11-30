# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const PlayerController = preload("res://scripts/player/player_controller.gd")
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_expect(
		PlayerController._calculate_camera_relative_direction(Vector2.ZERO, Basis.IDENTITY).is_zero_approx(),
		"zero input produces no movement"
	)
	var forward := PlayerController._calculate_camera_relative_direction(Vector2(0.0, -1.0), Basis.IDENTITY)
	_expect(forward.is_equal_approx(Vector3(0.0, 0.0, -1.0)), "forward input follows camera forward")
	var diagonal := PlayerController._calculate_camera_relative_direction(Vector2(1.0, -1.0), Basis.IDENTITY)
	_expect(is_equal_approx(diagonal.length(), 1.0), "diagonal movement is normalized")
	var rotated_basis := Basis(Vector3.UP, PI / 2.0)
	var rotated_forward := PlayerController._calculate_camera_relative_direction(Vector2(0.0, -1.0), rotated_basis)
	_expect(rotated_forward.is_equal_approx(Vector3.RIGHT), "forward follows horizontal camera rotation")

	if _failures == 0:
		print("Player movement tests passed.")
		quit(0)
	else:
		push_error("%d player movement test(s) failed." % _failures)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)
