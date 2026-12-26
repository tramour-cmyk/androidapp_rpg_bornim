shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Brennend (BURN) — dunkler Russrauch mit warmem Glut-Unterschein, direkt nach vfx_rauch_v2.gdshader.
uniform vec3 soot_color : source_color = vec3(0.075, 0.070, 0.068);
uniform vec3 lit_color : source_color = vec3(0.56, 0.19, 0.04);
uniform float dichte = 0.92;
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
	vec2 n_uv = d * 2.3 + vec2(seed, -TIME * 0.85 + seed * 0.7);
	float n = 0.65 * noise2(n_uv) + 0.35 * noise2(n_uv * 2.2 + vec2(3.1, 1.7));

	float rw = r + (n - 0.5) * 0.50;
	float puff = exp(-rw * rw * 2.0) * (1.0 - smoothstep(0.48, 1.0, rw));
	float wisp = smoothstep(0.18, 0.80, n * 0.70 + (1.0 - r) * 0.30);
	float alpha = clamp(puff * wisp * COLOR.a * dichte * fade, 0.0, 0.82);
	if (alpha < 0.005) discard;

	float under_lit = smoothstep(0.04, 0.88, d.y) * (0.45 + 0.55 * n);
	float rim_lit = exp(-r * r * 3.0) * 0.16 * n;
	float glow_amt = clamp((under_lit * 0.78 + rim_lit) * COLOR.r, 0.0, 0.62);

	ALBEDO = mix(soot_color, lit_color, glow_amt);
	ALPHA = alpha;
}
