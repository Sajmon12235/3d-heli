extends SceneTree
# Buduje samolot z misji Air Force Down: grafika/samolot.res, samolot_wentylator.res i samolot_podwozie.res
# godot --headless --path godot -s narzedzia/samolot.gd
# Dziób patrzy w +z, koła stoją na y = 0. Wymiary zgadzają się z polem trafienia w zasady.gd (w_samolot).
const BIEL := "f4f6f5"; const SPOD := "a9bcc8"; const GRANAT := "1f3f6b"; const ZLOTO := "dba53a"; const SKRZYDLO := "dde2e5"; const KLAPY := "bfc7cc"; const METAL := "c4cace"; const CIEMNY := "1b2024"; const SZYBA := "1c2c38"; const STAL := "8a9298"; const OPONA := "1e2123"

# trójkąty jednej siatki; każda część jest wygładzana osobno, krawędzie ostrzejsze niż 40 stopni zostają ostre
var tr: Array = []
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
		var a: Vector3 = q[0]; var b: Vector3 = q[2] if odwroc else q[1]; var c: Vector3 = q[1] if odwroc else q[2]; var n := (c - a).cross(b - a); if n.length() < 1e-7: continue
		l.append([a, b, c, n, q[3]]); for v in [a, b, c]: var k := Vector3i((v * 500).round()); if not wpis.has(k): wpis[k] = []
		for v in [a, b, c]: wpis[Vector3i((v * 500).round())].append(n)
	for q in l:
		var nn := []; var m: Vector3 = q[3].normalized()
		for i in 3:
			var s := Vector3.ZERO; for n in wpis[Vector3i((q[i] * 500).round())]: if n.normalized().dot(m) > .766: s += n
			nn.append(s.normalized())
		tr.append([q[0], q[1], q[2], nn, Color(q[4])])
func zapisz(nazwa: String) -> void:
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in tr: for i in 3: t.set_color(q[4]); t.set_normal(q[3][i]); t.add_vertex(q[i])
	t.index(); var m := t.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); print(nazwa, ": ", tr.size(), " trójkątów, ", m.get_aabb()); ResourceSaver.save(m, "res://grafika/%s.res" % nazwa, ResourceSaver.FLAG_COMPRESS); tr = []

# ---------- kadłub ----------
const KADLUB := [[20.75, 3.8, .03, .03, .03], [20.6, 3.8, .36, .34, .34], [20.2, 3.83, .78, .74, .72], [19.4, 3.9, 1.26, 1.2, 1.16], [18.2, 4.02, 1.74, 1.68, 1.62], [16.6, 4.16, 2.16, 2.12, 2.06], [14.6, 4.27, 2.42, 2.42, 2.38], [12.0, 4.3, 2.5, 2.5, 2.5], [-9.0, 4.3, 2.5, 2.5, 2.5], [-12.5, 4.42, 2.4, 2.4, 2.32], [-16.0, 4.78, 2.02, 2.08, 1.98], [-19.5, 5.24, 1.42, 1.58, 1.46], [-22.5, 5.62, .84, 1.0, .9], [-24.5, 5.86, .42, .52, .46], [-25.0, 5.92, .2, .24, .22]]
const GARB := [[19.0, 4.1, .5], [17.9, 4.62, 1.2], [16.9, 5.1, 1.58], [15.8, 5.55, 1.82], [14.4, 5.88, 1.96], [12.6, 6.0, 2.0], [4.0, 6.0, 2.0], [1.0, 5.75, 1.95], [-2.0, 5.2, 1.85], [-5.0, 4.5, 1.7]]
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
func pk(z: float, st: float, odst := 0.0) -> Vector3: # punkt kadłuba: st to kąt w stopniach, 0 = burta, 90 = grzbiet
	var k := z_tabeli(KADLUB, z); var a := deg_to_rad(st); var cx := cos(a); var sy := sin(a); var h: float = k[2] if sy > 0 else k[3]
	var r: float = 1.0 / sqrt(pow(cx / k[1], 2) + pow(sy / h, 2))
	if z < 19 and z > -5:
		var g := z_tabeli(GARB, z); var dy: float = g[0] - k[0]; var ds: float = g[1] * g[1] - dy * dy * cx * cx
		if ds > 0: var rg := dy * sy + sqrt(ds); var e := .16; var p := clampf(.5 + .5 * (rg - r) / e, 0, 1); r = lerpf(r, rg, p) + e * p * (1 - p) # garb przechodzi w kadłub łagodnie
	return Vector3(cx * (r + odst), k[0] + sy * (r + odst), z)
func kadlub() -> void:
	var zz := []; for z in [20.75, 20.6, 20.4, 20.1, 19.7, 19.2, 18.7, 18.2, 17.7, 17.2, 16.7, 16.2, 15.7, 15.2, 14.6, 14, 13.2, 12.4]: zz.append(z)
	for i in 23: zz.append(11.0 - i)
	for i in 14: zz.append(-12.0 - i * .96)
	zz.append(-24.5); zz.append(-25.0)
	var st := [-90, -76, -62, -49, -37, -27, -20, -13, -7, 0, 9, 18, 27, 36, 45, 54, 63, 72, 81, 90]; var t := []
	for i in zz.size() - 1: for j in st.size() - 1: for s in [1, -1]:
		var m := Vector3(s, 1, 1); var a := pk(zz[i], st[j]) * m; var b := pk(zz[i], st[j + 1]) * m; var c := pk(zz[i + 1], st[j + 1]) * m; var d := pk(zz[i + 1], st[j]) * m
		var k := SPOD if st[j] < -20 else GRANAT if st[j] < -13 else ZLOTO if st[j] < -7 else BIEL
		if zz[i] > 19.8: k = "cfd5d8" # osłona radaru
		if s > 0: t.append_array([[a, b, c, k], [a, c, d, k]])
		else: t.append_array([[a, c, b, k], [a, d, c, k]])
	czesc(t)
# płat kadłuba między dwiema liniami kątów, dokładnie po krzywiźnie
func na_kadlubie(z0: float, z1: float, dol, gora, kolor: String, odst := .025, nz := 2, na := 2) -> void:
	for s in [1, -1]:
		var t := []; var sr := Vector3.ZERO
		for i in nz: for j in na:
			var q := []; for e in [[0, 0], [0, 1], [1, 1], [1, 0]]:
				var u: float = float(i + e[0]) / nz; var z := lerpf(z0, z1, u); var a: float = dol.call(u) if dol is Callable else dol; var b: float = gora.call(u) if gora is Callable else gora; q.append(pk(z, lerpf(a, b, float(j + e[1]) / na), odst) * Vector3(s, 1, 1))
			t.append([q[0], q[1], q[2], kolor]); t.append([q[0], q[2], q[3], kolor]); sr += q[0]
		latka(t, sr / (nz * na) - Vector3(0, z_tabeli(KADLUB, z0)[0], z0))
func katy(z: float, y0: float, y1: float) -> Array: # kąty, pod którymi burta ma wysokości y0 i y1
	var w := []
	for y in [y0, y1]:
		var a := -20.0; while a < 89 and pk(z, a).y < y: a += .5
		w.append(a)
	return w
func malowanie() -> void:
	# granatowy ogon wznosi się z pasa na burcie, ze złotą krawędzią
	var kraw := func(u: float) -> float: return lerpf(-13, 90, smoothstep(0, 1, u))
	na_kadlubie(-9.0, -21.5, -13.0, kraw, GRANAT, .02, 32, 14); na_kadlubie(-21.5, -24.6, -13.0, 90, GRANAT, .02, 6, 10)
	na_kadlubie(-9.0, -21.5, kraw, func(u): return minf(90, kraw.call(u) + 6), ZLOTO, .035, 32, 2)
	var drzwi := [15.0, 7.9, -1.9, -10.6]
	for z in drzwi:
		var k := katy(z, 3.72, 5.42); na_kadlubie(z + .52, z - .52, k[0] - .8, k[1] + .8, "9aa6ae", .03, 1, 4); na_kadlubie(z + .44, z - .44, k[0], k[1], "e6eaec", .045, 1, 4); k = katy(z, 4.85, 5.15); na_kadlubie(z + .12, z - .12, k[0], k[1], SZYBA, .06, 1, 1)
	for i in 52: # okna pokładu głównego
		var z := 14.0 - i * .5; if drzwi.any(func(d): return absf(d - z) < .72): continue
		var k := katy(z, 4.72, 5.1); na_kadlubie(z + .13, z - .13, k[0], k[1], SZYBA, .045, 1, 1)
	for i in 21: # górny pokład
		var z := 12.7 - i * .5; if absf(z - 8.2) < .5: continue
		var k := katy(z, 6.5, 6.84); na_kadlubie(z + .13, z - .13, k[0], k[1], SZYBA, .045, 1, 1)
	var k2 := katy(8.2, 6.0, 7.2); na_kadlubie(8.6, 7.8, k2[0], k2[1], "aab4bb", .03, 1, 3); na_kadlubie(8.53, 7.87, k2[0] + .8, k2[1] - .8, "e6eaec", .045, 1, 3)
	# kabina: szyby czołowe i boczne ułożone na garbie, z ramkami
	na_kadlubie(16.75, 15.35, 41, 90, "39464f", .03, 4, 8)
	na_kadlubie(16.62, 15.72, 74, 88.8, SZYBA, .05, 3, 3); na_kadlubie(16.58, 15.62, 58.5, 72.4, SZYBA, .05, 3, 3); na_kadlubie(16.5, 15.5, 44, 57, SZYBA, .05, 3, 3)
	for z in [10.6, -13.6]: na_kadlubie(z + .85, z - .85, -66, -36, "8fa3b0", .03, 3, 3) # luki bagażowe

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
const SKRZ := [[1.2, 7.0, 10.6, 2.75, .62], [2.6, 5.9, 9.7, 2.86, .56], [6.6, 2.7, 6.7, 3.2, .37], [9.4, .55, 5.35, 3.47, .28], [12.0, -1.45, 4.3, 3.74, .22], [15.0, -3.75, 3.3, 4.08, .16], [17.3, -5.5, 2.55, 4.38, .12]] # x, natarcie z, cięciwa, y, grubość
func skrzydlo_w(x: float) -> Array:
	for i in SKRZ.size() - 1: if x <= SKRZ[i + 1][0]: var u: float = (x - SKRZ[i][0]) / (SKRZ[i + 1][0] - SKRZ[i][0]); return range(5).map(func(k): return lerpf(SKRZ[i][k], SKRZ[i + 1][k], u))
	return SKRZ[-1]
func skrzydla() -> void:
	for s in [1, -1]:
		var pr := []; for x in [1.2, 2.6, 4.6, 4.7, 6.6, 8.0, 8.1, 9.4, 12.0, 13.4, 13.5, 15.0, 17.3]: var q := skrzydlo_w(x); pr.append([Vector3(s * x, q[3], q[1]), q[2], q[4], Vector3.UP])
		var szpary := [2, 5, 9] # wąskie przekroje: linie podziału klap i lotek
		plat(pr, func(i, j, gora): return METAL if j < 2 else "8e989e" if j == 6 or (i in szpary and j > 6) else KLAPY if j > 6 else SKRZYDLO if gora else SPOD)
		var kon: Array = [[17.3, -5.5, 2.55, 4.38, .12, 0], [17.75, -5.95, 2.35, 4.52, .11, 32], [18.05, -6.5, 2.1, 4.85, .1, 62], [18.35, -7.4, 1.6, 5.75, .08, 78], [18.55, -8.3, 1.0, 6.9, .05, 80]] # zagięta końcówka
		plat(kon.map(func(q): return [Vector3(s * q[0], q[3], q[1]), q[2], q[4], Vector3(-s * sin(deg_to_rad(q[5])), cos(deg_to_rad(q[5])), 0)]), func(i, j, _g): return SKRZYDLO if i < 1 else ZLOTO if i == 1 else METAL if j < 1 else GRANAT)
		plat([[Vector3(s * .5, 5.65, -18.3), 5.0, .2, Vector3.UP], [Vector3(s * 1.4, 5.76, -18.95), 4.5, .18, Vector3.UP], [Vector3(s * 4.2, 6.1, -20.9), 3.3, .12, Vector3.UP], [Vector3(s * 7.2, 6.46, -23.0), 2.0, .07, Vector3.UP]], func(i, j, gora): return METAL if j < 2 else "8e989e" if j == 6 else KLAPY if j > 6 else SKRZYDLO if gora else SPOD) # stateczniki poziome
		for x in [4.7, 8.1, 10.2, 13.4]: # osłony prowadnic klap
			var q := skrzydlo_w(x); var r := .2 if x < 9 else .15; toczone([[q[1] - q[2] * .5, .02, SPOD], [q[1] - q[2] * .62, r, SPOD], [q[1] - q[2] * .85, r, SPOD], [q[1] - q[2] * 1.13, .02, SPOD]], Vector3(s * x, q[3] - q[4] * .55, 0), 8, Vector3(.8, 1.3, 1))
	# statecznik pionowy z płetwą grzbietową
	var fin := [[6.0, -14.4, 9.6, .3], [7.0, -15.9, 8.0, .28], [7.7, -17.0, 6.85, .26], [9.6, -18.45, 5.8, .22], [9.75, -18.55, 5.7, .22], [10.35, -19.0, 5.4, .21], [10.5, -19.12, 5.32, .21], [12.2, -20.4, 4.4, .17], [14.3, -22.0, 3.3, .11], [14.55, -22.35, 2.9, .06]]
	plat(fin.map(func(q): return [Vector3(0, q[0], q[1]), q[2], q[3], Vector3.RIGHT]), func(i, j, _g): return METAL if j < 1 and i > 2 else "14294a" if j == 6 else ZLOTO if i == 4 else BIEL if i in [3, 5] else GRANAT, 1.0)

# ---------- bryły obrotowe ----------
func toczone(pr: Array, o: Vector3, n: int, skala := Vector3.ONE, os := Basis.IDENTITY) -> void: # profil [z, r, kolor odcinka], oś z
	var t := []
	for i in pr.size() - 1: for j in n:
		var q := []; for e in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]: var a: float = TAU * (e[1] % n) / n; q.append(o + os * (Vector3(cos(a) * pr[e[0]][1], sin(a) * pr[e[0]][1], pr[e[0]][0]) * skala if skala != Vector3.ONE else Vector3(cos(a) * pr[e[0]][1], sin(a) * pr[e[0]][1], pr[e[0]][0])))
		t.append([q[0], q[1], q[2], pr[i][2]]); t.append([q[0], q[2], q[3], pr[i][2]])
	dodaj(t, pr[0][0] < pr[-1][0] if absf(pr[0][0] - pr[-1][0]) > 1e-4 else false)
func pret(a: Vector3, b: Vector3, r: float, k: String, n := 8) -> void: var d := b - a; var z := d.normalized(); var x := (Vector3.UP if absf(z.y) < .9 else Vector3.RIGHT).cross(z).normalized(); toczone([[d.length(), .001, k], [d.length(), r, k], [0, r, k], [0, .001, k]], a, n, Vector3.ONE, Basis(x, z.cross(x), z))
func klocek(o: Vector3, w: Vector3, k: String, b := Basis.IDENTITY) -> void:
	var t := []; var h := w / 2
	for i in 3: for s in [1, -1]:
		var n := Vector3.ZERO; n[i] = s; var u := Vector3.ZERO; u[(i + 1) % 3] = 1; var v := Vector3.ZERO; v[(i + 2) % 3] = s; var p := [n - u - v, n + u - v, n + u + v, n - u + v].map(func(q): return o + b * (q * h)); t.append([p[0], p[1], p[2], k]); t.append([p[0], p[2], p[3], k])
	czesc(t)
const SILNIKI := [Vector3(6.6, 1.98, 5.5), Vector3(12.0, 2.5, 1.5)] # środek wlotu
func silniki() -> void:
	for s in [1, -1]: for i in 2:
		var o: Vector3 = SILNIKI[i] * Vector3(s, 1, 1)
		# gondola: od środka kanału przez wargę wlotu po dyszę
		toczone([[-.55, .8, "2a3035"], [-.15, .86, METAL], [-.03, .92, METAL], [0, .97, METAL], [-.05, 1.03, METAL], [-.22, 1.09, BIEL], [-.8, 1.14, BIEL], [-1.3, 1.13, ZLOTO], [-1.42, 1.125, GRANAT], [-2.0, 1.06, GRANAT], [-2.75, .9, STAL], [-2.8, .84, "2a3035"], [-2.3, .84, "2a3035"]], o, 24)
		toczone([[-1.9, .7, "7b8388"], [-2.8, .62, "7b8388"], [-3.5, .43, "5c6368"], [-3.52, .37, CIEMNY], [-3.2, .3, CIEMNY]], o, 16); toczone([[-3.1, .28, "50575c"], [-3.95, .03, "50575c"]], o, 12)
		toczone([[-.62, .85, CIEMNY], [-.63, .001, CIEMNY]], o, 24) # tło za wentylatorem
		# wysięgnik wchodzi w gondolę i w spód skrzydła
		var q := skrzydlo_w(SILNIKI[i].x); var yg: float = q[3] - q[4] * .25
		plat([[Vector3(o.x, o.y + .9, o.z - .75), 3.0, .13, Vector3.RIGHT], [Vector3(o.x, o.y + 1.2, o.z - 1.1), 3.6, .13, Vector3.RIGHT], [Vector3(o.x, yg, q[1] - .1), q[2] * .62, .11, Vector3.RIGHT]], func(_i, j, _g): return METAL if j < 1 else BIEL, 1.0)
		klocek(o + Vector3(-s * .98, .62, -1.0), Vector3(.05, .34, .8), BIEL, Basis(Vector3.BACK, -s * .55)) # mała płetwa na gondoli
func reszta() -> void:
	# osłona przejścia skrzydła w kadłub
	toczone([[8.6, .05, SPOD], [7.8, 1.1, SPOD], [6.2, 1.85, SPOD], [3.5, 2.25, SPOD], [-1.5, 2.25, SPOD], [-4.5, 1.8, SPOD], [-6.4, 1.0, SPOD], [-7.4, .05, SPOD]], Vector3(0, 2.75, 0), 24, Vector3(1.22, .5, 1))
	toczone([[-24.6, .24, STAL], [-25.25, .17, CIEMNY], [-25.25, .001, CIEMNY]], Vector3(0, 5.9, 0), 12) # wydech pomocniczego silnika
	for q in [[6.0, 7.98], [1.5, 7.72], [-7.5, 6.78]]: klocek(Vector3(0, q[1] + .16, q[0]), Vector3(.06, .42, .5), BIEL, Basis(Vector3.RIGHT, -.35))
	toczone([[12.4, .05, BIEL], [11.7, .34, BIEL], [10.4, .4, BIEL], [9.4, .05, BIEL]], Vector3(0, 7.98, 0), 12, Vector3(1.1, .8, 1)) # kopuła anteny satelitarnej
	klocek(Vector3(0, 1.72, 9.4), Vector3(.05, .4, .4), SPOD)
	for s in [1, -1]: klocek(Vector3(s * 2.75, 3.05, 6.05), Vector3(.5, .16, .12), "fff7d6") # światła do lądowania w natarciu skrzydła
func podwozie() -> void:
	var kolo := func(o: Vector3, r: float, w: float) -> void: toczone([[w / 2 - .06, .001, STAL], [w / 2 - .06, r * .5, METAL], [w / 2, r * .56, OPONA], [w / 2, r * .86, OPONA], [w / 2 - .09, r, OPONA], [.09 - w / 2, r, OPONA], [-w / 2, r * .86, OPONA], [-w / 2, r * .56, METAL], [.06 - w / 2, r * .5, STAL], [.06 - w / 2, .001, STAL]], o, 16, Vector3.ONE, Basis(Vector3.UP, PI / 2))
	# przednie
	pret(Vector3(0, 2.5, 14.5), Vector3(0, .95, 14.7), .17, METAL); pret(Vector3(0, 1.2, 14.67), Vector3(0, .5, 14.75), .11, STAL); pret(Vector3(-.5, .5, 14.75), Vector3(.5, .5, 14.75), .09, STAL); pret(Vector3(0, 1.15, 14.7), Vector3(0, 2.3, 13.3), .08, STAL)
	for s in [1, -1]: kolo.call(Vector3(s * .38, .5, 14.75), .5, .32); klocek(Vector3(s * .62, 1.75, 14.2), Vector3(.06, .95, 1.7), SPOD, Basis(Vector3.BACK, s * .2)); klocek(Vector3(s * .2, 1.42, 14.9), Vector3(.2, .2, .1), "fff7d6")
	# główne: dwa wózki pod kadłubem i dwa pod skrzydłami, po cztery koła
	for s in [1, -1]: for q in [[1.5, -2.9, 2.1], [3.7, -.2, 2.8]]:
		var x: float = s * q[0]; var z: float = q[1]; pret(Vector3(x, q[2], z), Vector3(x, 1.05, z), .21, METAL); pret(Vector3(x, 1.3, z), Vector3(x, .6, z), .14, STAL); pret(Vector3(x, .6, z + .78), Vector3(x, .6, z - .78), .12, STAL); pret(Vector3(x, 1.15, z), Vector3(x - s * .75, 2.2, z + .5), .09, STAL); klocek(Vector3(x + s * .42, 1.62, z), Vector3(.06, .85, 1.3), SPOD, Basis(Vector3.BACK, s * .12))
		for e in [.68, -.68]: pret(Vector3(x - .55, .6, z + e), Vector3(x + .55, .6, z + e), .09, STAL); for f in [1, -1]: kolo.call(Vector3(x + f * .44, .6, z + e), .6, .4)
func wentylator() -> void:
	const N := 20
	for i in N:
		var a := TAU * i / N; var t := []; var q := []
		for r in [.2, .5, .83]: for e in [-1, 1]: var w: float = a + e * (.13 if r < .3 else .12) + (r - .2) * .35; q.append(Vector3(cos(w) * r, sin(w) * r, e * -.07))
		for k in 2: t.append([q[k * 2], q[k * 2 + 1], q[k * 2 + 3], "7d878d" if i % 2 else "59636a"]); t.append([q[k * 2], q[k * 2 + 3], q[k * 2 + 2], "7d878d" if i % 2 else "59636a"])
		latka(t, Vector3.BACK)
	toczone([[.42, .001, "31383d"], [.3, .12, "31383d"], [.1, .21, "31383d"], [-.1, .24, "31383d"]], Vector3.ZERO, 14)
	var t := []; for i in 7: # biały ślimak na kołpaku
		var a := i * .62; var b := (i + 1) * .62; var f := func(w: float, u: float, d: float) -> Vector3: var r := .03 + u * .026 + d; return Vector3(cos(w) * r, sin(w) * r, .44 - r * 1.35)
		var g := .035; t.append([f.call(a, i, 0.0), f.call(b, i + 1, 0.0), f.call(b, i + 1, g), BIEL]); t.append([f.call(a, i, 0.0), f.call(b, i + 1, g), f.call(a, i, g), BIEL])
	latka(t, Vector3.BACK)
func _init() -> void:
	kadlub(); malowanie(); skrzydla(); silniki(); reszta(); zapisz("samolot"); wentylator(); zapisz("samolot_wentylator"); podwozie(); zapisz("samolot_podwozie"); quit()
