// Richard 11.12.: ferne Bäume des Kampforts als einmal gerechnetes Bild (kampfort.gd _kulisse_backen). Licht und Dunst stecken
// schon im Bild; hier nur zeigen, ohne Licht und ohne Dunst. Ohne Tiefe schreiben: so liegen die Lichtschächte (durchscheinend,
// weiter vorn) immer davor, auch wo sie hinter die Fläche reichen; Näheres verdeckt die Kulisse über die Tiefe wie sonst.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never, blend_mix;

uniform sampler2D bild : filter_linear, repeat_disable;
uniform float schwelle = 0.5;

void fragment() {
	vec4 c = texture(bild, UV);
	ALBEDO = c.rgb;
	ALPHA = step(schwelle, c.a);
}
