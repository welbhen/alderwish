# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const ForestGroundScene = preload("res://scenes/world/forest/forest_ground.tscn")

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var ground := ForestGroundScene.instantiate() as Node3D
	root.add_child(ground)
	await process_frame

	var terrain := ground.get_node("Terrain") as StaticBody3D
	var terrain_mesh := terrain.get_node("TerrainMesh") as MeshInstance3D
	var terrain_collision := terrain.get_node("TerrainCollision") as CollisionShape3D
	var generated_mesh := terrain_mesh.mesh as ArrayMesh
	_expect(generated_mesh != null, "terrain mesh is generated during scene initialization")
	if generated_mesh != null:
		var bounds := generated_mesh.get_aabb()
		_expect(is_equal_approx(bounds.size.x, 30.0), "terrain width is 30 meters")
		_expect(is_equal_approx(bounds.size.z, 30.0), "terrain depth is 30 meters")
		_expect(bounds.size.y <= 0.25, "terrain undulation remains subtle")
		_expect(generated_mesh.get_faces().size() > 0, "terrain mesh contains collision faces")

	var collision := terrain_collision.shape as ConcavePolygonShape3D
	_expect(collision != null, "terrain collision uses the generated terrain surface")
	if collision != null:
		_expect(collision.get_faces().size() > 0, "terrain collision contains generated faces")

	var trees := ground.get_node("Trees")
	_expect(trees.get_child_count() == 7, "forest perimeter contains a small group of seven trees")

	ground.queue_free()
	if _failures == 0:
		print("Forest ground tests passed.")
		quit(0)
	else:
		push_error("%d forest ground test(s) failed." % _failures)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)
