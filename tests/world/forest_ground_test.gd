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
	var terrain_material := terrain_mesh.material_override as ShaderMaterial
	_expect(terrain_material != null and terrain_material.shader != null, "terrain uses its procedural ground shader")
	if terrain_material != null:
		_expect(
			is_equal_approx(float(terrain_material.get_shader_parameter("grass_detail_strength")), 1.0),
			"terrain enables full-strength stylized grass surface detail"
		)
	if generated_mesh != null:
		var bounds := generated_mesh.get_aabb()
		_expect(is_equal_approx(bounds.size.x, 30.0), "terrain width is 30 meters")
		_expect(is_equal_approx(bounds.size.z, 30.0), "terrain depth is 30 meters")
		_expect(bounds.size.y <= 0.25, "terrain undulation remains subtle")
		_expect(generated_mesh.get_faces().size() > 0, "terrain mesh contains collision faces")
		var arrays := generated_mesh.surface_get_arrays(0)
		var vertex_colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var has_grass := false
		var has_soil := false
		for color in vertex_colors:
			has_grass = has_grass or (color.g > color.r and color.g > color.b)
			has_soil = has_soil or (color.r > color.g and color.r > color.b)
		_expect(has_grass, "terrain includes grass and moss vertex colors")
		_expect(has_soil, "defined path includes exposed soil vertex colors")

	var collision := terrain_collision.shape as ConcavePolygonShape3D
	_expect(collision != null, "terrain collision uses the generated terrain surface")
	if collision != null:
		_expect(collision.get_faces().size() == generated_mesh.get_faces().size(), "terrain collision uses the exact generated mesh triangles")

	var details := ground.get_node("GroundDetails") as Node3D
	_expect(details != null, "forest ground includes the authored nature-detail scene")
	if details != null:
		var grass := details.get_node("Grass")
		var flowers := details.get_node("Flowers")
		var rocks := details.get_node("SmallRocks")
		var boulders := details.get_node("Boulders")
		var understory := details.get_node("Understory")
		var mushrooms := details.get_node("Mushrooms")
		_expect(grass.get_child_count() >= 6, "meadow has grouped grass clumps")
		_expect(flowers.get_child_count() >= 3, "clearing has authored flower patches")
		_expect(rocks.get_child_count() >= 3, "path edges have small rock groupings")
		_expect(boulders.get_child_count() >= 3, "clearing perimeter has boulders")
		_expect(understory.get_child_count() >= 3, "tree margins have fern undergrowth")
		_expect(mushrooms.get_child_count() >= 3, "shaded margins have mushroom clusters")
		_expect(details.find_children("*", "Node3D", true, false).size() >= 20, "nature details are placed as separate scene instances")

	var trees := ground.get_node("Trees")
	_expect(trees.get_child_count() == 7, "forest perimeter contains a small group of seven trees")
	for tree in trees.get_children():
		var horizontal_distance := Vector2(tree.position.x, tree.position.z).length()
		_expect(horizontal_distance > 10.0, "tree blockouts preserve the open central clearing")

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
