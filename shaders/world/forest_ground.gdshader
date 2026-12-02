// Copyright 2026 Welberth Marques
// github.com/welbhen/alderwish
// SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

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

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec2 ground_position = local_position.xz;
	float grain = layered_noise(ground_position);
	float fine_grain = value_noise(ground_position * 24.0);

	vec3 vertex_tint = COLOR.rgb;
	float broad_variation = mix(0.82, 1.16, grain);
	vec3 ground_color = vertex_tint * broad_variation;

	float grass_flecks = smoothstep(0.68, 0.88, fine_grain);
	vec3 fleck_color = vec3(0.38, 0.58, 0.34);
	ground_color = mix(ground_color, fleck_color, grass_flecks * 0.16);

	float soil_grain = value_noise(ground_position * 13.0);
	float soil_detail = smoothstep(0.58, 0.9, soil_grain);
	float soil_mask = 1.0 - smoothstep(0.20, 0.48, vertex_tint.g - vertex_tint.r);
	ground_color = mix(ground_color, ground_color * vec3(0.78, 0.72, 0.62), soil_detail * soil_mask * 0.22);

	ALBEDO = ground_color;
	ROUGHNESS = 1.0;
	SPECULAR = 0.08;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
