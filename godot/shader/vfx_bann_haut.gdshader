shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_premul_alpha, fog_disabled;

// Bannschild / Arkanhaut — feiner, sehr dezenter matter Gold-/Bernstein-Kanten-Schimmer (einziger Glanz laut Stilregel!).
uniform float fade = 1.0;
uniform float staerke = 1.0;
uniform float norm_scale = 1.0;
uniform float body_h = 1.78;
uniform vec3 fig_origin = vec3(0.0);
uniform vec3 farbe_bernstein = vec3(0.68, 0.48, 0.17);  // warmes Altgold/Bernstein
uniform vec3 farbe_gold = vec3(0.92, 0.75, 0.36);       // feiner, gedampfter Goldschimmer

varying vec3 v_loc;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(
			mix(hash31(i + vec3(0,0,0)), hash31(i + vec3(1,0,0)), f.x),
			mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x),
			f.y
		),
		mix(
			mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
			mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x),
			f.y
		),
		f.z
	);
}

void vertex() {
	VERTEX += NORMAL * (0.005 * fade);
	v_loc = VERTEX * norm_scale;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	// Schmaler, eleganter Kontur-Schimmer (Figur bleibt klar lesbar!)
	float rim = pow(1.0 - abs(dot(n, v)), 2.35);
	float h_world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y - fig_origin.y;
	float h_norm = clamp(h_world / max(body_h, 0.3), 0.0, 1.2);

	// Sanfte, langsam umlaufende Goldschimmer-Welle statt buntem Zauberladen
	float wave = 0.78 + 0.22 * sin(v_loc.y * 4.5 - TIME * 1.45 + v_loc.x * 3.0);
	float shimmer = noise3(v_loc * 8.0 + vec3(TIME * 0.35, -TIME * 0.25, TIME * 0.2));
	float zone = smoothstep(0.10, 0.28, h_norm) * (1.0 - smoothstep(0.95, 1.10, h_norm) * 0.28);

	float alpha = clamp(rim * (0.58 + 0.42 * shimmer) * wave * zone * staerke * fade * 0.88, 0.0, 0.68);
	if (alpha < 0.008) discard;

	vec3 col = mix(farbe_bernstein, farbe_gold, smoothstep(0.32, 0.85, rim * shimmer + 0.20));
	ALBEDO = col * alpha;
	ALPHA = alpha;
}
