shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Berserkertrank — dunkler roter Hitzehauch / Russrauch an Schultern & Brust (kein Bodenfeuer, kein Neonrot!).
uniform vec3 dark_color : source_color = vec3(0.085, 0.022, 0.015);
uniform vec3 lit_color : source_color = vec3(0.58, 0.14, 0.025);
uniform float dichte = 1.05;
uniform float fade = 1.0;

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

float fbm(vec2 p) {
	return 0.55 * noise2(p) + 0.30 * noise2(p * 2.13 + vec2(3.1, 1.7)) + 0.15 * noise2(p * 4.2 + vec2(1.9, 6.2));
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
	float r = length(vec2(d.x * 1.08, d.y * 0.90));
	if (r > 1.0) discard;

	float seed = COLOR.g * 17.3;
	vec2 n_uv = d * 2.4 + vec2(seed, -TIME * 0.72 + seed * 0.7);
	float n = fbm(n_uv);
	float n2 = fbm(n_uv * 2.1 + vec2(2.7, -TIME * 0.45));

	float rw = r + (n - 0.5) * 0.54 + (n2 - 0.5) * 0.20;
	float puff = exp(-rw * rw * 2.1) * (1.0 - smoothstep(0.42, 0.98, rw));
	float wisp = smoothstep(0.24, 0.78, n * 0.56 + n2 * 0.44 + (1.0 - r) * 0.20);
	float alpha = clamp(puff * wisp * COLOR.a * dichte * fade, 0.0, 0.58);
	if (alpha < 0.005) discard;

	float under_heat = smoothstep(0.02, 0.85, d.y) * (0.45 + 0.55 * n);
	float tone = clamp(under_heat * COLOR.r * 0.86 + 0.14 * n, 0.0, 0.85);
	ALBEDO = mix(dark_color, lit_color, tone);
	ALPHA = alpha;
}
