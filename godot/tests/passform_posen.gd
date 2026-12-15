# Heinrich (14.12., Probe „neuer Umhang, Gewichte gegen die Messung“): schreibt, was passform_mess.gd rechnet, in Dateien, damit ein
# Werkzeug außerhalb des Spiels die Haut nachrechnen kann: das Netz der Figur (Ecken, Normalen, Dreiecke, Lagen, Knochen, Gewichte,
# Bindung) und je Bild die Knochenlagen. Kein Test (Ende immer 0). Gleiche Schalter wie passform_mess.gd, dazu --aus=<Ordner>.
# Run: godot --headless --path godot -s res://tests/passform_posen.gd -- --volk=HUMAN --statur=normal --g=m --aus=/tmp/posen
extends "res://tests/passform_mess.gd"

var _n := 0
var _f: FileAccess = null

func _haut(netz: Dictionary, posen: Array) -> Array:
	var aus := _arg("aus", "")
	if aus != "":
		if _n == 0:
			DirAccess.make_dir_recursive_absolute(aus)
			var sk := Gebiet.finde(root, "Skeleton3D") as Skeleton3D
			var kn := []; var el := []
			for i in sk.get_bone_count():
				kn.append(sk.get_bone_name(i)); el.append(sk.get_bone_parent(i))
			var teile := []
			var bs_alle := PackedInt32Array(); var ws_alle := PackedFloat32Array(); var bp_alle := PackedFloat32Array()
			for tl in netz["teile"]:
				var bb: PackedInt32Array = tl[5]
				teile.append({"b0": tl[0], "anz": tl[1], "n": tl[4], "bb": Array(bb), "bs_ab": bs_alle.size(), "bp_ab": bp_alle.size() / 12})
				bs_alle.append_array(PackedInt32Array(tl[2])); ws_alle.append_array(PackedFloat32Array(tl[3]))
				for t in tl[6]: bp_alle.append_array(_t12(t))
			_roh(aus + "/V.f32", _v3(netz["V"])); _roh(aus + "/N.f32", _v3(netz["N"]))
			_roh(aus + "/tri.i32", (netz["tri"] as PackedInt32Array).to_byte_array())
			_roh(aus + "/lage.i32", (netz["lage"] as PackedInt32Array).to_byte_array())
			_roh(aus + "/rand.i32", (netz["rand"] as PackedInt32Array).to_byte_array())
			_roh(aus + "/bs.i32", bs_alle.to_byte_array()); _roh(aus + "/ws.f32", ws_alle.to_byte_array()); _roh(aus + "/bp.f32", bp_alle.to_byte_array())
			var j := FileAccess.open(aus + "/netz.json", FileAccess.WRITE)
			j.store_string(JSON.stringify({"lname": netz["lname"], "teile": teile, "knochen": kn, "eltern": el}))
			j.close()
			_f = FileAccess.open(aus + "/posen.f32", FileAccess.WRITE)
		var p := PackedFloat32Array()
		for t in posen: p.append_array(_t12(t))
		_f.store_buffer(p.to_byte_array()); _f.flush()
		_n += 1
	return super(netz, posen)

func _t12(t: Transform3D) -> PackedFloat32Array:
	return PackedFloat32Array([t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z])

func _v3(v: PackedVector3Array) -> PackedByteArray:
	var p := PackedFloat32Array(); p.resize(v.size() * 3)
	for i in v.size():
		p[i * 3] = v[i].x; p[i * 3 + 1] = v[i].y; p[i * 3 + 2] = v[i].z
	return p.to_byte_array()

func _roh(pfad: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(pfad, FileAccess.WRITE)
	f.store_buffer(b); f.close()
