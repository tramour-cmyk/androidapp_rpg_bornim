shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix;

// 100 % matter Staub- und Seidenfaser-Puff beim Aufprall / Bodenklatsch (KEIN unshaded, KEIN Emission, 0 Glanz).
uniform float noise_scale = 2.4;
uniform float soft_edge = 0.52;
uniform float alpha_max = 0.58;
uniform float albedo_mul = 1.0;
uniform vec3 albedo_tint = vec3(1.0, 1.0, 1.0);

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void vertex() {
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * sx,
		INV_VIEW_MATRIX[1] * sy,
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = length(d);
	if (r > 1.0) {
		discard;
	}
	float seed = COLOR.g * 19.7;
	float n = noise2(d * noise_scale + vec2(seed, seed * 0.63));
	float n2 = noise2(d * noise_scale * 2.2 - vec2(seed * 0.4, seed));
	float rw = r + (n * 0.65 + n2 * 0.35 - 0.5) * 0.46;
	float puff = (1.0 - smoothstep(soft_edge, 1.0, rw)) * smoothstep(0.18, 0.85, n * 0.7 + (1.0 - r) * 0.35);
	float a = clamp(puff * COLOR.a * alpha_max, 0.0, 1.0);
	if (a < 0.015) {
		discard;
	}
	ALBEDO = vec3(COLOR.r, COLOR.r * 0.94, COLOR.r * 0.82) * albedo_tint * albedo_mul;
	ALPHA = a;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
