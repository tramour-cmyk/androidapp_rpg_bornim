shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Steinhaut — feiner, erdig-schiefergrauer Steinstaub, der traege von Schultern/Flanken rieselt (matt!).
uniform vec3 dark_color : source_color = vec3(0.14, 0.145, 0.155);
uniform vec3 light_color : source_color = vec3(0.55, 0.535, 0.50);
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
	float n = 0.62 * noise2(d * 2.8 + vec2(seed, TIME * 0.25)) + 0.38 * noise2(d * 5.6 + vec2(3.1, seed * 0.7));
	float rw = r + (n - 0.5) * 0.56;
	float puff = exp(-rw * rw * 2.2) * (1.0 - smoothstep(0.38, 0.96, rw));
	float grain = smoothstep(0.24, 0.80, n * 0.72 + (1.0 - r) * 0.28);
	float alpha = clamp(puff * grain * COLOR.a * dichte * fade, 0.0, 0.66);
	if (alpha < 0.005) discard;

	ALBEDO = mix(dark_color, light_color, clamp(COLOR.r * (0.45 + 0.55 * n), 0.0, 1.0));
	ALPHA = alpha;
}
