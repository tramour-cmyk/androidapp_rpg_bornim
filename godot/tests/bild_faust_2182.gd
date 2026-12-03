extends "res://tests/faust_lage_2182.gd"
# 2182: die Prüfbilder (Lage, Kamera und Ablauf in faust_lage_2182.gd); ein Bildlauf: PROBE=2182 bash tools/bild_faust_2182_lauf.sh <aus>
func _bild(pfad: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(pfad)
