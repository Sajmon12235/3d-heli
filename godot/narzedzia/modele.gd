extends SceneTree
# Zamienia modele wyeksportowane z Heli Attack (models.bytes) na siatki Godota w katalogu modele/
# godot --headless --path godot -s narzedzia/modele.gd -- /ścieżka/models.bytes
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ)
	for k in f.get_32():
		var nazwa := f.get_buffer(f.get_8()).get_string_from_ascii()
		var vc := f.get_32()
		var ic := f.get_32()
		var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var t := PackedInt32Array()
		for i in vc:
			v.append(Vector3(f.get_float(), f.get_float(), -f.get_float()))
			n.append(Vector3(f.get_float(), f.get_float(), -f.get_float()))
			c.append(Color8(f.get_8(), f.get_8(), f.get_8(), f.get_8()))
		for i in ic: t.append(f.get_32())
		var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = t
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		ResourceSaver.save(m, "res://modele/%s.res" % nazwa, ResourceSaver.FLAG_COMPRESS)
	quit()
