# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node
class_name PointerTargetResolver

signal target_changed(target: PointerTarget)

@export_flags_3d_physics var collision_mask: int = 2

var current_target: PointerTarget


func resolve_target(camera: Camera3D, screen_position: Vector2) -> PointerTarget:
	if camera == null or not is_instance_valid(camera):
		_set_current_target(null)
		return null

	var ray_origin := camera.project_ray_origin(screen_position)
	var ray_direction := camera.project_ray_normal(screen_position)
	var query := PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_direction * camera.far,
		collision_mask
	)
	query.collide_with_areas = true
	query.collide_with_bodies = false

	var hit := get_viewport().get_world_3d().direct_space_state.intersect_ray(query)
	var resolved: PointerTarget
	if not hit.is_empty():
		var collider := hit.get("collider") as Node
		if collider is PointerTarget:
			resolved = collider as PointerTarget
	_set_current_target(resolved)
	return current_target


func _set_current_target(target: PointerTarget) -> void:
	if is_instance_valid(current_target) == is_instance_valid(target) and current_target == target:
		return
	current_target = target
	target_changed.emit(current_target)
