# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node3D
class_name PlayerAimController

@export_range(1.0, 30.0, 0.5) var rotation_response: float = 14.0

func _process(_delta: float) -> void:
    var camera := get_viewport().get_camera_3d()
    if camera == null:
        return

    var mouse_position := get_viewport().get_mouse_position()
    var ray_origin := camera.project_ray_origin(mouse_position)
    var ray_direction := camera.project_ray_normal(mouse_position)
    var ground_height := get_parent().global_position.y
    var ground_plane := Plane(Vector3.UP, ground_height)
    var intersection = ground_plane.intersects_ray(ray_origin, ray_direction)

    if intersection == null:
        return

    var aim_direction: Vector3 = intersection - global_position
    aim_direction.y = 0.0
    if aim_direction.is_zero_approx():
        return

    var target_yaw := atan2(aim_direction.x, aim_direction.z)
    var weight := 1.0 - exp(-rotation_response * get_process_delta_time())
    rotation.y = lerp_angle(rotation.y, target_yaw, weight)
