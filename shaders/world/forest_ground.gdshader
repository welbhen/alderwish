// Copyright 2026 Welberth Marques
// github.com/welbhen/alderwish
// SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float grass_detail_strength : hint_range(0.0, 1.0) = 1.0;

varying vec3 local_position;

float hash21(vec2 point) {
	vec3 p3 = fract(vec3(point.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 fraction = fract(point);
	fraction = fraction * fraction * (3.0 - 2.0 * fraction);

	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));

	return mix(mix(a, b, fraction.x), mix(c, d, fraction.x), fraction.y);
}

float layered_noise(vec2 point) {
	float broad = value_noise(point * 0.32) * 0.55;
	float medium = value_noise(point * 1.8) * 0.3;
	float fine = value_noise(point * 7.0) * 0.15;
	return broad + medium + fine;
}

float segment_distance(vec2 point, vec2 start, vec2 end) {
	vec2 segment = end - start;
	float segment_length_squared = max(dot(segment, segment), 0.0001);
	float projection = clamp(dot(point - start, segment) / segment_length_squared, 0.0, 1.0);
	return length(point - (start + segment * projection));
}

float grass_blade_pattern(vec2 position) {
	// Each half-meter patch contains a loose tuft of broad, varied blades.
	// Wider strokes survive the isometric camera's downsampling better than
	// the original sparse, hairline pattern.
	vec2 grid_position = position * 2.1;
	vec2 cell = floor(grid_position);
	vec2 local_position_in_cell = fract(grid_position);
	float blade_coverage = 0.0;

	for (int index = 0; index < 6; index++) {
		float blade_seed = hash21(cell + vec2(float(index) * 17.13, float(index) * 31.71));
		float shape_seed = hash21(cell + vec2(43.17 + float(index) * 9.2, 7.31 + float(index) * 21.4));
		float root_seed = hash21(cell + vec2(61.7 + float(index) * 13.1, 19.3 + float(index) * 7.7));
		float blade_height = mix(0.34, 0.72, blade_seed);
		float blade_angle = (shape_seed - 0.5) * 1.25;
		vec2 blade_root = vec2(
			mix(0.12, 0.88, shape_seed),
			mix(0.12, 0.88, root_seed)
		);
		vec2 blade_direction = vec2(sin(blade_angle), -cos(blade_angle));
		vec2 blade_tip = blade_root + blade_direction * blade_height;
		float blade_width = mix(0.055, 0.095, root_seed);
		float distance_to_blade = segment_distance(local_position_in_cell, blade_root, blade_tip);
		float blade = 1.0 - smoothstep(blade_width * 0.30, blade_width, distance_to_blade);
		blade_coverage = max(blade_coverage, blade);
	}

	return blade_coverage;
}

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec2 ground_position = local_position.xz;
	vec3 vertex_tint = COLOR.rgb;

	float terrain_noise = layered_noise(ground_position);
	float fine_grain = value_noise(ground_position * 24.0);
	float broad_variation = mix(0.86, 1.13, terrain_noise);
	vec3 ground_color = vertex_tint * broad_variation;

	// Vertex colors still define the continuous grass/moss/soil layout.
	// The shader adds readable surface marks without changing terrain geometry.
	float soil_mask = 1.0 - smoothstep(0.04, 0.14, vertex_tint.g - vertex_tint.r);
	float moss_weight = clamp((0.31 - vertex_tint.r) * 12.5, 0.0, 0.42);
	float moss_noise = value_noise(ground_position * 2.1 + vec2(13.0, -7.0));
	float moss_patch = smoothstep(0.34, 0.72, moss_noise) * moss_weight;
	float moss_grain = value_noise(ground_position * 11.0 + vec2(-4.0, 19.0));
	vec3 moss_color = mix(vec3(0.19, 0.34, 0.22), vec3(0.29, 0.46, 0.30), moss_grain);
	ground_color = mix(ground_color, moss_color, moss_patch);

	float grass_mask = (1.0 - soil_mask) * (1.0 - moss_patch * 0.55);
	float grass_patch_noise = layered_noise(ground_position * 1.7 + vec2(31.0, -23.0));
	float grass_patch = smoothstep(0.30, 0.76, grass_patch_noise) * grass_mask;
	vec3 grass_patch_color = mix(vec3(0.24, 0.39, 0.25), vec3(0.39, 0.56, 0.31), grass_patch_noise);
	ground_color = mix(ground_color, grass_patch_color, grass_patch * 0.42);

	float grass_blades = grass_blade_pattern(ground_position);
	float blade_variation = hash21(floor(ground_position * 2.1));
	vec3 blade_color = mix(vec3(0.20, 0.38, 0.22), vec3(0.50, 0.70, 0.39), blade_variation);
	ground_color = mix(ground_color, blade_color, grass_blades * grass_detail_strength * grass_mask);

	float grass_flecks = smoothstep(0.60, 0.86, fine_grain);
	vec3 fleck_color = vec3(0.52, 0.71, 0.42);
	ground_color = mix(ground_color, fleck_color, grass_flecks * 0.24 * grass_mask);

	float soil_grain = value_noise(ground_position * 13.0);
	float soil_detail = smoothstep(0.58, 0.9, soil_grain);
	ground_color = mix(
		ground_color,
		ground_color * vec3(0.78, 0.72, 0.62),
		soil_detail * soil_mask * 0.24
	);

	vec2 soil_grid = ground_position * 4.0;
	vec2 soil_cell = floor(soil_grid);
	vec2 soil_local = fract(soil_grid);
	float pebble_seed = hash21(soil_cell + vec2(29.3, 11.7));
	vec2 pebble_center = vec2(
		hash21(soil_cell + vec2(3.1, 17.7)),
		hash21(soil_cell + vec2(23.4, 5.9))
	);
	float pebble_distance = length(soil_local - pebble_center);
	float pebble = (1.0 - smoothstep(0.10, 0.18, pebble_distance)) * step(0.82, pebble_seed);
	vec3 pebble_color = vec3(0.29, 0.22, 0.17);
	ground_color = mix(ground_color, pebble_color, pebble * soil_mask * 0.42);

	ALBEDO = ground_color;
	ROUGHNESS = 1.0;
	SPECULAR = 0.08;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
