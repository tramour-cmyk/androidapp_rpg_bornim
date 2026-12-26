shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Verlangsamt (SLOW) — flache, schwere Rauch-Schiefer-Schwaden dicht am Boden (kriechen zaeh & sinken leicht).
uniform vec3 dark_color : source_color = vec3(0.085, 0.092, 0.105);
uniform vec3 light_color : source_color = vec3(0.35, 0.37, 0.395);
uniform float dichte = 1.0;
uniform float max_alpha = 0.84;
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
	vec2 ds = vec2(d.x, d.y * 1.25);
	float r = length(ds);
	if (r > 1.0) discard;

	float seed = COLOR.g * 17.3;
	vec2 n_uv = vec2(ds.x * 2.1, ds.y * 2.6) + vec2(seed + TIME * 0.14, TIME * 0.10 + seed * 0.6);
	float n = 0.64 * noise2(n_uv) + 0.36 * noise2(n_uv * 2.2 + vec2(3.1, 1.7));

	float rw = r + (n - 0.5) * 0.50;
	float puff = exp(-rw * rw * 1.9) * (1.0 - smoothstep(0.46, 0.99, rw));
	float wisp = smoothstep(0.16, 0.72, n * 0.68 + (1.0 - r) * 0.32);
	float alpha = clamp(puff * wisp * COLOR.a * dichte * fade, 0.0, max_alpha);
	if (alpha < 0.005) discard;

	float top_lit = smoothstep(0.85, -0.55, d.y) * (0.42 + 0.58 * n);
	float tone = clamp(top_lit * COLOR.r + 0.12 * n, 0.0, 1.0);
	ALBEDO = mix(dark_color, light_color, tone);
	ALPHA = alpha;
}
