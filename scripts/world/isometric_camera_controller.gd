# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node3D
class_name IsometricCameraController

@export var target_path: NodePath
@export var follow_offset := Vector3(8.0, 8.0, 8.0)
@export_range(0.1, 30.0, 0.1) var follow_smoothing: float = 10.0
@export_range(5.0, 30.0, 0.5) var orthographic_size: float = 12.0

@onready var camera: Camera3D = $Camera3D
var _target: Node3D

func _ready() -> void:
    _target = get_node_or_null(target_path) as Node3D
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = orthographic_size
    if _target != null:
        global_position = _target.global_position + follow_offset
        camera.look_at(_target.global_position, Vector3.UP)

func _process(delta: float) -> void:
    if _target == null:
        return

    var desired_position := _target.global_position + follow_offset
    var weight := 1.0 - exp(-follow_smoothing * delta)
    global_position = global_position.lerp(desired_position, weight)
    camera.look_at(_target.global_position, Vector3.UP)
