class_name BildTeiler extends GLTFDocumentExtension
## 2086 (c) (leute_laden_2086, Stand 76ce496d5: „glTF lesen“ 120–300 ms je Person, gut die Hälfte ihrer Bauzeit): jede Kaufperson
## (held_L_<id>_<M|W>.bin) trägt 5–6 PNG (3,4–5 MB) im glTF, davon 3–4 bei allen gleich (Haar, Auge, Ranger, Haut); GLTFDocument
## entpackte und lud sie je Person neu. Jetzt erkennt BildTeiler ein schon geladenes Bild an seinen Bytes (MD5) und gibt dem glTF
## ein Bild aus einem Punkt statt es zu entpacken; ModellSpeicher setzt danach in die Stoffe das geteilte Bild (dieselben Bytes,
## also dasselbe Bild). Gebiet.mip findet es dann auch schon mit Mipmaps (gleiche Kennung). Nur in ModellSpeicher.lade_neu an.

static var an := false
static var _bilder := {}            # MD5 der Bytes -> Texture2D
static var _ich: BildTeiler
static var _punkt: Image
const DATEN := &"bildteiler_md5"    # je GLTFState: MD5 je Bild in der Reihenfolge der Bilder
const GRENZE := 96                  # Bilder höchstens; nur ungenutzte (nur hier gehalten) gehen


static func anmelden() -> void:
	if _ich: return
	_ich = BildTeiler.new()
	_punkt = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	GLTFDocument.register_gltf_document_extension(_ich, true)


func _parse_image_data(state: GLTFState, image_data: PackedByteArray, _mime_type: String, ret_image: Image) -> Error:
	# Samuel: nebenher (Vorlader) nur die Kennung merken und immer entpacken; teile() im Hauptfaden tauscht danach
	var nebenher := OS.get_thread_caller_id() != OS.get_main_thread_id()
	if not an and not nebenher: return OK
	var hc := HashingContext.new()
	hc.start(HashingContext.HASH_MD5)
	hc.update(image_data)
	var k := hc.finish().hex_encode()
	var l: Array = state.get_additional_data(DATEN) if state.get_additional_data(DATEN) is Array else []
	l.append(k)
	state.set_additional_data(DATEN, l)
	if not nebenher and _bilder.has(k): ret_image.copy_from(_punkt)   # schon geladen: nicht entpacken
	return OK


## nach append_from_buffer: geteilte Bilder in die Stoffe, neue merken
static func teile(st: GLTFState) -> void:
	var l: Array = st.get_additional_data(DATEN) if st.get_additional_data(DATEN) is Array else []
	var bilder := st.get_images()
	if l.size() != bilder.size(): return
	var tausch := {}
	for i in l.size():
		if bilder[i] == null: continue
		if _bilder.has(l[i]): tausch[bilder[i]] = _bilder[l[i]]
		else: _bilder[l[i]] = bilder[i]
	if not tausch.is_empty():
		for m in st.get_materials():
			if not m is BaseMaterial3D: continue
			for s in BaseMaterial3D.TEXTURE_MAX:
				var t: Texture2D = (m as BaseMaterial3D).get_texture(s)
				if t and tausch.has(t): (m as BaseMaterial3D).set_texture(s, tausch[t])
		var neu: Array[Texture2D] = []
		for b in bilder: neu.append(tausch.get(b, b))
		st.set_images(neu)
	if _bilder.size() > GRENZE:
		for k in _bilder.keys():
			if (_bilder[k] as Texture2D).get_reference_count() <= 1: _bilder.erase(k)
