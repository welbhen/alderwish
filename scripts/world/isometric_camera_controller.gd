# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node3D
class_name IsometricCameraController

@export var target_path: NodePath
@export var camera_path: NodePath = NodePath("Camera3D")
@export var follow_offset := Vector3(8.0, 8.0, 8.0)
@export_range(0.1, 30.0, 0.1) var follow_smoothing: float = 10.0
@export_range(5.0, 30.0, 0.5) var orthographic_size: float = 12.0
@export_range(0.0005, 0.03, 0.0005) var rotation_radians_per_pixel: float = 0.005

var _target: Node3D
var _camera: Camera3D
var _is_rotating: bool = false


func _ready() -> void:
	_target = get_node_or_null(target_path) as Node3D
	_camera = get_node_or_null(camera_path) as Camera3D
	if _camera == null:
		push_error("IsometricCameraController requires a Camera3D at camera_path.")
		set_process(false)
		set_process_unhandled_input(false)
		return
	if _target == null:
		push_warning("IsometricCameraController could not resolve target_path.")
		set_process(false)
		set_process_unhandled_input(false)
		return

	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = orthographic_size
	_camera.position = follow_offset
	_camera.look_at(Vector3.ZERO, Vector3.UP)
	global_position = _target.global_position


func _process(delta: float) -> void:
	if _target == null:
		return
	var weight := 1.0 - exp(-follow_smoothing * delta)
	global_position = global_position.lerp(_target.global_position, weight)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_MIDDLE:
			_is_rotating = mouse_button.pressed
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and _is_rotating:
		var mouse_motion := event as InputEventMouseMotion
		apply_horizontal_drag(mouse_motion.relative.x)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_is_rotating = false


func apply_horizontal_drag(relative_x: float) -> void:
	if not is_finite(relative_x):
		return
	rotation.y -= relative_x * rotation_radians_per_pixel
