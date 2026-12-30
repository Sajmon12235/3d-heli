extends SceneTree
# Wspólne klocki do budowania modeli w grafika/: gładkie kadłuby z tabel przekrojów, płaty, bryły obrotowe, pręty, koła.
# Dziób patrzy w +z. Używają tego samolot.gd, smiglowce.gd i okret.gd.

# trójkąty jednej siatki; każda część jest wygładzana osobno, krawędzie ostrzejsze niż 40 stopni zostają ostre
var tr: Array = []; var szklo: Array = []; var mniej := 1.0; var prog := .766; var tf := Transform3D.IDENTITY # tf przesuwa i obraca kolejne części
func czesc(t: Array, na_zewnatrz := true) -> void: # t: [a, b, c, kolor]
	var s := Vector3.ZERO; for q in t: s += q[0] + q[1] + q[2]
	s /= t.size() * 3.0; var obj := 0.0; for q in t: obj += (q[0] - s).dot((q[1] - s).cross(q[2] - s))
	dodaj(t, na_zewnatrz and obj > 0) # przód ściany w Godocie jest zgodny z ruchem wskazówek zegara
func latka(t: Array, kier: Vector3) -> void: # płat na powierzchni, zwrócony w stronę kier
	var n := Vector3.ZERO; for q in t: n += (q[1] - q[0]).cross(q[2] - q[0])
	dodaj(t, n.dot(kier) > 0)
func dodaj(t: Array, odwroc: bool) -> void:
	var wpis := {}; var l := []
	for q in t:
		var a: Vector3 = tf * q[0]; var b: Vector3 = tf * (q[2] if odwroc else q[1]); var c: Vector3 = tf * (q[1] if odwroc else q[2]); var n := (c - a).cross(b - a); if n.length() < 1e-7: continue
		l.append([a, b, c, n, q[3]]); for v in [a, b, c]: var k := Vector3i((v * 900).round()); if not wpis.has(k): wpis[k] = []
		for v in [a, b, c]: wpis[Vector3i((v * 900).round())].append(n)
	for q in l:
		var nn := []; var m: Vector3 = q[3].normalized()
		for i in 3:
			var s := Vector3.ZERO; for n in wpis[Vector3i((q[i] * 900).round())]: if n.normalized().dot(m) > prog: s += n
			nn.append(s.normalized())
		if q[4] == "szklo": szklo.append([q[0], q[1], q[2], nn, Color.WHITE]) # osobna siatka z materiałem szkła
		else: tr.append([q[0], q[1], q[2], nn, Color(q[4])])
func zapisz(nazwa: String) -> void: # szyby trafiają do <nazwa>_s.res
	siatka(nazwa, tr); if szklo.size(): siatka(nazwa + "_s", szklo)
	tr = []; szklo = []
func siatka(nazwa: String, l: Array) -> void:
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in l: for i in 3: t.set_color(q[4]); t.set_normal(q[3][i]); t.add_vertex(q[i])
	t.index(); var m := t.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); print(nazwa, ": ", l.size(), " trójkątów, ", m.get_aabb()); ResourceSaver.save(m, "res://grafika/%s.res" % nazwa, ResourceSaver.FLAG_COMPRESS)

# ---------- kadłuby z tabeli przekrojów ----------
func z_tabeli(t: Array, z: float) -> Array: # gładkie przejście między wierszami tabeli
	for i in t.size() - 1:
		if z >= t[i + 1][0]:
			var a: Array = t[maxi(i - 1, 0)]; var b: Array = t[i]; var c: Array = t[i + 1]; var d: Array = t[mini(i + 2, t.size() - 1)]; var u: float = clampf((b[0] - z) / (b[0] - c[0]), 0, 1); var w := []
			for k in range(1, b.size()):
				var sk: float = (c[k] - b[k]); var h: float = b[0] - c[0]; var m0: float = 0.0 if i == 0 else mono(a[k], b[k], c[k], a[0] - b[0], h) * h; var m1: float = 0.0 if i + 2 >= t.size() else mono(b[k], c[k], d[k], h, c[0] - d[0]) * h
				if i == 0: m0 = sk * 1.6
				if i + 2 >= t.size(): m1 = sk
				w.append(b[k] + m0 * u + (3 * sk - 2 * m0 - m1) * u * u + (m0 + m1 - 2 * sk) * u * u * u)
			return w
	return t[-1].slice(1)
func mono(a: float, b: float, c: float, h0: float, h1: float) -> float: var s0 := (b - a) / h0; var s1 := (c - b) / h1; return 0.0 if s0 * s1 <= 0 else 2 * s0 * s1 / (s0 + s1)
# Wiersz tabeli: [z, środek y, pół szerokości, góra, dół, wykładnik] (2 = elipsa, więcej = pudełko) albo kanciasty [z, pół szerokości, dół, krawędź, góra].
# st to miejsce na obwodzie: -90 spód, 0 burta, 90 grzbiet.
func pkt(T: Array, z: float, st: float, odst := 0.0) -> Vector3:
	var k := z_tabeli(T, z)
	if k.size() == 5:
		var a := deg_to_rad(st); var cx := maxf(cos(a), 0); var sy := sin(a); var h: float = k[2] if sy > 0 else k[3]; var p: float = k[4]
		var r: float = pow(pow(cx / k[1], p) + pow(absf(sy) / h, p), -1 / p); return Vector3(cx * (r + odst), k[0] + sy * (r + odst), z)
	var w: float = k[0]; var P := [[-90.0, Vector2(0, k[1])], [-50.0, Vector2(w * .55, k[1])], [0.0, Vector2(w, k[2])], [50.0, Vector2(w * .5, k[3])], [90.0, Vector2(0, k[3])]]
	for i in 4:
		if st <= P[i + 1][0]: var u: float = (st - P[i][0]) / (P[i + 1][0] - P[i][0]); var q: Vector2 = P[i][1].lerp(P[i + 1][1], u); var d: Vector2 = (P[i + 1][1] - P[i][1]).normalized(); q += Vector2(d.y, -d.x) * odst; return Vector3(maxf(q.x, 0), q.y, z)
	return Vector3(0, k[3], z)
func bryla(T: Array, kolor, o := Vector3.ZERO, gest := .14, ob := 12) -> void: # kolor: napis albo funkcja (z, st)
	var zz := []
	for i in T.size() - 1:
		var a: float = T[i][0]; var b: float = T[i + 1][0]; var n := clampi(ceili((a - b) / gest * mniej), 1, 14); for j in n: zz.append(lerpf(a, b, float(j) / n))
	zz.append(T[-1][0]); var st := []
	if T[0].size() == 5: st = [-90, -50, -25, 0, 25, 50, 90]
	else:
		if mniej < 1: ob = 8
		for i in ob + 1: st.append(-90 + 180.0 * i / ob)
	var t := []; var m := st.size()
	for i in zz.size() - 1: for j in m - 1: for s in [1, -1]:
		var sk := Vector3(s, 1, 1); var a := pkt(T, zz[i], st[j]) * sk + o; var b := pkt(T, zz[i], st[j + 1]) * sk + o; var c := pkt(T, zz[i + 1], st[j + 1]) * sk + o; var d := pkt(T, zz[i + 1], st[j]) * sk + o
		var k: String = kolor.call((zz[i] + zz[i + 1]) / 2, (st[j] + st[j + 1]) / 2) if kolor is Callable else kolor
		if k == "": continue # otwór
		if s > 0: t.append_array([[a, b, c, k], [a, c, d, k]])
		else: t.append_array([[a, c, b, k], [a, d, c, k]])
	for e in [0, zz.size() - 1]: # denka
		var sr := Vector3.ZERO; for j in m: sr.y += pkt(T, zz[e], st[j]).y / m
		sr.z = zz[e]; sr += o; for j in m - 1: for s in [1, -1]: var a := pkt(T, zz[e], st[j]) * Vector3(s, 1, 1) + o; var b := pkt(T, zz[e], st[j + 1]) * Vector3(s, 1, 1) + o; var k: String = kolor.call(zz[e], st[j]) if kolor is Callable else kolor; if k: t.append([sr, a, b, k] if (s > 0) != (e == 0) else [sr, b, a, k])
	czesc(t)
func naklejka(T: Array, z0: float, z1: float, dol, gora, kolor: String, odst := .012, o := Vector3.ZERO, strony := [1, -1]) -> void: # płat dokładnie po krzywiźnie bryły
	var nz := maxi(1, ceili(absf(z0 - z1) / .16)); var na := maxi(1, ceili(absf((gora.call(.5) if gora is Callable else gora) - (dol.call(.5) if dol is Callable else dol)) / 12.0))
	for s in strony:
		var t := []; var sr := Vector3.ZERO; var n := 0
		for i in nz: for j in na:
			var q := []; for e in [[0, 0], [0, 1], [1, 1], [1, 0]]:
				var u: float = float(i + e[0]) / nz; var z := lerpf(z0, z1, u); var a: float = dol.call(u) if dol is Callable else dol; var b: float = gora.call(u) if gora is Callable else gora; q.append(pkt(T, z, lerpf(a, b, float(j + e[1]) / na), odst) * Vector3(s, 1, 1) + o)
			t.append([q[0], q[1], q[2], kolor]); t.append([q[0], q[2], q[3], kolor]); sr += q[0]; n += 1
		var k := z_tabeli(T, (z0 + z1) / 2); latka(t, sr / n - o - Vector3(0, k[0] if k.size() == 5 else k[2], (z0 + z1) / 2) + Vector3(0, .001, 0))
func szyba(T: Array, z0: float, z1: float, a0, a1, o := Vector3.ZERO, strony := [1, -1]) -> void: # tafla szkła w ciemnej uszczelce
	var g := func(a, d: float): return (func(u): return a.call(u) + d) if a is Callable else a + d
	naklejka(T, z0 + .022, z1 - .022, g.call(a0, -2.0), g.call(a1, 2.0), "191c1d", .019, o, strony); naklejka(T, z0, z1, a0, a1, "szklo", .027, o, strony)

func sciana(p: Array, kolor: String, kier: Vector3) -> void: latka([[p[0], p[1], p[2], kolor], [p[0], p[2], p[3], kolor]], kier)
func tafla(p: Array, kier: Vector3, rama := .045, blacha := "6b6350") -> void: # płaska szyba w ramie: blacha, uszczelka i szkło
	sciana(p, blacha, kier); var n: Vector3 = (p[2] - p[0]).cross(p[3] - p[1]).normalized(); n *= signf(n.dot(kier))
	for q in [[rama - .016, "191c1d", .006], [rama, "szklo", .014]]:
		var w := []; for i in 4: var a: Vector3 = (p[(i + 1) % 4] - p[i]); var b: Vector3 = (p[(i + 3) % 4] - p[i]); var si := maxf(a.normalized().cross(b.normalized()).length(), .3); w.append(p[i] + (a.normalized() + b.normalized()) * q[0] / si + n * q[2])
		sciana(w, q[1], kier)

# ---------- płaty ----------
const PROFIL := [[0, 0], [.012, .2], [.05, .36], [.13, .47], [.28, .5], [.48, .43], [.7, .27], [.72, .255], [1, .025]]
# przekroje: [natarcie, cięciwa, grubość, kierunek grubości]
func plat(pr: Array, kolor: Callable, dno := .8) -> void:
	var obw := []; for i in PROFIL.size(): obw.append([PROFIL[i][0], PROFIL[i][1], i])
	for i in range(PROFIL.size() - 1, 0, -1): obw.append([PROFIL[i][0], -PROFIL[i][1] * dno, i])
	var p := []; for q in pr: var w := []; for o in obw: w.append(q[0] + Vector3(0, 0, -o[0] * q[1]) + q[3] * o[1] * q[2] * 2); p.append(w)
	var t := []; var n := obw.size()
	for i in p.size() - 1: for j in n:
		var j2 := (j + 1) % n; var k: String = kolor.call(i, mini(obw[j][2], obw[j2][2]), j < PROFIL.size() - 1); t.append([p[i][j], p[i][j2], p[i + 1][j2], k]); t.append([p[i][j], p[i + 1][j2], p[i + 1][j], k])
	for e in [[0, true], [p.size() - 1, false]]:
		var s := Vector3.ZERO; for v in p[e[0]]: s += v / n
		for j in n: var a: Vector3 = p[e[0]][j]; var b: Vector3 = p[e[0]][(j + 1) % n]; var k: String = kolor.call(mini(e[0], p.size() - 2), 4, true); t.append([s, b, a, k] if e[1] else [s, a, b, k])
	czesc(t)
func pletwa(l: Array, kolor, x := 0.0, pochyl := 0.0) -> void: plat(l.map(func(q): return [Vector3(x + pochyl * (q[0] - l[0][0]), q[0], q[1]), q[2], q[3], Vector3.RIGHT]), kolor if kolor is Callable else func(_i, j, _g): return kolor if j < 6 else Color(kolor).darkened(.12).to_html(false), 1.0) # pionowa: [y, natarcie z, cięciwa, grubość]
func poziomy(l: Array, kolor) -> void: # poziome, po obu stronach: [x, y, natarcie z, cięciwa, grubość]
	for s in [1, -1]: plat(l.map(func(q): return [Vector3(s * q[0], q[1], q[2]), q[3], q[4], Vector3.UP]), kolor if kolor is Callable else func(_i, j, _g): return kolor if j < 6 else Color(kolor).darkened(.12).to_html(false), 1.0)

# ---------- bryły obrotowe ----------
func toczone(pr: Array, o: Vector3, n: int, skala := Vector3.ONE, os := Basis.IDENTITY) -> void: # profil [z, r, kolor odcinka], oś z
	var t := []; n = maxi(4, roundi(n * mniej))
	for i in pr.size() - 1: for j in n:
		var q := []; for e in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]: var a: float = TAU * (e[1] % n) / n; q.append(o + os * (Vector3(cos(a) * pr[e[0]][1], sin(a) * pr[e[0]][1], pr[e[0]][0]) * skala if skala != Vector3.ONE else Vector3(cos(a) * pr[e[0]][1], sin(a) * pr[e[0]][1], pr[e[0]][0])))
		t.append([q[0], q[1], q[2], pr[i][2]]); t.append([q[0], q[2], q[3], pr[i][2]])
	dodaj(t, pr[0][0] < pr[-1][0] if absf(pr[0][0] - pr[-1][0]) > 1e-4 else false)
func pret(a: Vector3, b: Vector3, r: float, k: String, n := 8) -> void: var d := b - a; var z := d.normalized(); var x := (Vector3.UP if absf(z.y) < .9 else Vector3.RIGHT).cross(z).normalized(); toczone([[d.length(), r, k], [0, r, k]] if r <= .035 else [[d.length(), .001, k], [d.length(), r, k], [0, r, k], [0, .001, k]], a, n, Vector3.ONE, Basis(x, z.cross(x), z))
func klocek(o: Vector3, w: Vector3, k: String, b := Basis.IDENTITY) -> void:
	var t := []; var h := w / 2
	for i in 3: for s in [1, -1]:
		var n := Vector3.ZERO; n[i] = s; var u := Vector3.ZERO; u[(i + 1) % 3] = 1; var v := Vector3.ZERO; v[(i + 2) % 3] = s; var p := [n - u - v, n + u - v, n + u + v, n - u + v].map(func(q): return o + b * (q * h)); t.append([p[0], p[1], p[2], k]); t.append([p[0], p[2], p[3], k])
	czesc(t)
func kolo(o: Vector3, r: float, w: float, felga := "b9bfc3", opona := "1e2123") -> void: toczone([[w / 2 - .1 * w, .001, felga], [w / 2 - .1 * w, r * .5, felga], [w / 2, r * .56, opona], [w / 2, r * .86, opona], [w * .28, r, opona], [-w * .28, r, opona], [-w / 2, r * .86, opona], [-w / 2, r * .56, felga], [-w * .4, r * .5, felga], [-w * .4, .001, felga]], o, 16, Vector3.ONE, Basis(Vector3.UP, PI / 2))
func pion(pr: Array, o: Vector3, n := 14, sk := Vector3.ONE) -> void: toczone(pr, o, n, sk, Basis(Vector3.RIGHT, -PI / 2)) # bryła obrotowa stojąca: [y, r, kolor] od góry w dół
func kula(o: Vector3, r: float, k: String, n := 12) -> void: var p := []; for i in 9: var a := PI * i / 8; p.append([cos(a) * r, maxf(sin(a) * r, .001), k]); toczone(p, o, n)
func rura(p: Array, r: float, k: String, n := 8) -> void: # rura przez kolejne punkty
	for i in p.size() - 1: pret(p[i], p[i + 1], r, k, n)
	for i in range(1, p.size() - 1): kula(p[i], r * 1.0, k, n)
