shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Dunkler, 100 % matter Russ-/Ascheschleier wie eine ausgefranste Binde quer ueber den Augen.
// KEIN heller Fleck, KEIN Leuchten, KEIN additive Blend, KEIN Neon.
// Hinweis: ALBEDO in Godot spatial shaders ist linear; 0.015 = tiefes Russ-Schwarz, 0.145 = dunkles Aschgrau.
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float alpha_max = 0.94;
uniform float edge_soft = 0.48;
uniform float core_frac = 0.46;
uniform vec3 farbe_kern = vec3(0.014, 0.012, 0.011);   // tiefes Russ-Schwarz (matt)
uniform vec3 farbe_rauch = vec3(0.048, 0.044, 0.041);  // dunkler Russrauch
uniform vec3 farbe_saum = vec3(0.138, 0.128, 0.118);   // matter dunkler Asche-Saum (nie hell!)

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
	return 0.52 * noise2(p) + 0.30 * noise2(p * 2.17 + vec2(4.1, 1.9)) + 0.18 * noise2(p * 4.4 + vec2(1.7, 5.8));
}

void fragment() {
	// UV.x: 0.0 (Bindemitte am Nasenruecken) -> 1.0 (Ende des Nachzieh-Schweifs)
	// UV.y: 0.0 (unten) -> 1.0 (oben)
	float u = UV.x;
	float v = UV.y * 2.0 - 1.0;
	float flow = TIME * 1.55 + seed_offset;

	float n1 = fbm(vec2(u * 4.2 - flow * 0.95, v * 3.1 + seed_offset * 0.7));
	float n2 = fbm(vec2(u * 8.0 - flow * 1.65, v * 5.6 + 3.1 + seed_offset));
	float wisps = 0.56 * n1 + 0.44 * n2;

	// Am Augen-Kern sauber kompakt wie eine Binde; im Schweif ausgefranst & streifig auslaufend.
	float v_disp = v + (n1 - 0.5) * mix(0.16, 0.58, u);
	float band_half = mix(0.84, 0.92, smoothstep(0.18, 0.92, u)) * mix(1.0, 0.78, smoothstep(0.55, 1.0, u));
	float edge_noise = (wisps - 0.48) * edge_soft * mix(0.42, 1.28, u);
	float vertical_mask = 1.0 - smoothstep(band_half * core_frac, band_half, abs(v_disp) + edge_noise * 0.52);

	// Laengs-Maske: kompakt am Kopf, feine zerrissene Russfahnen am Schweifende.
	float tail_fade = 1.0 - smoothstep(mix(0.56, 0.34, n2), 1.0, u);
	float strand_break = mix(1.0, smoothstep(0.20, 0.68, wisps + 0.22 * (1.0 - abs(v))), smoothstep(0.16, 0.78, u));

	float mask = vertical_mask * tail_fade * strand_break * fade;
	float alpha = clamp(mask * alpha_max * mix(1.12, 0.92, u) * COLOR.a, 0.0, alpha_max);
	if (alpha < 0.008) discard;

	// Tiefer Russ-Kern auf den Augen, gedampftes dunkles Aschgrau an den duennen Randschwaden
	// fuer klare Konturtrennung gegen schwarzes Fell & dunkles Haar (harter Deckel linear <= 0.16!).
	float rim = clamp(smoothstep(0.36, 0.94, abs(v_disp)) * 0.68 + smoothstep(0.32, 0.94, u) * 0.46 + (n2 - 0.5) * 0.30, 0.0, 1.0);
	vec3 col = mix(farbe_kern, farbe_rauch, smoothstep(0.12, 0.62, rim));
	col = mix(col, farbe_saum, smoothstep(0.56, 0.98, rim) * 0.88);
	col = min(col, vec3(0.16, 0.148, 0.138));

	ALBEDO = col;
	ALPHA = alpha;
}
