shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix;

// 100 % matte, beleuchtete Spinnseide (KEIN unshaded, KEIN Emission, reagiert rein diffus auf Hoehlen-/Waldlicht).
// Alle Werte kommen aus res://regeln/netz_fx.json.
uniform vec3 seide_hell : source_color = vec3(0.76, 0.72, 0.62);
uniform vec3 seide_mittel : source_color = vec3(0.54, 0.50, 0.42);
uniform vec3 seide_dunkel : source_color = vec3(0.27, 0.25, 0.21);
uniform vec3 kante_dunkel : source_color = vec3(0.16, 0.14, 0.12);

uniform float fade = 1.0;
uniform float seed_offset = 0.0;
uniform float mode_radial = 0.0; // 0 = Rechteck-Flicken/Flug, 1 = Bodenklatsch/Kragen (UV.y = Radius 0..1)
uniform float fbm_scale_u = 5.2;
uniform float fbm_scale_v = 4.8;
uniform float strand_freq_a = 14.0;
uniform float strand_freq_b = 11.5;
uniform float strand_sharp = 0.19;
uniform float hole_thresh = 0.44;
uniform float hole_soft = 0.22;
uniform float edge_feather = 0.16;
uniform float rim_dark = 0.45;
uniform float normal_strength = 0.55;
uniform float flutter_amp = 0.016;
uniform float flutter_freq = 6.5;
uniform float alpha_max = 0.92;
uniform float flutter_scale = 1.0;
uniform float albedo_mul = 1.0;
uniform vec3 albedo_tint = vec3(1.0, 1.0, 1.0);
uniform float sheet_mul = 0.24;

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

float fbm(vec2 p) {
	return 0.54 * noise2(p) + 0.30 * noise2(p * 2.13 + vec2(4.7, 1.9)) + 0.16 * noise2(p * 4.29 + vec2(2.1, 7.3));
}

void vertex() {
	v_uv = UV;
	v_layer = COLOR.r;
	float edge_w = mode_radial > 0.5 ? smoothstep(0.15, 0.95, UV.y) : sin(UV.x * 3.14159) * sin(UV.y * 3.14159);
	float ph = TIME * flutter_freq + v_layer * 4.1 + seed_offset + UV.x * 7.3 + UV.y * 5.1;
	VERTEX += NORMAL * (sin(ph) * flutter_amp * flutter_scale * edge_w);
}

void fragment() {
	vec2 uv = v_uv;
	vec2 p = vec2(uv.x * fbm_scale_u + seed_offset, uv.y * fbm_scale_v + v_layer * 3.7);
	float warp_a = fbm(p * 0.85 + vec2(1.3, 6.2));
	float warp_b = fbm(p * 1.15 + vec2(8.1, 2.7));
	vec2 pw = p + vec2(warp_a - 0.5, warp_b - 0.5) * 1.45;
	float n_main = fbm(pw);
	float n_fine = fbm(pw * 2.35 + vec2(3.4, 9.2));

	// Organisch gekruemmte, deutlich lesbare Klebefaeden (kein Schaum-/Pixelgries!)
	float fa = abs(fract((uv.x * 0.92 + uv.y * 0.34 + (warp_a - 0.5) * 0.28) * strand_freq_a) - 0.5) * 2.0;
	float fb = abs(fract((uv.y * 0.94 - uv.x * 0.29 + (warp_b - 0.5) * 0.30) * strand_freq_b) - 0.5) * 2.0;
	float fc = abs(fract(((uv.x * 0.72 + uv.y * 0.69) + (n_main - 0.5) * 0.32) * strand_freq_a * 0.60) - 0.5) * 2.0;
	float sa = 1.0 - smoothstep(strand_sharp * 0.32, strand_sharp * (0.90 + 0.45 * n_fine), fa);
	float sb = 1.0 - smoothstep(strand_sharp * 0.32, strand_sharp * (0.88 + 0.48 * warp_b), fb);
	float sc = 1.0 - smoothstep(strand_sharp * 0.28, strand_sharp * 0.95, fc);
	float fibers = max(max(sa, sb), sc * 0.85);
	float knot = clamp(sa * sb * 1.9, 0.0, 1.0);

	// Gerissene, transparente Klebehaut-Fetzen mit klaren Loechern zwischen den Faeden
	float tear_field = n_main * 0.68 + n_fine * 0.32 + knot * 0.35;
	float sheet = smoothstep(hole_thresh, hole_thresh + hole_soft, tear_field);

	// Ausgefranste, asymmetrische Aussenkante statt scharfer Rechteck-/Scheibenkante
	float env = 1.0;
	if (mode_radial > 0.5) {
		float r_warp = uv.y + (n_main - 0.5) * 0.30 + (warp_a - 0.5) * 0.12;
		env = 1.0 - smoothstep(1.0 - edge_feather * 2.0, 1.02, r_warp);
	} else {
		float ex = min(uv.x, 1.0 - uv.x) + (n_main - 0.5) * 0.22;
		float ey = min(uv.y, 1.0 - uv.y) + (warp_b - 0.5) * 0.22;
		env = smoothstep(0.0, edge_feather, ex) * smoothstep(0.0, edge_feather, ey);
	}

	float raw_mask = clamp(max(fibers, sheet * sheet_mul), 0.0, 1.0);
	float alpha = raw_mask * env * fade * alpha_max;
	if (alpha < 0.04) {
		discard;
	}

	// Klare Trennung: helle matte Seidenstraenge mit klaren Loechern (kein graues Flirren aus Distanz!)
	vec3 skin_col = mix(seide_dunkel, seide_mittel, smoothstep(0.22, 0.76, n_main) * 0.78);
	vec3 rope_col = mix(seide_mittel, seide_hell, 0.72 + 0.28 * (1.0 - n_fine));
	vec3 col = mix(skin_col, rope_col, clamp(fibers * 1.25, 0.0, 1.0));
	float torn_rim = (1.0 - smoothstep(0.05, 0.22, raw_mask * env)) * rim_dark;
	col = mix(col, kante_dunkel, clamp(torn_rim + (1.0 - fibers) * sheet * 0.14, 0.0, 0.65));

	// Sanfte diffuse Faser-Reliefnormalen ohne Flimmern und ohne jeglichen Glanz (SPECULAR = 0, ROUGHNESS = 1)
	float bump = (fibers * 0.70 + n_fine * 0.30) * normal_strength;
	NORMAL = normalize(NORMAL + vec3(dFdx(bump), dFdy(bump), 0.0) * 2.2);

	ALBEDO = col * albedo_tint * albedo_mul;
	ALPHA = alpha;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
