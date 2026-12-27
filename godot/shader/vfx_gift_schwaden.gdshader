shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

// Vergiftet v2 — breitere, dichtere vertikale Torfruss-/Tiefoliv-Schwaden.
// Zweiton-Struktur (dunkler Torfsaum + gedampfter Moos-/Flechten-Kern) bleibt
// sowohl auf hellem Lehmweg als auch vor dunklem Wolfsfell und in Graustufen klar.
uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float staerke = 1.32;
uniform float deckung = 0.94;
uniform vec3 farbe_kern = vec3(0.46, 0.50, 0.20);    // gedampftes Flechten-/Moos-Oliv (matt, kein Neon!)
uniform vec3 farbe_mantel = vec3(0.16, 0.22, 0.06);  // schweres Tief-Oliv
uniform vec3 farbe_saum = vec3(0.032, 0.044, 0.016); // dunkler Torfruss

varying float v_u;      // 0 = Boden/Bauch, 1 = Spitze oben
varying float v_v;      // -1 .. +1 quer zum Band
varying float v_layer;  // 0 .. 1 je Schicht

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

	float env = smoothstep(0.0, 0.16, v_u);
	float t = TIME * 1.40 + v_layer * 4.1 + seed_offset;
	VERTEX.x += sin(v_u * 4.6 - t + v_v * 1.5) * 0.072 * env;
	VERTEX.z += cos(v_u * 4.0 - t * 0.82 + v_layer * 3.1) * 0.060 * env;
}

void fragment() {
	float flow = TIME * 0.86 + v_layer * 2.7 + seed_offset;
	float wave_v = v_v + sin(v_u * 5.0 - flow * 1.35 + v_layer * 3.8) * 0.22 * smoothstep(0.0, 0.10, v_u);
	vec2 n_uv = vec2(v_u * 2.6 - flow, wave_v * 2.7 + v_layer * 2.1);
	float n = fbm(n_uv);
	float n_fine = fbm(n_uv * 2.3 + vec2(-flow * 0.72, 4.3));

	float base_soft = smoothstep(0.0, 0.14, v_u);
	float tip_soft = 1.0 - smoothstep(0.36 + 0.40 * n + 0.18 * n_fine, 0.99, v_u);
	float edge_dist = abs(wave_v + (n - 0.5) * 0.34);
	float reach = mix(0.66, 0.50, v_layer) + 0.44 * n + 0.22 * n_fine;
	float lateral = 1.0 - smoothstep(reach * 0.24, reach, edge_dist);

	float shape = lateral * base_soft * tip_soft * fade;
	float wisps = smoothstep(0.22, 0.74, n * 0.56 + n_fine * 0.44 + (1.0 - clamp(edge_dist, 0.0, 1.0)) * 0.20);
	float density = shape * wisps;

	// Plastischer Rauchfaden: dunkler Torfruss aussen/oben, gedampftes Moos-Oliv im unteren Kern
	float kern = (1.0 - smoothstep(0.05, 0.26, edge_dist)) * shape * (1.0 - smoothstep(0.18, 0.80, v_u));
	float saum = clamp(smoothstep(0.28, 0.96, edge_dist / max(reach, 0.0001)) + smoothstep(0.34, 0.90, v_u) * 0.62 + (0.52 - n) * 0.58, 0.0, 1.0);
	vec3 col = mix(farbe_mantel, farbe_saum, saum);
	col = mix(col, farbe_kern, kern * (0.56 + 0.32 * n_fine));

	float layer_alpha = mix(0.48, 0.34, v_layer);
	float alpha = clamp(density * layer_alpha * 1.72 * staerke + kern * 0.20 * fade, 0.0, 0.88);
	if (alpha < 0.004) discard;

	ALBEDO = col * alpha;
	ALPHA = alpha * deckung;
}
