shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Kurze, herabrieselnde dunkle Russ-/Ascheflocken fuer Fassung B (100 % matt, kein heller Fleck!).
// Linear: 0.010 tiefes Russ-Schwarz, 0.048 dunkles Kohle-/Aschgrau (~0.24 sRGB, nie hell/weiss!).
uniform vec3 dark_soot = vec3(0.010, 0.008, 0.007);
uniform vec3 ash_rim = vec3(0.048, 0.043, 0.039);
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
	vec2 ds = vec2(d.x * 1.24, d.y * 0.80);
	float r = length(ds);
	if (r > 1.0) discard;

	float seed = COLOR.g * 23.7;
	float n = noise2(ds * 3.1 + vec2(seed, seed * 0.7));
	float ragged = r + (n - 0.5) * 0.48;
	float shape = 1.0 - smoothstep(0.38, 0.88, ragged);
	float alpha = clamp(shape * COLOR.a * fade, 0.0, 0.90);
	if (alpha < 0.01) discard;

	vec3 col = mix(dark_soot, ash_rim, clamp(COLOR.r * 0.65 + smoothstep(0.45, 0.90, r) * 0.35, 0.0, 1.0));
	col = min(col, vec3(0.056, 0.050, 0.045));
	ALBEDO = col;
	ALPHA = alpha;
}
