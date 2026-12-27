shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Blutend (BLEED) — feine, dunkle herabfallende Tropfen & Schlierenspritzer (kein Comic-Tropfen-Icon, 100 % matt).
uniform vec3 dark_color : source_color = vec3(0.09, 0.008, 0.010);
uniform vec3 mid_color : source_color = vec3(0.46, 0.040, 0.032);
uniform vec3 edge_color : source_color = vec3(0.60, 0.075, 0.052);
uniform float dichte = 1.0;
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
	// UV.y: 0 oben (Schweif), 1 unten (fallende Spitze) -> laengliche, unregelmaessige Fallspur!
	vec2 d = UV * 2.0 - 1.0;
	float seed = COLOR.g * 23.1;
	float n = 0.62 * noise2(vec2(d.x * 2.5 + seed, d.y * 2.2 - TIME * 1.4)) + 0.38 * noise2(d * 4.8 + seed);

	// Leicht nach unten verdickt, nach oben fein ausgefranst — aber zerrissen, kein glattes Tropfen-Emoji!
	float width = mix(0.28, 0.56, smoothstep(-0.75, 0.65, d.y)) + (n - 0.5) * 0.28;
	float x_mask = 1.0 - smoothstep(max(width * 0.32, 0.05), max(width, 0.14), abs(d.x + (n - 0.5) * 0.18));
	float y_mask = smoothstep(-0.98, -0.15 + (n - 0.5) * 0.20, d.y) * (1.0 - smoothstep(0.45, 0.96, d.y));
	float body = x_mask * y_mask * smoothstep(0.18, 0.66, n + 0.35 * (1.0 - abs(d.x)));
	float alpha = clamp(body * COLOR.a * dichte * fade, 0.0, 0.90);
	if (alpha < 0.008) discard;

	float tone = clamp(COLOR.r * (0.45 + 0.55 * n) + smoothstep(-0.2, 0.7, d.y) * 0.25, 0.0, 1.0);
	vec3 col = mix(dark_color, mid_color, tone);
	col = mix(col, edge_color, smoothstep(0.65, 1.0, tone) * 0.45);
	ALBEDO = col;
	ALPHA = alpha;
}
