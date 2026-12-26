shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

// Brennend (BURN) — gedaempfte Glut-Zungen im Stil von vfx_flammenfaecher.gdshader / vfx_glutstrahl_v3.
// Schmale, schnell flackernde FBM-Baender nah an Flanken & Fuessen; nicht zu hell/blobbig, Tuschelinien bleiben sichtbar!
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float staerke = 1.20;
uniform float deckung = 0.95;
uniform vec3 farbe_kern = vec3(0.95, 0.56, 0.14);    // warmes Glutgold (gedaempft ggue. Zauber-Spitze 1.05,0.74,0.26)
uniform vec3 farbe_mantel = vec3(0.84, 0.19, 0.02);  // tiefes Glut-Orange/Rot
uniform vec3 farbe_saum = vec3(0.32, 0.04, 0.005);   // verkohltes Dunkelrot

varying float v_u;      // 0 = Fuss/Flankenansatz, 1 = Zuengelspitze
varying float v_v;      // -1 .. +1 quer zur Zunge
varying float v_layer;  // 0 .. 1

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
	v += 0.55 * noise2(p);
	v += 0.30 * noise2(p * 2.13 + vec2(5.2, 1.3));
	v += 0.15 * noise2(p * 4.31 + vec2(2.7, 8.1));
	return v;
}

void vertex() {
	v_u = UV.x;
	v_v = UV.y * 2.0 - 1.0;
	v_layer = COLOR.r;

	float env = smoothstep(0.0, 0.18, v_u);
	float t = TIME * 11.5 + v_layer * 5.1 + seed_offset;
	VERTEX.x += sin(v_u * 8.5 - t + v_v * 2.6) * 0.048 * env;
	VERTEX.z += cos(v_u * 7.2 - t * 1.12 + v_layer * 2.9) * 0.044 * env;
}

void fragment() {
	float flow = TIME * 4.1 + v_layer * 2.7 + seed_offset;
	float flick = 0.84 + 0.16 * sin(TIME * 14.3 + seed_offset * 4.1) * cos(TIME * 8.7 + v_layer * 5.0);
	float wave_v = v_v + sin(v_u * 6.8 - flow * 1.05 + v_layer * 3.1) * 0.24 * smoothstep(0.0, 0.12, v_u);
	vec2 n_uv = vec2(v_u * 3.8 - flow, wave_v * 3.4 + v_layer * 2.4);
	float n = fbm(n_uv);
	float n_fine = fbm(n_uv * 2.5 + vec2(-flow * 0.92, 3.7));

	// Spitze, zuegelnde Flammenformen (kein runder Blob!)
	float edge_dist = abs(wave_v + (n - 0.5) * 0.28);
	float tongue_reach = (0.50 + 0.50 * n + 0.24 * n_fine) * (1.0 - v_u * 0.36);
	float lateral = 1.0 - smoothstep(tongue_reach * 0.26, max(tongue_reach, 0.08), edge_dist);
	float tip_lick = 1.0 - smoothstep(0.28 + 0.48 * n + 0.18 * n_fine, 0.95, v_u);
	float base_soft = smoothstep(0.0, 0.06, v_u);

	float shape = lateral * tip_lick * base_soft * fade;
	float raw_wisp = n * 0.58 + n_fine * 0.42 + (1.0 - clamp(edge_dist, 0.0, 1.0)) * 0.18;
	float wisps = smoothstep(0.32, 0.84, raw_wisp);
	float density = shape * wisps;

	// Glutkern nur knapp am Ansatz innen, schnell in dunkles Orange/Verkohlt-Rot uebergehend
	float core_zone = 1.0 - smoothstep(0.10, 0.34, edge_dist);
	float core_along = 1.0 - smoothstep(0.08, 0.56, v_u);
	float kern = core_zone * core_along * shape * smoothstep(0.30, 0.78, n * 0.62 + n_fine * 0.38 + 0.10);

	float edge_ratio = edge_dist / max(tongue_reach, 0.0001);
	float saum = clamp(smoothstep(0.36, 0.98, edge_ratio) + smoothstep(0.30, 0.90, v_u) * 0.72 + (1.0 - wisps) * 0.58, 0.0, 1.0);
	vec3 col = mix(farbe_mantel, farbe_saum, clamp(saum + (0.48 - n) * 0.45, 0.0, 1.0));
	col = mix(col, farbe_kern, kern * (0.72 + 0.28 * n_fine));

	float layer_alpha = mix(0.68, 0.44, v_layer);
	float alpha = clamp((density * layer_alpha * 1.48 * staerke + kern * 0.24 * fade) * flick, 0.0, 0.84);
	if (alpha < 0.004) discard;

	ALBEDO = col * alpha;
	ALPHA = alpha * deckung;
}
