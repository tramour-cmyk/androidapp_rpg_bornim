shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Vergiftet v2 — schwerer, dunkler Torfruss-/Tiefoliv-Bodendunst.
// Zweiton-Kontrast: sehr dunkler Torfruss-Kern/Saum traegt auf hellem/grauem Weg,
// gedaempftes Moos-Oliv hebt sich gegen dunkles Wolfsfell ab. 0 Neongruen, 0 Kreiskante.
uniform float fade = 1.0;
uniform float intensity = 1.0;
uniform vec3 color_outer : source_color = vec3(0.032, 0.045, 0.018);
uniform vec3 color_inner : source_color = vec3(0.28, 0.34, 0.10);
uniform float seed_offset = 0.0;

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

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = length(d);
	if (r > 1.0) discard;

	float t = TIME * 0.40 + seed_offset;
	float ang = atan(d.y, d.x);
	vec2 flow_uv = d * 2.3 + vec2(cos(t * 0.58) * 0.35 + seed_offset, -t * 0.52 + sin(t * 0.48) * 0.25);
	float n = fbm(flow_uv);
	float n2 = fbm(d * 3.7 + vec2(-t * 0.38, t * 0.62 + ang * 0.18));

	float rw = r + (n - 0.5) * 0.54 + (n2 - 0.5) * 0.22;
	float body = exp(-rw * rw * 2.35) * (1.0 - smoothstep(0.46, 0.99, rw));
	float wisps = smoothstep(0.20, 0.78, n * 0.60 + n2 * 0.40 + (1.0 - r) * 0.28);
	float pulse = 0.86 + 0.14 * sin(TIME * 1.12 + seed_offset * 3.0);

	float alpha = clamp(body * wisps * 0.86 * pulse * intensity * fade, 0.0, 0.88);
	if (alpha < 0.004) discard;

	// Aussen/unten tiefdunkler Torfruss fuer Kontrast am hellen Boden, innen gedampftes Moos-Oliv
	float inner = smoothstep(0.30, 0.80, (1.0 - r) * 0.55 + n * 0.42) * smoothstep(0.25, 0.72, n2);
	ALBEDO = mix(color_outer, color_inner, inner * 0.78);
	ALPHA = alpha;
}
