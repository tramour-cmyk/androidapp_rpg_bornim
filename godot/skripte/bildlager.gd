class_name Bildlager
## 1270.7 (1270.5 A, Nr. 2; Chef 18.11., 13:06): 3D-Bilder kamen roh in den Grafikspeicher (4 Byte je Bildpunkt), Gebiet.mip packte
## komprimierte sogar aus. Packen kann Godot nur im Editor (Image.compress ist in den Exportvorlagen nicht dabei, Quelle
## modules/astcenc und etcpak, register_types.cpp „#ifdef TOOLS_ENABLED“, Godot 4.5, gelesen 29.11.); darum packt der Bauserver
## (godot.yml „Bilder packen“, tests/bilder_packen_1270_7.gd) jedes 3D-Bild nach ASTC 4×4 (1 Byte je Bildpunkt, Mipmaps dabei) in
## eine Datei neben der Quelle (<quelle>.vram), gekaufte verschlüsselt wie die Quelle. Beim Laden nimmt jeder 3D-Ladeweg (Gebiet.bild,
## Gebiet.lade_glb, ModellSpeicher.lade_neu, Kampfort._picture) die gepackten Bilder, wenn sie zur Quelle passen (Größe der Quelle,
## Maße je Bild), sonst roh wie bisher. Kann das Gerät ASTC nicht, packt Godot beim Hochladen selbst aus (texture_storage.cpp).
## Oberfläche (2D) und Datenbilder (Masken, Felder) bleiben roh. BILDLAGER=0 schaltet ab (Vergleich alt, Beleglauf).

const ENDUNG := ".vram"
const KENNUNG := "BVR1"

static var aus := OS.get_environment("BILDLAGER") == "0"
static var stand := {}   # Ladeweg -> {Formatname: Zahl} (Beleg, tests/bilder_laub_1270_7.gd)


static func melde(weg: String, t: Texture2D) -> void:
	if t == null: return
	var f := (t as ImageTexture).get_format() if t is ImageTexture else -1
	var n := "ASTC" if f == Image.FORMAT_ASTC_4x4 else ("ETC2" if f in [Image.FORMAT_ETC2_RGB8, Image.FORMAT_ETC2_RGBA8] else "roh")
	if not stand.has(weg): stand[weg] = {}
	stand[weg][n] = int(stand[weg].get(n, 0)) + 1
	# Bildspeicher, wie das Gerät ihn hält: gepackt wie geladen, roh mit Mipmaps (Gebiet.mip, Gebiet.bild ergänzen sie)
	# Byte je Bildpunkt: ASTC 4×4 und ETC2 RGBA 1, ETC2 RGB 0,5, L8/R8 1, RG8 2, sonst 4 (RGB8 liegt als RGBA8 im Grafikspeicher: Vulkan
	# tastet kein RGB8 ab, Godot wandelt beim Hochladen); Mipmaps ×4/3
	var bp := {Image.FORMAT_ASTC_4x4: 1.0, Image.FORMAT_ETC2_RGBA8: 1.0, Image.FORMAT_ETC2_RGB8: 0.5, Image.FORMAT_L8: 1.0, Image.FORMAT_R8: 1.0, Image.FORMAT_RG8: 2.0}
	var b := int(t.get_width() * t.get_height() * float(bp.get(f, 4.0)) * 4.0 / 3.0)
	byte[n] = int(byte.get(n, 0)) + b

static var byte := {}   # Formatname -> Byte (Beleglauf 1270.7)
static func byte_text() -> String:
	var summe := 0
	var teile: Array[String] = []
	for k in byte:
		summe += int(byte[k])
		teile.append("%s %.0f MB" % [k, byte[k] / 1048576.0])
	return "%.0f MB (%s)" % [summe / 1048576.0, ", ".join(teile)]


## im Bau (Editor): ein Bild mit Mipmaps nach ASTC 4×4
static func packe_bild(img: Image) -> Image:
	var i := img.duplicate() as Image
	if i.is_compressed(): i.decompress()
	if i.get_format() != Image.FORMAT_RGBA8: i.convert(Image.FORMAT_RGBA8)
	if not i.has_mipmaps(): i.generate_mipmaps()
	if i.compress(Image.COMPRESS_ASTC, Image.COMPRESS_SOURCE_SRGB, Image.ASTC_FORMAT_4x4) != OK: return null
	return i


## im Bau: Quelle (.bild als PNG oder glTF-Binärdatei .bin) packen; gibt die Zahl der Bilder zurück (0: nichts geschrieben)
static func packe(quelle: String) -> int:
	var roh := FileAccess.get_file_as_bytes(quelle)
	if roh.is_empty(): return 0
	var bilder: Array[Image] = []
	if quelle.ends_with(".bild"):
		var img := Image.new()
		if img.load_png_from_buffer(roh) != OK: return 0
		bilder.append(img)
	else:
		var st := GLTFState.new()
		if GLTFDocument.new().append_from_buffer(Gebiet.entschluessele(roh, quelle), "", st) != OK: return 0
		for t in st.get_images():
			bilder.append(t.get_image() if t else null)
	if bilder.is_empty() or bilder.all(func(b): return b == null): return 0
	var sp := StreamPeerBuffer.new()
	sp.put_data(KENNUNG.to_ascii_buffer())
	sp.put_u64(roh.size())
	sp.put_u32(bilder.size())
	for b in bilder:
		var q: Image = b
		var g: Image = packe_bild(q) if q else null
		if g == null:
			sp.put_u32(0)
			continue
		sp.put_u32(1)
		sp.put_u32(q.get_width()); sp.put_u32(q.get_height())   # Maße der Quelle (Prüfung beim Laden)
		sp.put_u32(g.get_format()); sp.put_u8(1 if g.has_mipmaps() else 0)
		var d := g.get_data()
		sp.put_u32(d.size())
		sp.put_data(d)
	var aus_ := sp.data_array.compress(FileAccess.COMPRESSION_GZIP)
	if roh.size() >= 4 and roh.slice(0, 4).get_string_from_ascii() == "BKV1": aus_ = verschluessele(aus_)
	var f := FileAccess.open(quelle + ENDUNG, FileAccess.WRITE)
	f.store_buffer(aus_)
	f.close()
	return bilder.size()


## wie tools/blender348/verschluesseln.sh: „BKV1“, IV, AES-256-CBC (PKCS7); Gebiet.entschluessele liest es
static func verschluessele(d: PackedByteArray) -> PackedByteArray:
	var b := d.duplicate()
	var pad := 16 - b.size() % 16
	for i in pad: b.append(pad)
	var iv := Crypto.new().generate_random_bytes(16)
	var aes := AESContext.new()
	aes.start(AESContext.MODE_CBC_ENCRYPT, Schluessel.KAUF.hex_decode(), iv)
	var e := aes.update(b)
	aes.finish()
	return "BKV1".to_ascii_buffer() + iv + e


## die gepackten Bilder zur Quelle (Größe roh_groesse); [] wenn keine da sind oder sie nicht zur Quelle passen. Einträge null: roh lassen
static func lies(quelle: String, roh_groesse: int) -> Array:
	if aus or not FileAccess.file_exists(quelle + ENDUNG): return []
	var d := Gebiet.entschluessele(FileAccess.get_file_as_bytes(quelle + ENDUNG), quelle + ENDUNG)
	if d.size() < 16 or d.slice(0, 4).get_string_from_ascii() != KENNUNG: return []
	var sp := StreamPeerBuffer.new()
	sp.data_array = d
	sp.seek(4)
	if sp.get_u64() != roh_groesse:
		push_warning("Bildlager: %s passt nicht zur Quelle" % (quelle + ENDUNG))
		return []
	var n := sp.get_u32()
	var aus_: Array = []
	for i in n:
		if sp.get_u32() == 0:
			aus_.append(null)
			continue
		var w := sp.get_u32(); var h := sp.get_u32()
		var fmt := sp.get_u32(); var mip := sp.get_u8() == 1
		var daten: PackedByteArray = sp.get_data(sp.get_u32())[1]
		aus_.append([w, h, Image.create_from_data(w, h, mip, fmt as Image.Format, daten)])
	return aus_


## Gebiet.bild, Kampfort._picture: Bild aus einer .bild (PNG); gepackt, wenn es passt, sonst roh mit Mipmaps (wie bisher)
static func png(quelle: String, weg: String) -> ImageTexture:
	if not FileAccess.file_exists(quelle): return null
	var roh := FileAccess.get_file_as_bytes(quelle)
	var g := lies(quelle, roh.size())
	var t: ImageTexture = null
	if g.size() == 1 and g[0] != null:
		t = ImageTexture.create_from_image(g[0][2])
	else:
		var img := Image.new()
		if roh.is_empty() or img.load_png_from_buffer(roh) != OK: return null
		if not img.has_mipmaps(): img.generate_mipmaps()
		t = ImageTexture.create_from_image(img)
	melde(weg, t)
	return t


## Gebiet.lade_glb, ModellSpeicher.lade_neu: nach append_from_buffer die Bilder des glTF gegen die gepackten tauschen (an Ort und
## Stelle, die Stoffe zeigen schon auf diese Bilder); Bilder mit anderen Maßen bleiben roh
static func gltf(st: GLTFState, quelle: String, roh_groesse: int, weg: String) -> void:
	var g := lies(quelle, roh_groesse)
	var bilder := st.get_images()
	for i in bilder.size():
		var t := bilder[i] as ImageTexture
		if t == null: continue
		if i < g.size() and g[i] != null and int(g[i][0]) == t.get_width() and int(g[i][1]) == t.get_height():
			t.set_image(g[i][2])
			t.set_meta("bildlager", true)
		melde(weg, t)
