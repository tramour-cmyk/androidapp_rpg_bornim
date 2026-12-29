// 348.6 Runde 5 (Helfer Runde 3: Flamme „wie Papier“, mattes Dreieck, schwarze Kontur, flackert nicht): Flamme leuchtet
// additiv, steht nicht in der Tiefe (keine Tuschekante) und markiert sich mit Schablone 1 (keine Linie darueber, wie Blueten).
// Kegel (glanz 0): zuengelt nach oben, unten orange, Kern hell, oben und am Rand durchsichtig; Schein (glanz 1): Billboard.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
stencil_mode write, compare_always, 1;
uniform float kraft = 1.0;
uniform vec3 aussen : source_color = vec3(1.0, 0.3, 0.04);
uniform vec3 innen : source_color = vec3(1.0, 0.62, 0.2);
#include "res://shader/flamme_form.gdshaderinc"
void fragment() {
	if (glanz > 0.5) {
		float r = length(UV - 0.5) * 2.0;
		float a = exp(-r * r * 5.0) * (1.0 - smoothstep(0.7, 1.0, r));   // weich, ohne sichtbaren Rand (Helfer: „Aufkleber“)
		ALBEDO = aussen * a * 0.35 * kraft;
	} else {
		float rand = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.8);
		float oben = (1.0 - smoothstep(0.45, 1.0, h)) * smoothstep(0.0, 0.3, h);   // unten weich ausgeblendet
		vec3 c = mix(aussen, innen, rand * rand * (1.0 - h * 0.7));
		ALBEDO = c * (0.2 + 0.9 * rand) * oben * kraft;
	}
}
