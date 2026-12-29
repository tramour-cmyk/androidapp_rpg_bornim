// Nur für die Fackel in der Hand (fackel.gd an): vor hellem Stoff verschwand die Flamme, sie hellt ja nur auf. Diese Lage in ihrer Form
// dunkelt vorher ab, was hinter ihr liegt; vor Dunklem ändert das nichts. Weich wie die Flamme, damit kein Rand entsteht.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform float deckung = 0.0;   // daten/fackel.json
#include "res://shader/flamme_form.gdshaderinc"
void fragment() {
	float rand = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = vec3(0.0);
	ALPHA = deckung * smoothstep(0.0, 0.8, rand) * (1.0 - smoothstep(0.45, 1.0, h)) * smoothstep(0.0, 0.3, h);
}
