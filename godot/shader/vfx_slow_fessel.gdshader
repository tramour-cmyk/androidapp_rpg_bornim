shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Verlangsamt (SLOW, r2) — sehr weich zerrissene, tiefe Nebelfahnen knapp um Knoechel & Pfoten (0 Ring-/Drahtkante!).
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float staerke = 0.85;
uniform float max_alpha = 0.66;
uniform vec3 farbe_dunkel : source_color = vec3(0.068, 0.074, 0.086);
uniform vec3 farbe_hell : source_color = vec3(0.31, 0.33, 0.355);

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
	float t = TIME * 0.50 + v_layer * 3.1 + seed_offset;
	float env = sin(v_u * 3.14159);
	VERTEX.y += sin(v_u * 5.0 + t) * 0.045 * env - 0.02 * env;
	VERTEX.x += cos(v_u * 3.4 - t * 0.8) * 0.055 * env;
	VERTEX.z += sin(v_u * 3.8 + t * 0.7) * 0.055 * env;
}

void fragment() {
	float flow = TIME * 0.20 + v_layer * 2.3 + seed_offset;
	float wave_v = v_v + sin(v_u * 4.6 - flow) * 0.34;
	float n = fbm(vec2(v_u * 2.9 - flow * 0.7, wave_v * 2.4 + seed_offset));
	float n2 = fbm(vec2(v_u * 5.4 + flow * 0.32, wave_v * 3.9 - v_layer * 3.0));
	float end_mask = smoothstep(0.0, 0.34, v_u) * (1.0 - smoothstep(0.62, 1.0, v_u));
	float reach = 0.66 + 0.42 * n;
	float lateral = 1.0 - smoothstep(reach * 0.10, reach * 0.96, abs(wave_v + (n - 0.5) * 0.44));
	float wisps = smoothstep(0.24, 0.76, n * 0.56 + n2 * 0.44);
	float alpha = clamp(end_mask * lateral * wisps * staerke * fade * 0.78, 0.0, max_alpha);
	if (alpha < 0.005) discard;
	float ridge = smoothstep(0.30, 0.78, n2 * 0.52 + n * 0.48);
	ALBEDO = mix(farbe_dunkel, farbe_hell, ridge);
	ALPHA = alpha;
}
