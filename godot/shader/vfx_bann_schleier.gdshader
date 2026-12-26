shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

// Bannschild / Arkanhaut — sehr dezentes, unterbrochenes mattes Gold-/Bernstein-Schleierband vor dem Koerper (KEINE Seifenblase!).
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float staerke = 0.92;
uniform vec3 farbe_saum = vec3(0.36, 0.24, 0.08);
uniform vec3 farbe_bernstein = vec3(0.70, 0.50, 0.18);
uniform vec3 farbe_gold = vec3(0.94, 0.78, 0.38);

varying float v_u;
varying float v_v;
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
	return 0.55 * noise2(p) + 0.30 * noise2(p * 2.13 + vec2(5.2, 1.3)) + 0.15 * noise2(p * 4.2 + vec2(2.7, 8.1));
}

void vertex() {
	v_u = UV.x;
	v_v = UV.y * 2.0 - 1.0;
	v_layer = COLOR.r;
	float t = TIME * 0.90 + v_layer * 2.4 + seed_offset;
	float env = sin(v_u * 3.14159);
	VERTEX.y += sin(v_u * 4.0 + t) * 0.032 * env;
}

void fragment() {
	float flow = TIME * 0.34 + v_layer * 3.1 + seed_offset;
	float wave_v = v_v + sin(v_u * 4.2 - flow * 0.85) * 0.18;
	float n = fbm(vec2(v_u * 3.2 - flow * 0.8, wave_v * 3.2 + seed_offset));
	float n2 = fbm(vec2(v_u * 6.0 + flow * 0.4, wave_v * 4.6 - v_layer * 2.5));

	float end_mask = smoothstep(0.0, 0.28, v_u) * (1.0 - smoothstep(0.70, 1.0, v_u));
	float reach = 0.62 + 0.34 * n;
	float lateral = 1.0 - smoothstep(reach * 0.18, reach * 0.98, abs(wave_v + (n - 0.5) * 0.30));
	// Fein durchbrochene Schleierfaeden (kein glattes Plastik-Band!)
	float wisps = smoothstep(0.28, 0.80, n * 0.54 + n2 * 0.46);
	float glint = smoothstep(0.54, 0.88, n2) * (1.0 - abs(v_v) * 0.55);

	float alpha = clamp(end_mask * lateral * wisps * staerke * fade * 0.48 + glint * end_mask * fade * 0.14, 0.0, 0.46);
	if (alpha < 0.005) discard;

	vec3 col = mix(farbe_saum, farbe_bernstein, smoothstep(0.22, 0.72, n));
	col = mix(col, farbe_gold, glint * 0.82);
	ALBEDO = col * alpha;
	ALPHA = alpha;
}
