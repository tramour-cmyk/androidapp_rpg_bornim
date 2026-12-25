shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;

uniform vec3 spark_color : source_color = vec3(1.0, 0.65, 0.20);
uniform float brightness = 1.65;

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
	float soft = exp(-r * r * 5.2) * (1.0 - smoothstep(0.65, 1.0, r));
	float hot = exp(-r * r * 13.0);
	vec3 col = mix(spark_color, vec3(1.0, 0.94, 0.72), hot);
	float a = soft * COLOR.a;
	ALBEDO = col * brightness * a;
	ALPHA = a;
}
