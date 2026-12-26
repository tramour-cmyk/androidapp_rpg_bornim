shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Blutend (BLEED) — dezente, fallende dunkle Wundschliere (kein grelles Leuchten, unterstuetzt Lesbarkeit hinten).
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float staerke = 0.85;
uniform vec3 farbe_dunkel : source_color = vec3(0.10, 0.012, 0.012);
uniform vec3 farbe_mitte : source_color = vec3(0.32, 0.026, 0.024);

varying float v_u;      // 0 = Wunde oben, 1 = Boden unten
varying float v_v;      // -1 .. +1
varying float v_layer;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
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
	return 0.55 * noise2(p) + 0.30 * noise2(p * 2.17 + vec2(4.1, 2.3)) + 0.15 * noise2(p * 4.2 + vec2(1.9, 6.7));
}

void vertex() {
	v_u = UV.x;
	v_v = UV.y * 2.0 - 1.0;
	v_layer = COLOR.r;
}

void fragment() {
	// Strömt abwärts von der Wunde zum Boden
	float flow = TIME * 1.15 + v_layer * 3.1 + seed_offset;
	float wave_v = v_v + sin(v_u * 4.2 - flow * 0.9) * 0.12;
	float n = fbm(vec2(v_u * 3.2 - flow * 1.35, wave_v * 3.0 + seed_offset));
	float n2 = fbm(vec2(v_u * 6.0 - flow * 1.85, wave_v * 5.2 - v_layer * 4.0));

	float top_soft = smoothstep(0.0, 0.18, v_u);
	float bot_soft = 1.0 - smoothstep(0.62, 1.0, v_u);
	float reach = 0.52 + 0.36 * n;
	float lateral = 1.0 - smoothstep(reach * 0.18, reach, abs(wave_v + (n - 0.5) * 0.28));
	float streaks = smoothstep(0.32, 0.78, n * 0.52 + n2 * 0.48);

	float alpha = clamp(top_soft * bot_soft * lateral * streaks * staerke * fade, 0.0, 0.58);
	if (alpha < 0.005) discard;

	ALBEDO = mix(farbe_dunkel, farbe_mitte, smoothstep(0.34, 0.80, n2) * (1.0 - v_u * 0.35));
	ALPHA = alpha;
}
