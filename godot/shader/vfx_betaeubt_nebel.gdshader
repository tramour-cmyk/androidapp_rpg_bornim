shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Betaeubt v2b (r3) — rauchige, dunkle Aschocker-/Umbra-Dunstfetzen entlang der echten Kopf-Bewegungsspur.
// Keine Helligkeit ueber dem Scheitel, keine Fluegel, 100 % matt.
uniform vec3 dark_color : source_color = vec3(0.055, 0.042, 0.026);
uniform vec3 light_color : source_color = vec3(0.55, 0.43, 0.26);
uniform float dichte = 1.24;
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
	float v = 0.0;
	v += 0.55 * noise2(p);
	v += 0.30 * noise2(p * 2.1 + vec2(2.7, 4.1));
	v += 0.15 * noise2(p * 4.2 + vec2(6.3, 1.9));
	return v;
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
	if (r > 1.0) discard;

	float seed = COLOR.g * 17.3;
	vec2 n_uv = d * 2.5 + vec2(seed + TIME * 0.22, TIME * 0.16 + seed * 0.6);
	float n = fbm(n_uv);
	float n2 = fbm(n_uv * 2.1 + vec2(-TIME * 0.14, 3.3));

	float rw = r + (n - 0.5) * 0.58 + (n2 - 0.5) * 0.24;
	float puff = exp(-rw * rw * 2.1) * (1.0 - smoothstep(0.40, 0.98, rw));
	float wisp = smoothstep(0.22, 0.72, n * 0.56 + n2 * 0.44 + (1.0 - r) * 0.22);
	float alpha = clamp(puff * wisp * COLOR.a * dichte * fade, 0.0, 0.68);
	if (alpha < 0.005) discard;

	float tone = clamp(COLOR.r * (0.36 + 0.64 * n) * (1.0 - smoothstep(0.24, 0.90, r)), 0.0, 1.0);
	ALBEDO = mix(dark_color, light_color, tone);
	ALPHA = alpha;
}
