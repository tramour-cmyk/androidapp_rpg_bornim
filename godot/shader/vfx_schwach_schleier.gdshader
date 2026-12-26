shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Geschwaecht (WEAK) — schwerer, matter Asch-/Grauschleier, der langsam von Schultern/Armen abwaerts sinkt (0 Neon).
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float staerke = 1.38;
uniform vec3 farbe_dunkel : source_color = vec3(0.045, 0.045, 0.052);
uniform vec3 farbe_hell : source_color = vec3(0.45, 0.435, 0.465);

varying float v_u;      // 0 = Schulter/Arm-Ansatz, 1 = abgesunkenes Ende unten
varying float v_v;      // -1 .. +1 quer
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
	return 0.55 * noise2(p) + 0.30 * noise2(p * 2.13 + vec2(5.2, 1.3)) + 0.15 * noise2(p * 4.21 + vec2(2.7, 8.1));
}

void vertex() {
	v_u = UV.x;
	v_v = UV.y * 2.0 - 1.0;
	v_layer = COLOR.r;

	float env = smoothstep(0.0, 0.25, v_u);
	float t = TIME * 1.15 + v_layer * 3.7 + seed_offset;
	VERTEX.x += sin(v_u * 4.2 - t) * 0.038 * env;
	VERTEX.z += cos(v_u * 3.6 - t * 0.9 + v_layer * 2.1) * 0.038 * env;
	VERTEX.y -= v_u * 0.04 * (0.5 + 0.5 * sin(t * 0.7));
}

void fragment() {
	// Langsames Abwaerts-Fließen (UV.x = 0 oben -> 1 unten; minus TIME zieht Muster nach +v_u = abwaerts!)
	float flow = TIME * 0.72 + v_layer * 2.8 + seed_offset;
	float wave_v = v_v + sin(v_u * 4.8 - flow * 0.95 + v_layer * 2.3) * 0.24 * smoothstep(0.0, 0.18, v_u);
	vec2 n_uv = vec2(v_u * 3.1 - flow, wave_v * 2.8 + v_layer * 3.1);
	float n = fbm(n_uv);
	float n_fine = fbm(n_uv * 2.3 + vec2(-flow * 0.75, 4.1));

	float top_soft = smoothstep(0.0, 0.16, v_u);
	float bot_soft = 1.0 - smoothstep(0.36 + 0.44 * n + 0.14 * n_fine, 0.99, v_u);
	float reach = mix(0.62, 0.80, v_u) + 0.24 * n;
	float lateral = 1.0 - smoothstep(reach * 0.14, reach, abs(wave_v + (n - 0.5) * 0.32));
	float wisps = smoothstep(0.26, 0.72, n * 0.48 + n_fine * 0.52);

	float alpha = clamp(top_soft * bot_soft * lateral * wisps * staerke * fade * 0.80, 0.0, 0.74);
	if (alpha < 0.005) discard;

	// Dunkle schwere Saumfaeden unten, matter Aschschimmer an den Schultern oben
	float lit = clamp((1.0 - v_u * 0.72) * (0.30 + 0.70 * n_fine), 0.0, 1.0);
	ALBEDO = mix(farbe_dunkel, farbe_hell, lit);
	ALPHA = alpha;
}
