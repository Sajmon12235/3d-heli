extends SceneTree
# Buduje podłoże plansz z narzedzia/uklad.json: grafika/teren<n>.scn, siatka pocięta na kwadraty, żeby rysować tylko widoczne.
# godot --headless --path godot -s narzedzia/teren.gd
const BARWY := [
	{"a": "d6ab76", "b": "bd8b5a", "deep": "ae774b", "droga": "c39a66", "id": 1, "strefy": {"#dcb07a": ["cfa873", 13], "#755a50": ["686059", 3], "#f3dfb6": ["e9e0c6", 8], "#8f9a4c": ["", 0], "#d8b77c": ["", 0], "#2f9d9b": ["", 0], "#1b7d86": ["1f6f78", 9]}},
	{"a": "71943f", "b": "527a33", "deep": "41682f", "droga": "8b6b48", "id": 2, "strefy": {"#a58a5c": ["94794f", 13], "#83654a": ["80603f", 4], "#6b5039": ["", 0], "#3f7a3a": ["", 0], "#8a7a4c": ["", 0], "#2f8f80": ["", 0], "#1c6a68": ["1d5f5c", 9]}},
	{"a": "8b9a66", "b": "74885a", "deep": "6d7d5a", "droga": "a89c80", "id": 2, "strefy": {"#c3bdad": ["a39e93", 6], "#4b4e54": ["53565b", 3], "#f1ead2": ["e8e5da", 8], "#aaa695": ["8f8b80", 6], "#6fa04c": ["66913f", 10], "#d3c49c": ["c4b48c", 11], "#5c9443": ["57893c", 10], "#68a24d": ["649a45", 10], "#f4f1dd": ["efeee6", 8], "#5f9a48": ["", 0], "#cdbf98": ["", 0], "#3f9fae": ["", 0], "#2a7f95": ["2a6f82", 9]}},
	{"a": "7f9455", "b": "6b8149", "deep": "627a46", "droga": "a89c80", "id": 2, "strefy": {"#7d8281": ["7b7f7f", 12], "#4a4e54": ["4d5157", 12], "#f1efe6": ["f0efe9", 8], "#efb13d": ["e3a93f", 8], "#33373b": ["34373a", 15], "#8f9497": ["7f8486", 7], "#5b5f63": ["5d6164", 3], "#a9adab": ["989c9a", 7], "#8d9290": ["", 0]}}]
var kw := {}; var U: Dictionary
func _init() -> void:
	U = JSON.parse_string(FileAccess.get_file_as_string("res://narzedzia/uklad.json"))
	for w in 4: plansza(w)
	quit()
func brzeg(x: float) -> float: var q := clampf((x + 260) / 2, 0, 259.99); var i := int(q); return lerpf(U.coast[i], U.coast[i + 1], q - i)
func t3(p: Array, uv: Array, k: Array, n := [Vector3.UP, Vector3.UP, Vector3.UP]) -> void:
	var s: Vector3 = (p[0] + p[1] + p[2]) / 3; var kl := Vector2i(floori((s.x + 260) / 65), floori((s.z + 800) / 50)); if not kw.has(kl): kw[kl] = []
	if (p[1] - p[0]).cross(p[2] - p[0]).y > 0: p = [p[0], p[2], p[1]]; uv = [uv[0], uv[2], uv[1]]; k = [k[0], k[2], k[1]]; n = [n[0], n[2], n[1]]
	kw[kl].append([p, uv, k, n])
func barwa(h: String, id: int) -> Color: var c := Color(h); c.a = id / 16.0; return c
func pas(a: Vector2, b: Vector2, sz: float, y: float, k: Color, bezkraw := false) -> void:
	var d := (b - a); var L := d.length(); var n := Vector2(-d.y, d.x) / L * sz / 2; var v := -1.0 if bezkraw else 0.0; var ile := maxi(1, roundi(L / 24))
	for i in ile:
		var p := a + d * i / ile; var q := a + d * (i + 1) / ile; var l := [Vector3(p.x + n.x, y, p.y + n.y), Vector3(p.x - n.x, y, p.y - n.y), Vector3(q.x - n.x, y, q.y - n.y), Vector3(q.x + n.x, y, q.y + n.y)]; var uv := [Vector2(0, v), Vector2(1, v), Vector2(1, v), Vector2(0, v)]
		t3([l[0], l[1], l[2]], [uv[0], uv[1], uv[2]], [k, k, k]); t3([l[0], l[2], l[3]], [uv[0], uv[2], uv[3]], [k, k, k])
func kolo(o: Vector2, r: float, y: float, k: Color, obwod := Callable()) -> void: # UV.x: 0,5 w środku, 0 na brzegu
	var n := 24; var sr := .14 if k.a < .27 and k.a > .22 else .4
	for i in n:
		var a := TAU * i / n; var b := TAU * (i + 1) / n; t3([Vector3(o.x, y, o.y), Vector3(o.x + cos(a) * r, y, o.y + sin(a) * r), Vector3(o.x + cos(b) * r, y, o.y + sin(b) * r)], [Vector2(sr, -1), Vector2(sr, -1), Vector2(sr, -1)], [k, k, k])
func jezioro(o: Vector2, r: float, y: float, k: Color) -> void:
	var P := [[0.0, 0.0], [.56, .3], [.76, .66], [.86, .8], [1.03, 1.0]]
	var f := func(i: int, u: float) -> Vector3: var a := TAU * (i % 48) / 48; var q := r * (1 + .13 * sin(a * 3 + 1) + .07 * sin(a * 2)) * u; return Vector3(o.x + cos(a) * q, y, o.y + sin(a) * q)
	for i in 48: for j in 4:
		var a: Array = P[j]; var b: Array = P[j + 1]; t3([f.call(i, a[0]), f.call(i, b[0]), f.call(i + 1, b[0])], [Vector2(a[1], 0), Vector2(b[1], 0), Vector2(b[1], 0)], [k, k, k]); if j: t3([f.call(i, a[0]), f.call(i + 1, b[0]), f.call(i + 1, a[0])], [Vector2(a[1], 0), Vector2(b[1], 0), Vector2(a[1], 0)], [k, k, k])
func rzeka(l: Array, y: float, k: Color) -> void: # wstęga z łagodnymi zakrętami
	var p: Array[Vector2] = []; for q in l: p.append(Vector2(q[0], q[1]))
	var g: Array[Vector2] = [p[0]]
	for i in range(1, p.size() - 1): # zaokrąglone naroża, środek zostaje blisko dawnego koryta
		var a := p[i] + (p[i - 1] - p[i]).normalized() * minf(5, p[i].distance_to(p[i - 1]) * .4); var b := p[i] + (p[i + 1] - p[i]).normalized() * minf(5, p[i].distance_to(p[i + 1]) * .4); for j in 7: var u := j / 6.0; g.append(a.lerp(p[i], u).lerp(p[i].lerp(b, u), u))
	g.append(p[-1]); var P := [[-8.6, 1.0], [-7, .82], [-5.75, .68], [0.0, 0.0], [5.75, .68], [7, .82], [8.6, 1.0]]; var pr := []
	for i in g.size(): var t := (g[mini(i + 1, g.size() - 1)] - g[maxi(i - 1, 0)]).normalized(); var n := Vector2(-t.y, t.x); pr.append(P.map(func(q): return Vector3(g[i].x + n.x * q[0], y, g[i].y + n.y * q[0])))
	for i in g.size() - 1: for j in 6: var A := Vector2(P[j][1], 0); var B := Vector2(P[j + 1][1], 0); t3([pr[i][j], pr[i][j + 1], pr[i + 1][j + 1]], [A, B, B], [k, k, k]); t3([pr[i][j], pr[i + 1][j + 1], pr[i + 1][j]], [A, B, A], [k, k, k])
func plansza(w: int) -> void:
	kw = {}; var T: Dictionary = BARWY[w]; var a := Color(T.a); var b := Color(T.b); var g := Color(T.deep)
	var pk := func(i: int, j: int) -> Array: # punkt siatki co 5 jednostek
		var x := -260.0 + i * 5; var z := -800.0 + j * 5; var n := .5 + .28 * sin(x * .06 + sin(z * .045) * 2) + .24 * sin(z * .09 - x * .03); var c := a.lerp(b, clampf(n, 0, 1)).lerp(g, clampf((-z - 90) / 380, 0, 1) * .6); var o := z - brzeg(x); c.a = T.id / 16.0
		return [Vector3(x, -minf(9, o * .28) if o > 0 else 0.0, z), Vector2(clampf((o + 12) / 12, 0, 1), 0), c]
	for j in 202: for i in 104:
		var q := [pk.call(i, j), pk.call(i + 1, j), pk.call(i + 1, j + 1), pk.call(i, j + 1)]; for t in [[0, 1, 2], [0, 2, 3]]: t3(t.map(func(e): return q[e][0]), t.map(func(e): return q[e][1]), t.map(func(e): return q[e][2]))
	for f in U.fl:
		if int(f[0]) != w: continue
		if f[1] == "s":
			var s: Array = T.strefy[f[8]]; if s[0] == "" or s[1] == 9: continue
			pas(Vector2(f[2], f[3]), Vector2(f[4], f[5]), f[6], f[7], barwa(s[0], s[1]), f[6] > 13 or absf(f[7] - .03) < .001 and w == 2)
		elif f[1] == "d":
			if f[4] == null or T.strefy[f[4]][0] == "" or T.strefy[f[4]][1] == 9: continue
			var s: Array = T.strefy[f[4]]; kolo(Vector2(f[5], f[7]), f[2], f[6], barwa(s[0], s[1]))
		elif T.strefy[f[6]][1] == 9: jezioro(Vector2(f[2], f[3]), 11, .045 if w == 2 else .034, barwa(T.strefy[f[6]][0], 9))
	for l in U.w[w].river: rzeka(l, .034, barwa("1d5f5c", 9))
	var siatki := []; var suma := 0;
	for kl in kw:
		var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); for q in kw[kl]: for i in 3: t.set_uv(q[1][i]); t.set_color(q[2][i]); t.set_normal(q[3][i]); t.add_vertex(q[0][i])
		t.index(); siatki.append(t.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)); suma += kw[kl].size()
	var ps := PackedScene.new(); var k := Node3D.new(); k.name = "Teren"
	for i in siatki.size(): var m := MeshInstance3D.new(); m.mesh = siatki[i]; m.name = "t%d" % i; k.add_child(m); m.owner = k
	ps.pack(k); ResourceSaver.save(ps, "res://grafika/teren%d.scn" % w, ResourceSaver.FLAG_COMPRESS); print("teren", w, ": ", siatki.size(), " kwadratów, ", suma, " trójkątów"); k.free()
