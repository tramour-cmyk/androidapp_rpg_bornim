shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

uniform float brightness = 1.80;
uniform float deckung;   // regeln/vfx_zauber.json rays.funken.deckung: 0 = rein aufhellend, 1 = deckend (bei Tag sichtbar)

void vertex() {
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * sx,
		INV_VIEW_MATRIX[1] * sy,
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = length(d);
	if (r > 1.0) discard;
	float soft = exp(-r * r * 5.0) * (1.0 - smoothstep(0.65, 1.0, r));
	float hot = exp(-r * r * 14.0);
	vec3 col = mix(COLOR.rgb, vec3(1.0, 0.94, 0.72), hot * 0.82);
	float a = soft * COLOR.a;
	ALBEDO = col * brightness * a;
	ALPHA = a * deckung;
}
