# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends CharacterBody3D
class_name PlayerController

@export_range(0.1, 20.0, 0.1) var move_speed: float = 5.0
@export_range(0.0, 30.0, 0.1) var acceleration: float = 18.0
@export_range(0.0, 30.0, 0.1) var deceleration: float = 22.0


func _physics_process(delta: float) -> void:
	var input_vector := Vector2.ZERO if _is_text_input_focused() else Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var movement_direction := _get_camera_relative_direction(input_vector)
	var target_velocity := movement_direction * move_speed
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)
	var rate := acceleration if not movement_direction.is_zero_approx() else deceleration

	horizontal_velocity = horizontal_velocity.move_toward(target_velocity, rate * delta)
	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z
	move_and_slide()


func _is_text_input_focused() -> bool:
	var focus_owner := get_viewport().gui_get_focus_owner()
	return focus_owner is LineEdit or focus_owner is TextEdit


func _get_camera_relative_direction(input_vector: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return _calculate_camera_relative_direction(input_vector, Basis.IDENTITY)
	return _calculate_camera_relative_direction(input_vector, camera.global_transform.basis)


static func _calculate_camera_relative_direction(input_vector: Vector2, camera_basis: Basis) -> Vector3:
	if input_vector.is_zero_approx():
		return Vector3.ZERO

	var camera_right := camera_basis.x
	var camera_forward := -camera_basis.z
	camera_right.y = 0.0
	camera_forward.y = 0.0
	if camera_right.is_zero_approx() or camera_forward.is_zero_approx():
		return Vector3(input_vector.x, 0.0, input_vector.y).normalized()

	camera_right = camera_right.normalized()
	camera_forward = camera_forward.normalized()
	return (camera_right * input_vector.x + camera_forward * -input_vector.y).normalized()
