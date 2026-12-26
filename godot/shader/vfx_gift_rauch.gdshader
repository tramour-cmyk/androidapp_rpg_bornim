shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Vergiftet v2 — dichtere, kontrastreichere Torfruss-/Tiefoliv-Rauchschwaden.
// Starke Zweiton-Trennung (dunkler Torfruss oben/aussen + gedaempftes Flechten-Oliv innen/unten)
// sichert Lesbarkeit am fernen Wolf auf Lehmweg, Gras und in Graustufen ohne Neongruen.
uniform vec3 soot_color : source_color = vec3(0.042, 0.055, 0.024);
uniform vec3 lit_color : source_color = vec3(0.36, 0.42, 0.14);
uniform vec3 rim_color : source_color = vec3(0.55, 0.57, 0.26);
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
	vec2 n_uv = d * 2.3 + vec2(seed, -TIME * 0.40 + seed * 0.7);
	float n = 0.62 * noise2(n_uv) + 0.38 * noise2(n_uv * 2.3 + vec2(3.1, 1.7));

	float rw = r + (n - 0.5) * 0.48;
	float puff = exp(-rw * rw * 1.95) * (1.0 - smoothstep(0.48, 1.0, rw));
	float wisp = smoothstep(0.15, 0.72, n * 0.70 + (1.0 - r) * 0.34);
	float alpha = clamp(puff * wisp * COLOR.a * dichte * fade, 0.0, 0.92);
	if (alpha < 0.004) discard;

	// Dunkler Torfruss als obere Masse, fahler Moos-/Flechten-Unterschein gegen dunkles Fell
	float under_lit = smoothstep(0.0, 0.88, d.y) * (0.48 + 0.52 * n);
	float core_lit = exp(-r * r * 2.8) * 0.36 * n;
	float glow_amt = clamp((under_lit * 0.82 + core_lit) * COLOR.r, 0.0, 0.90);

	vec3 col = mix(soot_color, lit_color, glow_amt);
	col = mix(col, rim_color, smoothstep(0.50, 0.90, glow_amt) * 0.44);
	ALBEDO = col;
	ALPHA = alpha;
}
