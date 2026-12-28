shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix;

// 100 % matte, gedrehte Spinnfaeden & gespannter Zugfaden (KEIN unshaded, KEIN Emission, 0 Glanz).
// Alle Werte kommen aus res://regeln/netz_fx.json.
uniform vec3 seide_hell : source_color = vec3(0.76, 0.72, 0.62);
uniform vec3 seide_mittel : source_color = vec3(0.54, 0.50, 0.42);
uniform vec3 seide_dunkel : source_color = vec3(0.27, 0.25, 0.21);
uniform vec3 kante_dunkel : source_color = vec3(0.16, 0.14, 0.12);

uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float fbm_scale = 6.5;
uniform float bead_freq = 13.0;
uniform float bead_amp = 0.32;
uniform float edge_dark = 0.42;
uniform float normal_strength = 0.45;
uniform float vib_freq = 28.0;
uniform float vib_amp = 0.0;
uniform float taper_ends = 0.0;
uniform float alpha_max = 0.96;
uniform float albedo_mul = 1.0;
uniform vec3 albedo_tint = vec3(1.0, 1.0, 1.0);

varying vec2 v_uv;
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

void vertex() {
	v_uv = UV;
	v_layer = COLOR.r;
	if (vib_amp > 0.0001) {
		float env = sin(UV.x * 3.14159);
		float w = sin(TIME * vib_freq + UV.x * 9.5 + v_layer * 5.2 + seed_offset);
		VERTEX += vec3(0.0, w * vib_amp * env, cos(TIME * vib_freq * 0.7 + UV.x * 7.0) * vib_amp * 0.4 * env);
	}
}

void fragment() {
	float v = abs(v_uv.y * 2.0 - 1.0);
	float n = noise2(vec2(v_uv.x * fbm_scale + seed_offset, v_layer * 3.3 + v_uv.y * 1.8));
	float n2 = noise2(vec2(v_uv.x * fbm_scale * 2.4 + 2.7, v_uv.y * 3.1 + seed_offset));

	// Durchgehender, ungleichmaessig gedrehter Seidenstrang (reisst aus Kamera-Distanz nie zu Punkten auf!)
	float bead = 1.0 + sin(v_uv.x * bead_freq + n * 4.2 + v_layer * 3.1) * bead_amp;
	float end_taper = mix(1.0, smoothstep(0.0, 0.12, v_uv.x) * (1.0 - smoothstep(0.88, 1.0, v_uv.x)), taper_ends);
	float half_w = clamp((0.84 * bead + (n2 - 0.5) * 0.14) * end_taper, 0.02, 0.99);
	if (taper_ends < 0.5) {
		half_w = max(half_w, 0.62);
	}
	float mask = 1.0 - smoothstep(half_w * 0.76, half_w, v);

	float twist = 0.5 + 0.5 * sin(v_uv.x * 16.0 + v_uv.y * 4.0 + n * 2.5);
	float alpha = mask * fade * alpha_max * (0.94 + 0.06 * n2) * mix(1.0, end_taper, taper_ends);
	if (alpha < 0.03) {
		discard;
	}

	// Helle matte Innenfasern + dezente dunkle Kontur aussen (kein graues Verschwimmen aus Kampfentfernung!)
	vec3 col = mix(seide_mittel, seide_hell, clamp((1.0 - v) * 0.65 + 0.28 + twist * 0.07, 0.0, 1.0));
	col = mix(col, seide_dunkel, smoothstep(0.64, 0.96, n) * 0.22);
	float rim = smoothstep(half_w * 0.70, half_w, v) * edge_dark;
	col = mix(col, kante_dunkel, rim);

	float bump = ((1.0 - v * v) * 0.65 + twist * 0.35) * normal_strength;
	NORMAL = normalize(NORMAL + vec3(dFdx(bump), dFdy(bump), 0.0) * 2.2);

	ALBEDO = col * albedo_tint * albedo_mul;
	ALPHA = alpha;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
