shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;

uniform float intensity = 1.0;
uniform float is_cone = 1.0; // 1 = Bodenlichtkegel, 0 = runder radialer Glow
uniform vec3 glow_color : source_color = vec3(1.0, 0.48, 0.12);

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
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

void fragment() {
	float a = 0.0;
	if (is_cone > 0.5) {
		float u = UV.x;
		float v = UV.y * 2.0 - 1.0;
		float fl = 0.80 + 0.35 * noise2(vec2(u * 4.5 - TIME * 5.0, v * 3.0));
		float along = smoothstep(0.0, 0.18, u) * (1.0 - smoothstep(0.42, 1.0, u));
		// Hart auf 0 vor der Quad-Kante (abs(v) = 1.0), damit niemals eine gerade Linie entsteht
		float side = exp(-v * v * 5.5) * (1.0 - smoothstep(0.45, 0.96, abs(v)));
		a = along * side * fl * intensity * 0.48;
	} else {
		vec2 d = UV * 2.0 - 1.0;
		float r = length(d);
		float core = exp(-r * r * 7.5);
		float halo = exp(-r * r * 2.4) * 0.40;
		a = clamp((core + halo) * (1.0 - smoothstep(0.65, 0.98, r)) * intensity, 0.0, 1.0);
	}
	ALBEDO = glow_color * a;
	ALPHA = a;
}
