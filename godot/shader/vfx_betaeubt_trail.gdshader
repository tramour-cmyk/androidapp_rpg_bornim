shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

// Betaeubt v2b (r3) — echte Nachzieh-Schleierfahne entlang der realen Kopf-Bewegungsspur!
// Dunkleres, erdiges Aschocker/Umbra, stark zerfasert & rauchig (keine Fluegel, kein Heiligenschein, 0 Drehung).
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float staerke = 1.15;
uniform float deckung = 0.90;
uniform vec3 farbe_kern = vec3(0.56, 0.44, 0.27);    // warmes erdiges Aschocker (dunkler als v2-Creme, hinten klar!)
uniform vec3 farbe_mantel = vec3(0.30, 0.23, 0.14);  // rauchiges Umbra-Ocker
uniform vec3 farbe_saum = vec3(0.055, 0.042, 0.026); // tiefer Schattensaum fuer Kontrast auf Lehm & Fell

varying float v_u;      // 0 = Schlaefe/Nacken (aktuell), 1 = aelteres Nachzieh-Ende
varying float v_v;      // -1 .. +1 quer zur Fahne
varying float v_layer;  // 0 .. 1 je Straehne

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
	float v = 0.0;
	v += 0.54 * noise2(p);
	v += 0.29 * noise2(p * 2.13 + vec2(5.2, 1.3));
	v += 0.17 * noise2(p * 4.21 + vec2(2.7, 8.1));
	return v;
}

void vertex() {
	v_u = UV.x;
	v_v = UV.y * 2.0 - 1.0;
	v_layer = COLOR.r;
}

void fragment() {
	float flow = TIME * 0.58 + v_layer * 4.1 + seed_offset;
	float wave_v = v_v + sin(v_u * 5.4 - flow * 1.15 + v_layer * 2.7) * 0.28 * smoothstep(0.0, 0.20, v_u);
	vec2 n_uv = vec2(v_u * 3.6 - flow * 0.95, wave_v * 3.1 + v_layer * 3.9);
	float n = fbm(n_uv);
	float n_fine = fbm(n_uv * 2.4 + vec2(-flow * 0.65, 5.1));

	// Sanftes Abloesen an der Schlaefe, stark zerfranste Rauchspitze am Schweifende
	float root_soft = smoothstep(0.0, 0.16, v_u);
	float tail_soft = 1.0 - smoothstep(0.18 + 0.48 * n + 0.22 * n_fine, 0.98, v_u);
	float edge_dist = abs(wave_v + (n - 0.5) * 0.44);
	float reach = mix(0.76, 0.48, v_u) + 0.36 * n + 0.18 * n_fine;
	float lateral = 1.0 - smoothstep(reach * 0.14, reach, edge_dist);

	// Stark zerrissene, trockene Schleierfaeden (kein glattes Stoffband!)
	float wisps = smoothstep(0.24, 0.72, n * 0.54 + n_fine * 0.46 + (1.0 - clamp(edge_dist, 0.0, 1.0)) * 0.14);
	float density = lateral * root_soft * tail_soft * wisps * fade;

	float saum = clamp(smoothstep(0.20, 0.88, edge_dist / max(reach, 0.0001)) + smoothstep(0.32, 0.92, v_u) * 0.60 + (0.50 - n) * 0.58, 0.0, 1.0);
	float kern = smoothstep(0.32, 0.78, n * 0.50 + n_fine * 0.50) * (1.0 - smoothstep(0.0, 0.48, edge_dist)) * (1.0 - smoothstep(0.15, 0.78, v_u));
	vec3 col = mix(farbe_mantel, farbe_saum, saum);
	col = mix(col, farbe_kern, kern * 0.76);

	float layer_alpha = mix(0.84, 0.62, v_layer);
	float alpha = clamp(density * layer_alpha * staerke * 1.56, 0.0, 0.72);
	if (alpha < 0.005) discard;

	ALBEDO = col * alpha;
	ALPHA = alpha * deckung;
}
