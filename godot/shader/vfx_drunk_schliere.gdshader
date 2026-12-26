shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Betrunken (DRUNK) — gedaempfter warmer Bernsteindunst am Oberkoerper (keine Blasen, keine Comic-Symbole).
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float staerke = 1.15;
uniform vec3 farbe_dunkel : source_color = vec3(0.12, 0.064, 0.020);
uniform vec3 farbe_hell : source_color = vec3(0.65, 0.41, 0.14);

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
	float t = TIME * 1.1 + v_layer * 3.1 + seed_offset;
	float env = sin(v_u * 3.14159);
	VERTEX.y += sin(v_u * 4.5 + t) * 0.065 * env;
	VERTEX.x += cos(v_u * 3.2 - t * 0.85) * 0.06 * env;
	VERTEX.z += sin(v_u * 3.6 + t * 0.75) * 0.05 * env;
}

void fragment() {
	float flow = TIME * 0.42 + v_layer * 2.7 + seed_offset;
	float wave_v = v_v + sin(v_u * 4.8 - flow * 1.1) * 0.32;
	float n = fbm(vec2(v_u * 2.8 - flow * 0.7, wave_v * 2.5 + seed_offset));
	float n2 = fbm(vec2(v_u * 5.2 + flow * 0.42, wave_v * 3.8 - v_layer * 3.0));

	float end_mask = smoothstep(0.0, 0.32, v_u) * (1.0 - smoothstep(0.64, 1.0, v_u));
	float reach = 0.64 + 0.40 * n;
	float lateral = 1.0 - smoothstep(reach * 0.14, reach * 0.96, abs(wave_v + (n - 0.5) * 0.44));
	float wisps = smoothstep(0.24, 0.78, n * 0.56 + n2 * 0.44);

	float alpha = clamp(end_mask * lateral * wisps * staerke * fade * 0.72, 0.0, 0.62);
	if (alpha < 0.005) discard;

	float warm = smoothstep(0.28, 0.80, n * 0.55 + n2 * 0.45);
	ALBEDO = mix(farbe_dunkel, farbe_hell, warm);
	ALPHA = alpha;
}
