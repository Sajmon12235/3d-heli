extends "res://narzedzia/bryly.gd"
# Buduje samolot z misji Air Force Down: grafika/samolot.res, samolot_wentylator.res i samolot_podwozie.res
# godot --headless --path godot -s narzedzia/samolot.gd
# Dziób patrzy w +z, koła stoją na y = 0. Wymiary zgadzają się z polem trafienia w zasady.gd (w_samolot).
const BIEL := "f6f7f6"; const SPOD := "b3bdc3"; const BLEKIT := "3b8fd1"; const TURKUS := "8ccfd6"; const GRANAT := "24344f"; const ZLOTO := "d9a441"; const SKRZYDLO := "a9b3b9"; const KLAPY := "939ea5"; const METAL := "c4cace"; const CIEMNY := "1b2024"; const SZYBA := "1c2c38"; const STAL := "8a9298"; const OPONA := "1e2123"

# ---------- kadłub ----------
const KADLUB := [[20.75, 3.8, .03, .03, .03], [20.6, 3.8, .36, .34, .34], [20.2, 3.83, .78, .74, .72], [19.4, 3.9, 1.26, 1.2, 1.16], [18.2, 4.02, 1.74, 1.68, 1.62], [16.6, 4.16, 2.16, 2.12, 2.06], [14.6, 4.27, 2.42, 2.42, 2.38], [12.0, 4.3, 2.5, 2.5, 2.5], [-9.0, 4.3, 2.5, 2.5, 2.5], [-12.5, 4.42, 2.4, 2.4, 2.32], [-16.0, 4.78, 2.02, 2.08, 1.98], [-19.5, 5.24, 1.42, 1.58, 1.46], [-22.5, 5.62, .84, 1.0, .9], [-24.5, 5.86, .42, .52, .46], [-25.0, 5.92, .2, .24, .22]]
const GARB := [[19.0, 4.1, .5], [17.9, 4.62, 1.2], [16.9, 5.1, 1.58], [15.8, 5.55, 1.82], [14.4, 5.88, 1.96], [12.6, 6.0, 2.0], [9.8, 6.0, 2.0], [6.8, 5.78, 1.96], [3.6, 5.2, 1.85], [0.6, 4.5, 1.7]]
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
		var k := (TURKUS if zz[i] > 3 else SPOD) if st[j] < -20 else BLEKIT if zz[i] > 14.7 and st[j] > -9 else BIEL
		if zz[i] > 19.8: k = TURKUS if st[j] < -7 else BLEKIT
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
func kat_y(z: float, y: float) -> float: # kąt, pod którym burta ma wysokość y
	var a := -89.0; var b := 89.0
	for i in 24:
		var m := (a + b) / 2
		if pk(z, m).y < y: a = m
		else: b = m
	return a
func linia(z: float) -> float: return lerpf(-9, -19, smoothstep(20.6, 14.0, z)) + 11 * smoothstep(-10.0, -24.0, z) # dolna krawędź błękitu, tu biegnie złoty pas
func gorna(z: float) -> float: # górna krawędź błękitu: cały dziób z kabiną, potem łagodny łuk do pasa na oknach
	var d := clampf((14.0 - z) / 5.4, 0, 1); return 90 - 60 * (.55 * sqrt(d) * (1 - d) + d * d * (3 - 2 * d)) - 9 * smoothstep(8.6, -8.0, z) - 14 * smoothstep(-8.0, -23.5, z)
func rama(z0: float, z1: float, y0: float, y1: float, k: String) -> void: # obrys drzwi
	var a := kat_y(z0, y0); var b := kat_y(z0, y1); for q in [[z0, z0 - .06, a, b], [z1 + .06, z1, a, b], [z0, z1, a, a + 1.3], [z0, z1, b - 1.3, b]]: na_kadlubie(q[0], q[1], q[2], q[3], k, .045, 1, 4)
func obw(y: float, f: float, odst: float) -> Vector3: # punkt nosa na wysokości y, f to kąt w poziomie: 0 na wprost, 90 z boku
	var a := deg_to_rad(f); var r0 := .05; var r1 := 4.0
	for i in 26:
		var r := (r0 + r1) / 2; var z := 14.6 + r * cos(a)
		if r * sin(a) < pk(z, kat_y(z, y)).x and pk(z, 90).y > y: r0 = r
		else: r1 = r
	return Vector3((r0 + odst) * sin(a), y, 14.6 + (r0 + odst) * cos(a))
func szyba_k(y0: float, y1: float, dol: Vector2, gora: Vector2, kolor: String, odst: float) -> void: # szyba kabiny: dol i gora to zakres kątów na dolnej i górnej krawędzi
	for s in [1, -1]:
		var t := []; const N := 6; const M := 3
		for i in N: for j in M:
			var q := []; for e in [[0, 0], [1, 0], [1, 1], [0, 1]]: var v := float(j + e[1]) / M; var u := float(i + e[0]) / N; q.append(obw(lerpf(y0, y1, v), lerpf(lerpf(dol.x, gora.x, v), lerpf(dol.y, gora.y, v), u), odst) * Vector3(s, 1, 1))
			t.append([q[0], q[1], q[2], kolor]); t.append([q[0], q[2], q[3], kolor])
		latka(t, Vector3(s * sin(deg_to_rad(dol.y)), .3, cos(deg_to_rad(dol.y))))
func malowanie() -> void:
	# błękitny dziób przechodzący w pas na burcie, pod nim złota linia i turkusowy spód do skrzydeł
	var zu := func(z0: float, z1: float, f: Callable) -> Callable: return func(u): return f.call(lerpf(z0, z1, u))
	na_kadlubie(19.9, 8.0, zu.call(19.9, 8.0, linia), zu.call(19.9, 8.0, gorna), BLEKIT, .028, 96, 14); na_kadlubie(8.0, -24.0, zu.call(8.0, -24.0, linia), zu.call(8.0, -24.0, gorna), BLEKIT, .02, 44, 5)
	na_kadlubie(20.55, -24.0, zu.call(20.55, -24.0, func(z): return linia(z) - 2.6), zu.call(20.55, -24.0, linia), ZLOTO, .032, 60, 1); na_kadlubie(20.55, -24.0, zu.call(20.55, -24.0, func(z): return linia(z) - 4.4), zu.call(20.55, -24.0, func(z): return linia(z) - 2.6), BIEL, .03, 60, 1)
	na_kadlubie(19.9, 6.5, -88, zu.call(19.9, 6.5, func(z): return linia(z) - 4.4), TURKUS, .018, 24, 8); na_kadlubie(6.5, 1.0, func(u): return lerpf(-88, -26, u), zu.call(6.5, 1.0, func(z): return linia(z) - 4.4), TURKUS, .018, 12, 6)
	na_kadlubie(13.95, 8.2, zu.call(13.95, 8.2, func(z): return gorna(z) - .4), zu.call(13.95, 8.2, func(z): return minf(90, gorna(z) + 2.0)), "8cc0e6", .034, 60, 1)
	var drzwi := [15.0, 7.9, -1.9, -10.6]
	for z in drzwi: rama(z + .48, z - .48, 3.72, 5.42, "2d6da3" if z > -5 else "7d98ab"); var k := kat_y(z, 4.85); na_kadlubie(z + .1, z - .1, k, kat_y(z, 5.12), SZYBA, .06, 1, 1)
	for i in 52: # okna pokładu głównego
		var z := 14.0 - i * .5; if drzwi.any(func(d): return absf(d - z) < .72): continue
		na_kadlubie(z + .12, z - .12, kat_y(z, 4.74), kat_y(z, 5.08), SZYBA, .045, 1, 1)
	# okrągły znak przy przednich drzwiach: granat, złoty pierścień i gwiazda
	for s in [1, -1]:
		var t := []; var c := Vector2(12.75, 3.62); var P := func(a: float, r: float, o: float) -> Vector3: var zz := c.x + cos(a) * r; return pk(zz, kat_y(zz, c.y + sin(a) * r), o) * Vector3(s, 1, 1)
		for i in 20: var a := TAU * i / 20; var b := TAU * (i + 1) / 20; t.append([P.call(0, 0, .05), P.call(a, .4, .05), P.call(b, .4, .05), GRANAT]); t.append([P.call(a, .4, .055), P.call(a, .52, .055), P.call(b, .52, .055), ZLOTO]); t.append([P.call(a, .4, .055), P.call(b, .52, .055), P.call(b, .4, .055), ZLOTO])
		for i in 5: var a := PI / 2 + TAU * i / 5; t.append([P.call(0, 0, .065), P.call(a - .628, .12, .065), P.call(a, .3, .065), "f2e3b4"]); t.append([P.call(0, 0, .065), P.call(a, .3, .065), P.call(a + .628, .12, .065), "f2e3b4"])
		latka(t, Vector3(s, -.2, 0))
	# kabina: wąski ciemny pas szyb na jednej wysokości, po jednej z przodu i dwie skośne z boku na stronę
	for q in [[Vector2(2.0, 35), Vector2(2.0, 33)], [Vector2(39, 61), Vector2(37, 55)], [Vector2(65, 81), Vector2(59, 71)]]: szyba_k(6.47, 7.07, q[0] + Vector2(-1.4, 1.4), q[1] + Vector2(-1.4, 1.4), "2a6da6", .045); szyba_k(6.52, 7.02, q[0], q[1], "szklo", .07)
	na_kadlubie(20.62, 19.95, -6, 90, "2f7cb8", .03, 3, 8) # osłona radaru
	na_kadlubie(-12.75, -14.45, -66, -36, "98a6ae", .03, 3, 3) # luk bagażowy

# ---------- płaty ----------
const SKRZ := [[1.2, 7.0, 10.6, 2.75, .62], [2.6, 5.9, 9.7, 2.86, .56], [6.6, 2.7, 6.7, 3.2, .37], [9.4, .55, 5.35, 3.47, .28], [12.0, -1.45, 4.3, 3.74, .22], [15.0, -3.75, 3.3, 4.08, .16], [17.3, -5.5, 2.55, 4.38, .12]] # x, natarcie z, cięciwa, y, grubość
func skrzydlo_w(x: float) -> Array:
	for i in SKRZ.size() - 1: if x <= SKRZ[i + 1][0]: var u: float = (x - SKRZ[i][0]) / (SKRZ[i + 1][0] - SKRZ[i][0]); return range(5).map(func(k): return lerpf(SKRZ[i][k], SKRZ[i + 1][k], u))
	return SKRZ[-1]
func skrzydla() -> void:
	for s in [1, -1]:
		var pr := []; for x in [1.2, 2.6, 4.6, 4.7, 6.6, 8.0, 8.1, 9.4, 12.0, 13.4, 13.5, 15.0, 17.3]: var q := skrzydlo_w(x); pr.append([Vector3(s * x, q[3], q[1]), q[2], q[4], Vector3.UP])
		var szpary := [2, 5, 9] # wąskie przekroje: linie podziału klap i lotek
		plat(pr, func(i, j, gora): return METAL if j < 2 else "8e989e" if j == 6 or (i in szpary and j > 6) else KLAPY if j > 6 else SKRZYDLO if gora else SPOD)
		plat([[Vector3(s * 17.3, 4.38, -5.5), 2.55, .12, Vector3.UP], [Vector3(s * 17.7, 4.43, -5.95), 2.15, .09, Vector3.UP], [Vector3(s * 17.9, 4.46, -6.5), 1.4, .05, Vector3.UP]], func(_i, j, g): return METAL if j < 2 else SKRZYDLO if g else SPOD) # prosta końcówka
		plat([[Vector3(s * .5, 5.65, -18.3), 5.0, .2, Vector3.UP], [Vector3(s * 1.4, 5.76, -18.95), 4.5, .18, Vector3.UP], [Vector3(s * 4.2, 6.1, -20.9), 3.3, .12, Vector3.UP], [Vector3(s * 7.2, 6.46, -23.0), 2.0, .07, Vector3.UP]], func(i, j, gora): return METAL if j < 2 else "8e989e" if j == 6 else KLAPY if j > 6 else SKRZYDLO if gora else SPOD) # stateczniki poziome
		for x in [4.7, 8.1, 10.2, 13.4]: # osłony prowadnic klap
			var q := skrzydlo_w(x); var r := .2 if x < 9 else .15; toczone([[q[1] - q[2] * .5, .02, SPOD], [q[1] - q[2] * .62, r, SPOD], [q[1] - q[2] * .85, r, SPOD], [q[1] - q[2] * 1.13, .02, SPOD]], Vector3(s * x, q[3] - q[4] * .55, 0), 8, Vector3(.8, 1.3, 1))
	# statecznik pionowy z płetwą grzbietową
	var fin := [[6.0, -14.4, 9.6, .3], [7.0, -15.9, 8.0, .28], [7.7, -17.0, 6.85, .26], [9.6, -18.45, 5.8, .22], [9.75, -18.55, 5.7, .22], [10.35, -19.0, 5.4, .21], [10.5, -19.12, 5.32, .21], [12.2, -20.4, 4.4, .17], [14.3, -22.0, 3.3, .11], [14.55, -22.35, 2.9, .06]]
	plat(fin.map(func(q): return [Vector3(0, q[0], q[1]), q[2], q[3], Vector3.RIGHT]), func(i, j, _g): return BLEKIT if j < 3 or (i < 2 and j < 6) else "c9d0d4" if j == 6 else BIEL, 1.0)
	# błękit od nasady po przedniej krawędzi i flaga
	var finq := func(y: float) -> Array:
		for i in fin.size() - 1: if y <= fin[i + 1][0]: var w: float = (y - fin[i][0]) / (fin[i + 1][0] - fin[i][0]); return range(4).map(func(k): return lerpf(fin[i][k], fin[i + 1][k], w))
		return fin[-1]
	var F := func(y: float, u: float, s: float, o: float) -> Vector3:
		var q: Array = finq.call(y)
		var g := 0.0; for i in PROFIL.size() - 1: if u <= PROFIL[i + 1][0]: g = lerpf(PROFIL[i][1], PROFIL[i + 1][1], (u - PROFIL[i][0]) / (PROFIL[i + 1][0] - PROFIL[i][0])); break
		return Vector3(s * (g * 2 * q[3] + o), y, q[1] - u * q[2])
	for s in [1.0, -1.0]:
		var t := []; var siatka2 := func(y0: float, y1: float, u0: Callable, u1: Callable, k: String, o: float, ny: int, nu: int) -> void:
			for a in ny: for b in nu:
				var v := []; for e in [[0, 0], [1, 0], [1, 1], [0, 1]]: var y := lerpf(y0, y1, float(a + e[0]) / ny); v.append(F.call(y, lerpf(u0.call(y), u1.call(y), float(b + e[1]) / nu), s, o))
				t.append([v[0], v[1], v[2], k]); t.append([v[0], v[2], v[3], k])
		siatka2.call(6.6, 14.3, func(_y): return .008, func(y): return lerpf(.93, .16, (y - 6.6) / 7.7), BLEKIT, .02, 22, 8)
		var yz := func(zf: float) -> Callable: return func(y): var q: Array = finq.call(y); return (q[1] - zf) / q[2]
		for i in 13: siatka2.call(11.0 + i * .085, 11.0 + (i + 1) * .085, yz.call(-21.3), yz.call(-23.2), "c23a3c" if i % 2 == 0 else BIEL, .035, 1, 4)
		siatka2.call(11.51, 12.105, yz.call(-21.3) if s < 0 else yz.call(-21.3), yz.call(-22.1), "2c3f74", .045, 2, 3)
		for i in 4: for j in 5: var y := 11.58 + i * .15; siatka2.call(y, y + .05, yz.call(-21.38 - j * .15), yz.call(-21.43 - j * .15), BIEL, .055, 1, 1)
		latka(t, Vector3(s, 0, 0))

const SILNIKI := [Vector3(6.6, 1.98, 5.5), Vector3(12.0, 2.5, 1.5)] # środek wlotu
func silniki() -> void:
	for s in [1, -1]: for i in 2:
		var o: Vector3 = SILNIKI[i] * Vector3(s, 1, 1)
		# gondola: od środka kanału przez wargę wlotu po dyszę
		toczone([[-.55, .8, "2a3035"], [-.15, .86, METAL], [-.03, .92, METAL], [0, .97, METAL], [-.05, 1.03, METAL], [-.22, 1.09, TURKUS], [-.8, 1.14, TURKUS], [-1.75, 1.12, TURKUS], [-1.8, 1.1, SKRZYDLO], [-2.3, 1.0, SKRZYDLO], [-2.75, .9, STAL], [-2.8, .84, "2a3035"], [-2.3, .84, "2a3035"]], o, 24)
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
	for zz in [7.4, 4.6, 2.4, .2, -2.0, -4.2, -6.4, -8.6]: klocek(Vector3(0, pk(zz, 90).y + .14, zz), Vector3(.06, .36, .42), BIEL, Basis(Vector3.RIGHT, -.35)) # rząd anten na grzbiecie
	toczone([[12.4, .05, BIEL], [11.7, .34, BIEL], [10.4, .4, BIEL], [9.4, .05, BIEL]], Vector3(0, 7.98, 0), 12, Vector3(1.1, .8, 1)) # kopuła anteny satelitarnej
	klocek(Vector3(0, 1.72, 9.4), Vector3(.05, .4, .4), SPOD)
	for s in [1, -1]: klocek(Vector3(s * 2.75, 3.05, 6.05), Vector3(.5, .16, .12), "fff7d6") # światła do lądowania w natarciu skrzydła
func podwozie() -> void:
	# przednie
	pret(Vector3(0, 2.5, 14.5), Vector3(0, .95, 14.7), .17, METAL); pret(Vector3(0, 1.2, 14.67), Vector3(0, .5, 14.75), .11, STAL); pret(Vector3(-.5, .5, 14.75), Vector3(.5, .5, 14.75), .09, STAL); pret(Vector3(0, 1.15, 14.7), Vector3(0, 2.3, 13.3), .08, STAL)
	for s in [1, -1]: kolo(Vector3(s * .38, .5, 14.75), .5, .32); klocek(Vector3(s * .62, 1.75, 14.2), Vector3(.06, .95, 1.7), SPOD, Basis(Vector3.BACK, s * .2)); klocek(Vector3(s * .2, 1.42, 14.9), Vector3(.2, .2, .1), "fff7d6")
	# główne: dwa wózki pod kadłubem i dwa pod skrzydłami, po cztery koła
	for s in [1, -1]: for q in [[1.5, -2.9, 2.1], [3.7, -.2, 2.8]]:
		var x: float = s * q[0]; var z: float = q[1]; pret(Vector3(x, q[2], z), Vector3(x, 1.05, z), .21, METAL); pret(Vector3(x, 1.3, z), Vector3(x, .6, z), .14, STAL); pret(Vector3(x, .6, z + .78), Vector3(x, .6, z - .78), .12, STAL); pret(Vector3(x, 1.15, z), Vector3(x - s * .75, 2.2, z + .5), .09, STAL); klocek(Vector3(x + s * .42, 1.62, z), Vector3(.06, .85, 1.3), SPOD, Basis(Vector3.BACK, s * .12))
		for e in [.68, -.68]: pret(Vector3(x - .55, .6, z + e), Vector3(x + .55, .6, z + e), .09, STAL); for f in [1, -1]: kolo(Vector3(x + f * .44, .6, z + e), .6, .4)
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
