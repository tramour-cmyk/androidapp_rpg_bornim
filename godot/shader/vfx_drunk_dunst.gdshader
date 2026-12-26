shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Betrunken (DRUNK) — weiche, matte Bernsteindunst-Schwaden (keine runden Blasen!).
uniform vec3 dark_color : source_color = vec3(0.095, 0.048, 0.015);
uniform vec3 light_color : source_color = vec3(0.60, 0.36, 0.11);
uniform float dichte = 1.08;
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
	return 0.56 * noise2(p) + 0.29 * noise2(p * 2.1 + vec2(2.3, 4.7)) + 0.15 * noise2(p * 4.2 + vec2(5.1, 1.9));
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
	vec2 ds = vec2(d.x * 0.90, d.y * 1.15);
	float r = length(ds);
	if (r > 1.0) discard;

	float seed = COLOR.g * 17.3;
	vec2 n_uv = ds * 2.2 + vec2(seed + TIME * 0.26, -TIME * 0.16 + seed * 0.7);
	float n = fbm(n_uv);
	float n2 = fbm(n_uv * 2.1 + vec2(-TIME * 0.18, 3.1));

	// Stark ausgefranstes Dunstwoelkchen (nie Blasen- oder Punkt-Silhouette!)
	float rw = r + (n - 0.5) * 0.60 + (n2 - 0.5) * 0.22;
	float puff = exp(-rw * rw * 2.0) * (1.0 - smoothstep(0.38, 0.98, rw));
	float wisp = smoothstep(0.24, 0.78, n * 0.55 + n2 * 0.45 + (1.0 - r) * 0.18);
	float alpha = clamp(puff * wisp * COLOR.a * dichte * fade, 0.0, 0.58);
	if (alpha < 0.005) discard;

	float tone = clamp(COLOR.r * (0.38 + 0.62 * n) * (1.0 - smoothstep(0.25, 0.95, r)), 0.0, 1.0);
	ALBEDO = mix(dark_color, light_color, tone);
	ALPHA = alpha;
}
