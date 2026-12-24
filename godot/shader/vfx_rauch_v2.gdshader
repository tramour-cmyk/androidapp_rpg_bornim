shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

uniform vec3 soot_color : source_color = vec3(0.12, 0.11, 0.11);
uniform vec3 lit_color : source_color = vec3(0.58, 0.21, 0.05);
uniform float dichte;   // regeln/vfx_zauber.json rays.rauch.dichte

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
	vec2 n_uv = d * 2.3 + vec2(seed, -TIME * 0.8 + seed * 0.7);
	float n = 0.65 * noise2(n_uv) + 0.35 * noise2(n_uv * 2.2 + vec2(3.1, 1.7));

	// Weich ueberlappende, zerfaserte Rauchfahne (keine isolierten Kugeln)
	float rw = r + (n - 0.5) * 0.48;
	float puff = exp(-rw * rw * 2.1) * (1.0 - smoothstep(0.50, 1.0, rw));
	float wisp = smoothstep(0.18, 0.82, n * 0.72 + (1.0 - r) * 0.32);
	float alpha = clamp(puff * wisp * COLOR.a * dichte, 0.0, 1.0);
	if (alpha < 0.005) discard;

	// Dunkle Rauchwolke oben, gedaempfter warmer Feuerschein an der dem Strahl zugewandten Unterseite
	float under_lit = smoothstep(0.08, 0.90, d.y) * (0.45 + 0.55 * n);
	float rim_lit = exp(-r * r * 3.2) * 0.15 * n;
	float glow_amt = clamp((under_lit * 0.75 + rim_lit) * COLOR.r, 0.0, 0.62);

	ALBEDO = mix(soot_color, lit_color, glow_amt);
	ALPHA = alpha;
}
