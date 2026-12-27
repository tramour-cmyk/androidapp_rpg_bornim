shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_mix, fog_disabled;

// Steinhaut — dezenter, 100 % matter erdig-schiefergrauer Steinstaub-Mantel / Kanten-Schimmer eng am Koerper (kein Plastik!).
uniform float fade = 1.0;
uniform float staerke = 1.0;
uniform float norm_scale = 1.0;
uniform float body_h = 1.78;
uniform vec3 fig_origin = vec3(0.0);
uniform vec3 farbe_dunkel : source_color = vec3(0.10, 0.105, 0.115);  // dunkler Schiefer/Fugenriss
uniform vec3 farbe_staub : source_color = vec3(0.42, 0.415, 0.39);    // erdig-grauer Steinstaub
uniform vec3 farbe_kante : source_color = vec3(0.68, 0.66, 0.61);     // matter Kanten-Steinschimmer

varying vec3 v_loc;
varying vec3 v_loc_nrm;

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

float fbm3(vec3 p) {
	return 0.56 * noise3(p) + 0.29 * noise3(p * 2.13 + vec3(4.1, 2.3, 1.7)) + 0.15 * noise3(p * 4.25 + vec3(1.9, 5.2, 3.3));
}

void vertex() {
	VERTEX += NORMAL * (0.004 * fade);
	v_loc = VERTEX * norm_scale;
	v_loc_nrm = normalize(NORMAL);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float ndv = abs(dot(n, v));
	// Deutliche matte Steinkanten-Schale + Riss-Struktur eng am Koerper (0 Plastikglanz!)
	float rim = pow(1.0 - ndv, 1.18);

	vec3 p = v_loc * 8.2;
	float base_n = fbm3(p);
	float crack_n = abs(fbm3(p * 1.7 + vec3(2.3, -1.7, 3.1)) * 2.0 - 1.0);
	float cracks = 1.0 - smoothstep(0.06, 0.24, crack_n);

	float breathe = 0.92 + 0.08 * sin(TIME * 1.35 + v_loc.y * 2.0);
	float h_world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y - fig_origin.y;
	float h_norm = clamp(h_world / max(body_h, 0.3), 0.0, 1.2);
	float coat_zone = smoothstep(0.02, 0.18, h_norm) * (1.0 - smoothstep(0.92, 1.12, h_norm) * 0.40);

	float stone_mask = clamp(rim * (0.78 + 0.48 * base_n) + 0.34 * smoothstep(0.28, 0.78, base_n) + cracks * 0.42, 0.0, 1.0);
	float alpha = clamp(stone_mask * coat_zone * breathe * staerke * fade * 0.88, 0.0, 0.82);
	if (alpha < 0.008) discard;

	vec3 col = mix(farbe_staub, farbe_kante, rim * (0.58 + 0.42 * base_n));
	col = mix(col, farbe_dunkel, cracks * 0.86);
	ALBEDO = col;
	ALPHA = alpha;
}
