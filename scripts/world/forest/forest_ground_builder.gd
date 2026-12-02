# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

@tool
extends StaticBody3D
class_name ForestGroundBuilder

@export_range(4.0, 100.0, 1.0) var terrain_size: float = 30.0
@export_range(8, 160, 1) var subdivisions: int = 80
@export_range(0.0, 0.3, 0.01) var height_amplitude: float = 0.12
@export_range(1.0, 6.0, 0.1) var path_width: float = 2.6

const GRASS_COLOR := Color(0.31, 0.54, 0.36)
const MOSS_COLOR := Color(0.23, 0.43, 0.29)
const PATH_COLOR := Color(0.48, 0.35, 0.24)

const TERRAIN_MESH_PATH := NodePath("TerrainMesh")
const TERRAIN_COLLISION_PATH := NodePath("TerrainCollision")
const TERRAIN_SHADER: Shader = preload("res://shaders/world/forest_ground.gdshader")


func _ready() -> void:
	rebuild_terrain()


func rebuild_terrain() -> void:
	var mesh_instance := get_node_or_null(TERRAIN_MESH_PATH) as MeshInstance3D
	var collision_node := get_node_or_null(TERRAIN_COLLISION_PATH) as CollisionShape3D
	if mesh_instance == null or collision_node == null:
		push_error("ForestGroundBuilder requires TerrainMesh and TerrainCollision children.")
		return

	var terrain_mesh := _create_terrain_mesh()
	mesh_instance.mesh = terrain_mesh
	mesh_instance.material_override = _create_terrain_material()

	var collision := ConcavePolygonShape3D.new()
	collision.set_faces(terrain_mesh.get_faces())
	collision_node.shape = collision


func _create_terrain_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	var noise := FastNoiseLite.new()
	noise.seed = 481516
	noise.frequency = 0.16

	var path_noise := FastNoiseLite.new()
	path_noise.seed = 230519
	path_noise.frequency = 0.24

	var half_size := terrain_size * 0.5
	var step := terrain_size / float(subdivisions)

	for z_index in range(subdivisions):
		for x_index in range(subdivisions):
			var x0 := -half_size + float(x_index) * step
			var x1 := x0 + step
			var z0 := -half_size + float(z_index) * step
			var z1 := z0 + step

			var p00 := _terrain_vertex(x0, z0, noise)
			var p10 := _terrain_vertex(x1, z0, noise)
			var p01 := _terrain_vertex(x0, z1, noise)
			var p11 := _terrain_vertex(x1, z1, noise)

			_add_vertex(surface, p00, _surface_color(x0, z0, path_noise))
			_add_vertex(surface, p11, _surface_color(x1, z1, path_noise))
			_add_vertex(surface, p10, _surface_color(x1, z0, path_noise))

			_add_vertex(surface, p00, _surface_color(x0, z0, path_noise))
			_add_vertex(surface, p01, _surface_color(x0, z1, path_noise))
			_add_vertex(surface, p11, _surface_color(x1, z1, path_noise))

	surface.generate_normals()
	return surface.commit()


func _terrain_vertex(x: float, z: float, noise: FastNoiseLite) -> Vector3:
	var broad_undulation := sin(x * 0.31) * cos(z * 0.23) * 0.45
	var natural_variation := noise.get_noise_2d(x, z) * 0.55
	var height := (broad_undulation + natural_variation) * height_amplitude
	return Vector3(x, height, z)


func _surface_color(x: float, z: float, path_noise: FastNoiseLite) -> Color:
	var moss_noise := path_noise.get_noise_2d(x * 0.72 + 17.0, z * 0.72 - 9.0)
	var moss_weight := clampf((moss_noise + 0.25) * 0.55, 0.0, 0.42)
	var ground_color := GRASS_COLOR.lerp(MOSS_COLOR, moss_weight)

	var path_center := sin(z * 0.14) * 1.8 + sin(z * 0.31) * 0.7
	var edge_variation := path_noise.get_noise_2d(x + 41.0, z - 13.0) * 0.22
	var path_distance := absf(x - path_center) + edge_variation
	var path_half_width := path_width * 0.5
	var path_blend := clampf(1.0 - ((path_distance - path_half_width) / 0.55), 0.0, 1.0)
	path_blend = path_blend * path_blend * (3.0 - 2.0 * path_blend)

	var soil_variation := path_noise.get_noise_2d(x * 1.4 - 5.0, z * 1.4 + 11.0) * 0.045
	var soil_color := PATH_COLOR * (1.0 + soil_variation)
	return ground_color.lerp(soil_color, path_blend)


func _add_vertex(surface: SurfaceTool, position: Vector3, color: Color) -> void:
	surface.set_color(color)
	surface.add_vertex(position)


func _create_terrain_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TERRAIN_SHADER
	material.set_shader_parameter("grass_detail_strength", 0.88)
	return material
