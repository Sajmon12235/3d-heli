extends "res://narzedzia/smiglowce.gd"
# Buduje okręt: grafika/okret.res, okret_radar.res, okret_dzialko.res i okret_dzialko_l.res (lufy).
# godot --headless --path godot -s narzedzia/okret.gd
# Model powstaje dziobem w stronę +z i jest obracany dziobem na +x w miejscu z zasady.gd (OKRET). Pokład ma wysokość 4.2,
# lądowiska, stanowiska działek i wieża stoją tam, gdzie zakładają je zasady i dane/wspolne.txt.
const D := 4.2; const KAD := "8896a1"; const JAS := "a9b6be"; const CIE := "65727c"; const POK := "4a5257"; const POK2 := "525b60"; const DNO := "9c3327"; const BIA := "f3ead2"; const ZOL := "efb23a"; const OKN := "16323d"; const POM := "e0672f"
# kadłub: [z, pół szerokości dna, linii wodnej, pokładu]
const KSZT := [[29.4, .02, .04, .75], [28.4, .3, .8, 2.7], [26, 1.2, 2.2, 4.95], [22.5, 2.7, 4.0, 6.5], [18, 4.3, 5.5, 7.25], [12, 5.7, 6.5, 7.5], [0, 6.1, 6.7, 7.5], [-18, 6.0, 6.6, 7.5], [-24, 5.6, 6.2, 7.25], [-27.3, 4.6, 5.5, 6.9]] # od dziobu do rufy
func burta(z: float, y: float, odst := 0.0) -> Vector3: # punkt burty; rozchyla się ku pokładowi, dziób pochylony do przodu
	var k := z_tabeli(KSZT, z); var x: float = lerpf(k[0], k[1], clampf((y + 2.4) / 2.4, 0, 1)) if y < 0 else lerpf(k[1], k[2], pow(clampf(y / (D - .3), 0, 1), 1.35))
	var pd := clampf((z - 20) / 9.4, 0, 1); return Vector3(x + odst, y, z - (1 - clampf((y + 2.4) / (D + 2.4), 0, 1)) * 2.6 * pd * pd)
func linia(p: Array, w: float, k: String, h := .02, zamk := false) -> void: # namalowana na pokładzie: łamana [x, z]
	for i in p.size() - (0 if zamk else 1):
		var a := Vector3(p[i][0], D + h, p[i][1]); var q = p[(i + 1) % p.size()]; var b := Vector3(q[0], D + h, q[1]); var u := (b - a).normalized() * w / 2; var n := Vector3(u.z, 0, -u.x); a -= u * .9; b += u * .9
		latka([[a - n, a + n, b + n, k], [a - n, b + n, b - n, k]], Vector3.UP)
func pole(x0: float, z0: float, x1: float, z1: float, k: String, h := .01) -> void: latka([[Vector3(x0, D + h, z0), Vector3(x1, D + h, z0), Vector3(x1, D + h, z1), k], [Vector3(x0, D + h, z0), Vector3(x1, D + h, z1), Vector3(x0, D + h, z1), k]], Vector3.UP)
func pierscien(x: float, z: float, r0: float, r1: float, k: String, h := .025, n := 40) -> void:
	var t := []; for i in n: var a := TAU * i / n; var b := TAU * (i + 1) / n; var q := [Vector3(cos(a) * r0, 0, sin(a) * r0), Vector3(cos(a) * r1, 0, sin(a) * r1), Vector3(cos(b) * r1, 0, sin(b) * r1), Vector3(cos(b) * r0, 0, sin(b) * r0)].map(func(v): return v + Vector3(x, D + h, z)); t.append([q[0], q[1], q[2], k]); t.append([q[0], q[2], q[3], k])
	latka(t, Vector3.UP)
const CYFRY := {"0": [[0, 0], [1, 0], [1, 2], [0, 2], [0, 0]], "7": [[0, 2], [1, 2], [.35, 0]], "S": [[1, 2], [0, 2], [0, 1], [1, 1], [1, 0], [0, 0]], "G": [[1, 2], [0, 2], [0, 0], [1, 0], [1, 1], [.5, 1]]}
func napis_pokl(t: String, x: float, z: float, s: float, w: float, k: String) -> void: # napis czytany od rufy
	for i in t.length(): linia(CYFRY[t[i]].map(func(q): return [x - (i * 1.5 + q[0]) * s, z + q[1] * s]), w, k, .03)
func napis_burta(t: String, z: float, y: float, s: float, w: float, k: String) -> void: # napis na obu burtach
	for st in [1, -1]: for i in t.length():
		var p: Array = CYFRY[t[i]]; for j in p.size() - 1:
			var a := Vector2(i * 1.5 + p[j][0], p[j][1]) * s; var b := Vector2(i * 1.5 + p[j + 1][0], p[j + 1][1]) * s; var u := (b - a).normalized() * w / 2; var n := Vector2(-u.y, u.x); a -= u * .9; b += u * .9
			var f := func(q: Vector2) -> Vector3: return burta(z - st * (q.x - 1.25 * s), y + q.y, .03) * Vector3(st, 1, 1)
			latka([[f.call(a - n), f.call(a + n), f.call(b + n), k], [f.call(a - n), f.call(b + n), f.call(b - n), k]], Vector3(st, 0, 0))
func kadl() -> void:
	var zz := []; for i in 34: zz.append(-27.3 + i * 1.3)
	for z in [16.6, 17.8, 19, 20.2, 21.4, 22.5, 23.5, 24.5, 25.4, 26.2, 27, 27.7, 28.3, 28.8, 29.15, 29.4]: zz.append(z)
	var yy := [-2.4, -1.2, -.12, .16, .9, 1.7, 2.6, 3.3, D - .3]; var t := []
	for i in zz.size() - 1: for j in yy.size() - 1: for s in [1, -1]:
		var m := Vector3(s, 1, 1); var q := [burta(zz[i], yy[j]) * m, burta(zz[i], yy[j + 1]) * m, burta(zz[i + 1], yy[j + 1]) * m, burta(zz[i + 1], yy[j]) * m]; var k := DNO if j < 2 else "23282b" if j == 2 else KAD
		if s > 0: t.append_array([[q[0], q[1], q[2], k], [q[0], q[2], q[3], k]])
		else: t.append_array([[q[0], q[2], q[1], k], [q[0], q[3], q[2], k]])
	for j in yy.size() - 1: var a := burta(-27.3, yy[j]); var b := burta(-27.3, yy[j + 1]); var k := DNO if j < 2 else "23282b" if j == 2 else KAD; var l := Vector3(-1, 1, 1); t.append([a, b, b * l, k]); t.append([a, b * l, a * l, k])
	czesc(t)
	# pokład z wystającym okapem
	var o := []; for z in zz: o.append(z_tabeli(KSZT, z)[2] + .22)
	t = []
	for i in zz.size() - 1:
		var a: float = o[i]; var b: float = o[i + 1]; var z0: float = zz[i] - (.3 if i == 0 else 0.0); var z1: float = zz[i + 1] + (.25 if i == zz.size() - 2 else 0.0)
		t.append_array([[Vector3(-a, D, z0), Vector3(-b, D, z1), Vector3(b, D, z1), POK], [Vector3(-a, D, z0), Vector3(b, D, z1), Vector3(a, D, z0), POK]])
	latka(t, Vector3.UP); t = []
	for i in zz.size() - 1: for s in [1, -1]:
		var a: float = o[i] * s; var b: float = o[i + 1] * s; var z0: float = zz[i] - (.3 if i == 0 else 0.0); var z1: float = zz[i + 1] + (.25 if i == zz.size() - 2 else 0.0); var r := [Vector3(a, D, z0), Vector3(b, D, z1), Vector3(b, D - .32, z1), Vector3(a, D - .32, z0)]; var w := [r[3], r[2], Vector3(b - s * .4, D - .45, z1), Vector3(a - s * .4, D - .45, z0)]
		latka([[r[0], r[1], r[2], "343b40"], [r[0], r[2], r[3], "343b40"]], Vector3(s, 0, 0)); latka([[w[0], w[1], w[2], "2b3135"], [w[0], w[2], w[3], "2b3135"]], Vector3(0, -1, 0))
	klocek(Vector3(0, D - .16, -27.6), Vector3(14.2, .32, .02), "343b40"); klocek(Vector3(0, D - .16, 29.66), Vector3(1.9, .32, .03), "343b40")
	# siatki i relingi wzdłuż okapu, przerwane przy działkach
	for s in [1, -1]:
		var z := -26.0
		while z < 20:
			var x: float = z_tabeli(KSZT, z)[2] + .22; pret(Vector3(s * x, D - .1, z), Vector3(s * (x + .62), D - .02, z), .03, CIE, 5); var x2: float = z_tabeli(KSZT, minf(z + 1.6, 20))[2] + .22; pret(Vector3(s * (x + .62), D - .02, z), Vector3(s * (x2 + .62), D - .02, z + 1.6), .025, JAS, 5); pret(Vector3(s * (x + .32), D - .06, z), Vector3(s * (x2 + .32), D - .06, z + 1.6), .018, CIE, 4); z += 1.6
	# burty: numer, bulaje, bramy hangaru, drabinki, kotwice, odbojnice
	napis_burta("07", 17.6, 1.35, .85, .22, BIA)
	for s in [1, -1]:
		for i in 22: var z := -24.5 + i * 1.75; if absf(z - 3) < 4.4 or absf(z + 13) < 4.4: continue; var p := burta(z, 1.75, .02) * Vector3(s, 1, 1); toczone([[.03, .001, OKN], [.03, .13, OKN], [.03, .18, JAS], [-.05, .18, JAS]], p, 10, Vector3.ONE, Basis(Vector3.UP, s * PI / 2))
		for z in [3.0, -13.0]: # otwarta brama hangaru z oświetlonym wnętrzem i platformą
			klocek(burta(z, 2.35, -.1) * Vector3(s, 1, 1), Vector3(.5, 2.0, 6.6), "20272b"); for q in [[3.45, .3], [1.25, .25]]: klocek(burta(z, q[0], .06) * Vector3(s, 1, 1), Vector3(.34, q[1], 7.1), JAS)
			for e in [-3.45, 3.45]: klocek(burta(z + e, 2.35, .06) * Vector3(s, 1, 1), Vector3(.34, 2.3, .26), JAS)
			for e in [-2.0, 0.0, 2.0]: klocek(burta(z + e, 3.12, .16) * Vector3(s, 1, 1), Vector3(.05, .1, 1.1), "ffe9a8")
			for i in 7: klocek(burta(z - 3 + i, 1.38, .24) * Vector3(s, 1, 1), Vector3(.04, .16, .5), ZOL if i % 2 == 0 else "23282b")
			klocek(burta(z - 1.7, 1.85, .16) * Vector3(s, 1, 1), Vector3(.12, .8, 1.5), "5c6a4a"); klocek(burta(z + 1.6, 1.75, .16) * Vector3(s, 1, 1), Vector3(.12, .65, 1.2), ZOL)
		for z in [-22.0, 9.2]: for i in 9: pret(burta(z - .2, .4 + i * .4, .06) * Vector3(s, 1, 1), burta(z + .2, .4 + i * .4, .06) * Vector3(s, 1, 1), .025, CIE, 4)
		var a := burta(24.2, 2.3, .06) * Vector3(s, 1, 1); klocek(a, Vector3(.2, .8, .16), "2a2f33"); klocek(a - Vector3(0, .42, 0), Vector3(.22, .16, .75), "2a2f33"); toczone([[.05, .001, "2a2f33"], [.05, .22, "2a2f33"], [-.05, .22, "2a2f33"]], a + Vector3(0, .5, 0), 10, Vector3.ONE, Basis(Vector3.UP, s * PI / 2))
		for i in 12: var z := -26 + i * 3.6; klocek((burta(z, .42, .05) + burta(z + 1.8, .42, .05)) / 2 * Vector3(s, 1, 1), Vector3(.1, .1, 3.7), CIE, Basis(Vector3.UP, s * atan2(burta(z + 1.8, .42).x - burta(z, .42).x, 1.8)))
	# rufa: brama doku i numer
	klocek(Vector3(0, 1.75, -27.35), Vector3(7.2, 2.5, .16), "2b3236"); klocek(Vector3(0, 3.1, -27.4), Vector3(7.8, .22, .24), JAS); for i in 6: klocek(Vector3(0, .75 + i * .4, -27.46), Vector3(6.9, .05, .04), CIE)
	for s in [1, -1]: klocek(Vector3(s * 3.75, 1.75, -27.4), Vector3(.24, 2.6, .24), JAS); klocek(Vector3(s * 4.6, 2.2, -27.4), Vector3(.8, .6, .1), OKN)
func malunek() -> void:
	# płyty pokładu w dwóch odcieniach i szwy
	for i in 13: for j in 4: if (i * 7 + j * 3) % 5 < 2: pole(-7.0 + j * 3.5, -26 + i * 3.4, -3.5 + j * 3.5, -22.6 + i * 3.4, POK2, .006)
	for z in [-22.6, -15.8, -9, -2.2, 4.6, 11.4, 18.2]: linia([[-7, z], [7, z]], .05, "3c4448", .012)
	for x in [-3.5, 1.4]: linia([[x, -26.4], [x, 18.2]], .05, "3c4448", .012)
	for s in [1, -1]: linia([[s * 7.1, -26.5], [s * 7.1, 13.4], [s * 6.75, 18], [s * 6.0, 22], [s * 4.45, 25.6], [s * 2.6, 27.8]], .2, BIA, .03)
	linia([[-7.1, -26.5], [7.1, -26.5]], .2, BIA, .03)
	var z := -25.4; while z < 24.5:
		if z < 14.5 or z > 21.5: linia([[-1.8, z], [-1.8, z + 1.5]], .18, ZOL, .03)
		z += 2.9
	linia([[2.35, -25.8], [2.35, 14.5]], .12, "c8452f", .028) # granica strefy startów
	for zl in [10.0, -6.0, -19.0]:
		pierscien(-1.8, zl, 0, 3.8, "434b50", .034); pierscien(-1.8, zl, 3.78, 4.2, BIA, .045); pierscien(-1.8, zl, 3.2, 3.3, ZOL, .045)
		for s in [1, -1]: linia([[-1.8 + s * .95, zl - 1.4], [-1.8 + s * .95, zl + 1.4]], .46, BIA, .055)
		linia([[-2.6, zl], [-1.0, zl]], .46, BIA, .055)
		for i in 12: var a := TAU * i / 12; pion([[.07, .001, "ffe9a8"], [.06, .07, "ffe9a8"], [0, .1, "2a2f33"]], Vector3(-1.8 + cos(a) * 4.45, D, zl + sin(a) * 4.45), 6)
	napis_pokl("07", .6, 17.6, 1.35, .42, BIA); napis_pokl("SG", -5.0, 2.2, .62, .2, BIA)
	# windy lotnicze: obrys w skośne pasy
	for q in [[2.75, -21.5, 6.4, -15.6], [2.75, 11.4, 6.2, 15.6]]:
		pole(q[0], q[1], q[2], q[3], "565f64", .018); linia([[q[0], q[1]], [q[2], q[1]], [q[2], q[3]], [q[0], q[3]]], .14, ZOL, .03, true); linia([[q[0], q[1]], [q[2], q[3]]], .06, "444c50", .025); linia([[q[2], q[1]], [q[0], q[3]]], .06, "444c50", .025)
	# szewrony na dziobie
	for i in 3: linia([[-2.2 + i * .35, 23.2 + i * .75], [0, 24.4 + i * .75], [2.2 - i * .35, 23.2 + i * .75]], .16, ZOL, .03)
func bryl(x: float, z0: float, z1: float, w: float, y0: float, y1: float, k: String, sk := .08, f := .22) -> void: # nadbudówka ze ściętymi rogami, zwężona ku górze
	var t := []; var g := func(y: float, s: float) -> Array: var a := w - s; var b := z0 + s; var c := z1 - s; return [[a - f, b], [a, b + f], [a, c - f], [a - f, c], [f - a, c], [-a, c - f], [-a, b + f], [f - a, b]].map(func(q): return Vector3(x + q[0], y, q[1]))
	var A: Array = g.call(y0, 0.0); var B: Array = g.call(y1, sk); var so := Vector3(x, y1, (z0 + z1) / 2); var sd := Vector3(x, y0, (z0 + z1) / 2)
	for i in 8: var j := (i + 1) % 8; t.append_array([[A[i], B[i], B[j], k], [A[i], B[j], A[j], k], [so, B[j], B[i], k], [sd, A[i], A[j], k]])
	czesc(t)
func relingi(x0: float, z0: float, x1: float, z1: float, y: float) -> void:
	var p := [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]
	for i in 4:
		var a: Vector3 = p[i]; var b: Vector3 = p[(i + 1) % 4]; var n := maxi(1, roundi(a.distance_to(b) / .9)); pret(a + Vector3(0, .42, 0), b + Vector3(0, .42, 0), .022, JAS, 4); pret(a + Vector3(0, .22, 0), b + Vector3(0, .22, 0), .016, JAS, 4); for j in n: var q := a.lerp(b, float(j) / n); pret(q, q + Vector3(0, .42, 0), .022, JAS, 4)
func okna(x: float, z0: float, z1: float, y: float, h: float, n: int, k := OKN) -> void: # rząd okien na ścianie bocznej
	var w := (z1 - z0) / n; for i in n: klocek(Vector3(x, y, z0 + (i + .5) * w), Vector3(.05, h, w * .78), k); klocek(Vector3(x - .012 * signf(5.4 - x) * 2, y + h * .22, z0 + (i + .42) * w), Vector3(.04, h * .22, w * .4), "4c8596")
func wieza() -> void:
	const X := 5.4
	# poziom 1 i 2, z drzwiami, bulajami, drabinkami i skrzynkami
	bryl(X, -10.2, 9.2, 1.8, D, D + 2.2, JAS); klocek(Vector3(X, D + 2.24, -.5), Vector3(3.9, .1, 19.7), CIE); bryl(X, -8.4, 7.8, 1.58, D + 2.28, D + 4.0, KAD); klocek(Vector3(X, D + 4.03, -.3), Vector3(3.4, .08, 16.5), CIE)
	for z in [-8.9, -7.4, -3.4, -1.9, -.4, 2.6, 4.1, 7.3]: toczone([[.03, .001, OKN], [.03, .17, OKN], [.03, .23, BIA], [-.05, .23, BIA]], Vector3(X - 1.8, D + 1.35, z), 10, Vector3.ONE, Basis(Vector3.UP, -PI / 2))
	for z in [-5.4, 1.1, 5.7]: klocek(Vector3(X - 1.81, D + .82, z), Vector3(.06, 1.5, .9), CIE); klocek(Vector3(X - 1.84, D + .8, z), Vector3(.06, 1.36, .74), "3a444a"); klocek(Vector3(X - 1.88, D + .8, z + .25), Vector3(.05, .06, .14), BIA); klocek(Vector3(X - 1.95, D + 1.72, z), Vector3(.3, .05, 1.0), CIE)
	for z in [-9.75, 8.2]: klocek(Vector3(X - 1.84, D + 1.0, z), Vector3(.1, .5, .4), "c8402c")
	for i in 5: pret(Vector3(X - 1.86, D + .35 + i * .42, 6.55), Vector3(X - 1.86, D + .35 + i * .42, 6.95), .025, CIE, 4)
	okna(X - 1.56, -7.8, -1.2, D + 3.2, .42, 7); klocek(Vector3(X - 1.62, D + 3.15, .3), Vector3(.3, 1.1, 1.8), JAS); relingi(X - 1.9, -10.1, X + 1.9, 9.1, D + 2.28)
	# mostek: pochylony pas szyb dookoła
	bryl(X, 1.3, 8.2, 1.75, D + 4.05, D + 4.55, JAS); bryl(X, 1.25, 8.35, 1.8, D + 4.55, D + 5.2, OKN, -.1); bryl(X, 1.05, 8.5, 1.98, D + 5.2, D + 5.5, JAS, .05)
	for i in 8: var z := 1.8 + i * .88; for s in [1, -1]: pret(Vector3(X + s * 1.8, D + 4.55, z), Vector3(X + s * 1.91, D + 5.2, z), .045, JAS, 4)
	for i in 5: var x := X - 1.3 + i * .65; for q in [[1.25, -.1], [8.35, .1]]: pret(Vector3(x, D + 4.55, q[0]), Vector3(x, D + 5.2, q[0] + q[1]), .045, JAS, 4)
	for i in 7: klocek(Vector3(X - 1.88, D + 5.02, 2.1 + i * .88), Vector3(.03, .13, .42), "5b98aa")
	klocek(Vector3(X - 2.3, D + 4.5, 6.6), Vector3(.9, .1, 2.0), CIE); relingi(X - 2.72, 5.65, X - 1.9, 7.55, D + 4.55); pret(Vector3(X - 1.7, D + 3.6, 6.6), Vector3(X - 2.6, D + 4.46, 6.6), .06, CIE)
	# dach mostka: kopuły łączności, reflektor, szperacz
	pion([[1.35, .001, BIA], [1.28, .3, BIA], [1.08, .53, BIA], [.8, .62, BIA], [.5, .56, BIA], [.3, .42, BIA], [.0, .42, JAS]], Vector3(X, D + 5.5, 5.4), 20); pion([[.8, .001, BIA], [.74, .2, BIA], [.55, .33, BIA], [.3, .3, BIA], [.0, .22, JAS]], Vector3(X - 1.0, D + 5.5, 3.2), 14)
	pion([[.5, .001, "2a2f33"], [.5, .2, "2a2f33"], [.0, .1, "2a2f33"]], Vector3(X - 1.3, D + 5.5, 7.4), 10); relingi(X - 1.8, 1.3, X + 1.8, 8.2, D + 5.5)
	# komin ze ściętą czapą i żaluzjami
	bryl(X, -7.4, -2.6, 1.25, D + 4.05, D + 6.2, KAD, .14); bryl(X, -7.3, -2.7, 1.16, D + 6.2, D + 6.75, "262b2e", .05); for z in [-6.2, -5.0, -3.8]: pion([[7.05, .3, "4a5257"], [6.7, .32, "4a5257"]], Vector3(X, D, z), 12); pion([[7.02, .001, "101314"], [7.02, .25, "101314"]], Vector3(X, D, z), 12)
	klocek(Vector3(X - 1.13, D + 5.75, -5), Vector3(.12, .5, 3.9), "c8402c", Basis(Vector3.BACK, -.06)); for i in 5: klocek(Vector3(X - 1.2, D + 4.75, -6.6 + i * .8), Vector3(.1, .7, .5), "3a444a")
	# maszt kratowy z platformami, antenami i radarem na szczycie
	for a in [[-.75, .25], [.75, .25], [0, 1.5]]: pret(Vector3(X + a[0], D + 4.0, .2 + a[1]), Vector3(X + a[0] * .25, D + 9.6, .75 + a[1] * .3), .08, JAS, 6)
	for i in 5: var y := D + 4.9 + i * .95; var f := 1 - .155 * i; var p := [Vector3(X - .7 * f, y, .45 + .06 * i), Vector3(X + .7 * f, y, .45 + .06 * i), Vector3(X, y, 1.6 - .12 * i)]; for j in 3: pret(p[j], p[(j + 1) % 3], .04, JAS, 4); pret(p[j], p[(j + 1) % 3] * Vector3(1, 0, 1) + Vector3(0, y + .85, 0), .028, CIE, 4)
	klocek(Vector3(X, D + 7.4, .95), Vector3(1.9, .1, 1.7), CIE); relingi(X - .95, .1, X + .95, 1.8, D + 7.45); pion([[9.9, .3, JAS], [9.55, .34, JAS], [9.5, .2, JAS]], Vector3(X, D, 1.0), 12)
	klocek(Vector3(X, D + 8.7, 1.0), Vector3(3.4, .09, .12), JAS); klocek(Vector3(X, D + 9.2, 1.0), Vector3(2.2, .07, .1), JAS); for x in [-1.65, -.9, .9, 1.65]: pret(Vector3(X + x, D + 8.7, 1.0), Vector3(X + x, D + 9.35, 1.0), .025, JAS, 4)
	klocek(Vector3(X - .5, D + 7.75, 1.7), Vector3(1.1, .5, .1), BIA); kula(Vector3(X, D + 9.98, .7), .07, "ff5040", 6); for s in [1, -1]: kula(Vector3(X + s * 1.7, D + 8.62, 1.0), .06, ZIEL if s > 0 else CZER, 6)
	for q in [[X + 1.3, -9.0, 3.2], [X - 1.3, -9.3, 2.6], [X + 1.4, 8.6, 2.8]]: pret(Vector3(q[0], D + 2.2, q[1]), Vector3(q[0], D + 2.2 + q[2], q[1]), .03, BIA, 5); pion([[.12, .06, CIE], [0, .1, CIE]], Vector3(q[0], D + 2.28, q[1]), 8)
	pion([[1.5, .001, BIA], [1.42, .34, BIA], [1.18, .6, BIA], [.85, .7, BIA], [.5, .62, BIA], [.3, .45, JAS], [0, .45, JAS]], Vector3(X, D + 2.28 + 1.8, -7.95), 18)
	# bandera na rufowym maszcie nadbudówki
	pret(Vector3(X, D + 4, -8.3), Vector3(X, D + 7.3, -9.0), .035, BIA, 5); klocek(Vector3(X, D + 6.95, -9.55), Vector3(.03, .26, 1.0), "f6f3ea"); klocek(Vector3(X, D + 6.69, -9.5), Vector3(.03, .26, 1.0), "d43a34")
func czlowiek(x: float, z: float, k: String, kat: float) -> void:
	tf = Transform3D(Basis(Vector3.UP, kat), Vector3(x, D, z)); for s in [1, -1]: pret(Vector3(s * .09, 0, 0), Vector3(s * .08, .5, 0), .075, "2c3338", 6); pret(Vector3(s * .2, .92, 0), Vector3(s * .3, .62, .1), .055, k, 6)
	pion([[1.0, .001, k], [.98, .13, k], [.9, .19, k], [.5, .15, k]], Vector3.ZERO, 10); kula(Vector3(0, 1.13, 0), .13, "e0b48c", 8); pion([[1.29, .001, k], [1.25, .1, k], [1.13, .145, k]], Vector3.ZERO, 10); for s in [1, -1]: kula(Vector3(s * .14, 1.13, 0), .045, "2a2f33", 6)
	tf = Transform3D.IDENTITY
func wyposazenie() -> void:
	# postumenty działek
	for q in [[-6.1, 19.0], [6.1, 19.0], [-6.3, -24.3], [6.3, -24.3]]: pion([[.62, .5, JAS], [.5, .56, JAS], [.36, .58, KAD], [.3, .78, KAD], [0, .82, KAD]], Vector3(q[0], D, q[1]), 16); pierscien(q[0], q[1], .95, 1.08, "c8452f", .04, 24)
	# ciągniki pokładowe, wóz strażacki, wózek z rakietami
	for q in [[3.1, 9.7, .15], [2.9, -13.6, -.2]]:
		tf = Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], D, q[1])); klocek(Vector3(0, .42, 0), Vector3(1.05, .34, 1.9), ZOL); klocek(Vector3(0, .66, .5), Vector3(.98, .2, .8), ZOL); klocek(Vector3(-.22, .72, -.35), Vector3(.4, .3, .4), "2a2f33"); klocek(Vector3(-.22, .95, -.55), Vector3(.4, .35, .08), "2a2f33"); pret(Vector3(-.22, .72, .0), Vector3(-.22, .98, -.12), .025, "2a2f33", 5); klocek(Vector3(0, .32, .98), Vector3(.9, .12, .06), "2a2f33")
		for s in [1, -1]: for z in [.6, -.6]: kolo(Vector3(s * .5, .22, z), .22, .18); klocek(Vector3(s * .34, .6, .92), Vector3(.14, .1, .06), "ffe9a8")
		kula(Vector3(.35, .8, -.7), .06, POM, 6)
	tf = Transform3D(Basis(Vector3.UP, .1), Vector3(2.95, D, 3.4)); klocek(Vector3(0, .5, 0), Vector3(1.0, .45, 2.3), "c8402c"); klocek(Vector3(0, .92, .7), Vector3(.95, .45, .8), "c8402c"); klocek(Vector3(0, .95, .75), Vector3(.98, .26, .74), OKN); klocek(Vector3(0, .8, -.45), Vector3(.5, .2, 1.2), JAS); pret(Vector3(0, .95, -.5), Vector3(0, 1.1, .35), .06, BIA)
	for s in [1, -1]: for z in [.7, -.7]: kolo(Vector3(s * .48, .25, z), .25, .2)
	tf = Transform3D(Basis(Vector3.UP, .5), Vector3(2.9, D, -3.6)); klocek(Vector3(0, .3, 0), Vector3(.7, .08, 1.6), ZOL); for s in [1, -1]: pocisk(Vector3(s * .18, .46, 0), .12, 1.6, BIA, "e8402a"); for z in [.55, -.55]: kolo(Vector3(s * .36, .16, z), .16, .1)
	tf = Transform3D.IDENTITY
	for q in [[-6.1, 13.7, ZOL, 1.2], [2.9, 7.2, "e8402a", -.9], [-6.2, 5.0, "5fb9c4", 1.6], [3.0, -1.0, ZOL, -1.4], [-6.1, -12.6, "e8402a", 1.3], [-5.6, -13.4, BIA, 2.0], [2.8, 12.9, "6fae58", -1.8], [1.6, 21.4, "5fb9c4", 2.6]]: czlowiek(q[0], q[1], q[2], q[3])
	# skrzynie, beczki i polery
	for q in [[6.3, 10.6], [6.4, 11.7], [5.4, 10.5], [6.2, -12.2], [5.2, -12.4]]: klocek(Vector3(q[0], D + .32, q[1]), Vector3(.85, .62, .85), "6c7452"); klocek(Vector3(q[0], D + .64, q[1]), Vector3(.9, .06, .9), "5a6143"); klocek(Vector3(q[0], D + .32, q[1]), Vector3(.88, .1, .88), "5a6143")
	for q in [[6.5, -13.5], [6.0, -13.7], [6.4, -14.1]]: pion([[.72, .001, POM], [.72, .22, POM], [.5, .22, POM], [.48, .24, POM], [.44, .22, POM], [0, .22, POM]], Vector3(q[0], D, q[1]), 12)
	for s in [1, -1]: for z in [-25.6, 22.4]: var x: float = z_tabeli(KSZT, z)[2] - .55; for e in [-.18, .18]: pion([[.34, .001, "2a2f33"], [.34, .13, "2a2f33"], [.26, .13, "2a2f33"], [.24, .09, "2a2f33"], [0, .1, "2a2f33"]], Vector3(s * x, D, z + e), 10)
	pret(Vector3(0, D, 28.7), Vector3(0, D + 1.9, 29.0), .035, BIA, 5); kula(Vector3(0, D + 1.9, 29.0), .06, "ffffff", 6)
	# łodzie ratunkowe na żurawikach i kapsuły z tratwami na lewej burcie
	const L := [[1.5, .35, .05, .1, .1, 2], [1.35, .32, .26, .22, .22, 2.3], [.6, .3, .42, .34, .34, 2.6], [-.9, .3, .42, .36, .34, 2.6], [-1.45, .32, .34, .26, .26, 2.4], [-1.55, .32, .2, .16, .16, 2]]
	for z in [-17.2, -8.6, 8.0, 13.4]:
		tf = Transform3D(Basis.IDENTITY, Vector3(-7.55, 2.3, z)); bryla(L, func(_z, st): return POM if st > -8 else BIA); for i in 4: naklejka(L, .75 - i * .45, .5 - i * .45, 8, 38, OKN, .014)
		for e in [.85, -.85]: rura([Vector3(.7, 1.2, e), Vector3(.05, 1.35, e), Vector3(-.05, .7, e)], .06, JAS, 6)
	for i in 6: tf = Transform3D(Basis.IDENTITY, Vector3(7.75, 3.05, -9.5 + i * 1.5)); toczone([[.5, .001, BIA], [.48, .22, BIA], [.05, .24, BIA], [.05, .25, CIE], [-.05, .25, CIE], [-.05, .24, BIA], [-.48, .22, BIA], [-.5, .001, BIA]], Vector3.ZERO, 12)
	tf = Transform3D.IDENTITY
func zaparkowane() -> void: # dwie Cobry ze złożonymi łopatami
	for q in [[-6.0, .5], [-19.0, .5]]:
		var b := tr.size(); mniej = .55; cobra_kadlub(); kula(Vector3(0, -.56, 2.175), .19, "474b2f"); karabin(Vector3(0, -.59, 2.45), 1.0, .06); klocek(Vector3(0, 2.32, -.39), Vector3(.24, .14, 1.3), "474b2f"); for s in [1, -1]: klocek(Vector3(0, 2.3, -.39 + s * 2.4), Vector3(.44, .05, 3.6), "26292a"); klocek(Vector3(0, 2.3, -.39 + s * 4.3), Vector3(.44, .05, .3), PIASEK)
		mniej = 1.0; klocek(Vector3(.32, 1.977, -5.568), Vector3(.03, 1.7, .2), "262a2b", Basis(Vector3.RIGHT, .5))
		var P := Transform3D(Basis(Vector3.UP, q[1]), Vector3(-1.8, D + 1.13, q[0] + .6)); for i in range(b, tr.size()): var t: Array = tr[i]; for j in 3: t[j] = P * t[j]; t[3][j] = P.basis * t[3][j]
func _init() -> void:
	kadl(); malunek(); wieza(); wyposazenie(); zaparkowane()
	var P := Transform3D(Basis(Vector3.UP, PI / 2), Vector3(4, 0, 152)); for t in tr: for j in 3: t[j] = P * t[j]; t[3][j] = P.basis * t[3][j]
	zapisz("okret")
	# radar: wygięta kratownica, środek obrotu w radar_okretu
	for i in 7: var a := (i - 3) * .17; klocek(Vector3(sin(a) * 2.6, .05, cos(a) * 2.6 - 2.5), Vector3(.46, .8, .06), BIA, Basis(Vector3.UP, a)); klocek(Vector3(sin(a) * 2.6, .05, cos(a) * 2.6 - 2.45), Vector3(.05, .84, .1), JAS, Basis(Vector3.UP, a))
	for y in [-.36, .05, .46]: for i in 6: var a := (i - 2.5) * .17; klocek(Vector3(sin(a) * 2.6, y, cos(a) * 2.6 - 2.45), Vector3(.46, .05, .1), JAS, Basis(Vector3.UP, a))
	pret(Vector3(0, -.62, 0), Vector3(0, -.2, 0), .13, "2a2f33"); pret(Vector3(0, -.3, 0), Vector3(0, .05, .55), .05, JAS); klocek(Vector3(0, .05, .6), Vector3(.2, .16, .16), "c8402c"); klocek(Vector3(0, -.38, -.1), Vector3(.5, .22, .5), CIE); zapisz("okret_radar")
	# działko obrony bliskiej: podstawa z kopułą radaru i osobno lufy
	const W := "f1f0ea"; pion([[.3, .62, JAS], [.05, .68, JAS], [0, .68, CIE]], Vector3.ZERO, 18)
	for s in [1, -1]: plat([[Vector3(s * .54, .2, .62), 1.2, .2, Vector3.RIGHT], [Vector3(s * .54, 1.0, .5), 1.05, .2, Vector3.RIGHT], [Vector3(s * .5, 1.75, .3), .8, .18, Vector3.RIGHT]], func(_i, _j, _g): return JAS, 1.0); toczone([[.05, .001, CIE], [.05, .24, CIE], [-.02, .27, CIE]], Vector3(s * .66, 1.05, .22), 14, Vector3.ONE, Basis(Vector3.UP, s * PI / 2))
	klocek(Vector3(0, 1.62, -.08), Vector3(.98, .5, .86), KAD); klocek(Vector3(0, 1.62, .36), Vector3(.5, .3, .1), OKN); pion([[3.55, .001, W], [3.5, .2, W], [3.36, .36, W], [3.14, .47, W], [2.9, .51, W], [2.72, .51, W], [2.7, .53, JAS], [2.62, .53, JAS], [2.6, .51, W], [1.95, .51, W], [1.93, .55, JAS], [1.82, .55, JAS]], Vector3(0, 0, -.1), 22)
	klocek(Vector3(0, 2.25, .42), Vector3(.34, .5, .06), "d8d6cc"); zapisz("okret_dzialko")
	klocek(Vector3(0, 0, .2), Vector3(.46, .4, .8), "444c51"); toczone([[.3, .001, "2a2f33"], [.3, .32, "2a2f33"], [.24, .36, JAS], [-.24, .36, JAS], [-.3, .32, "2a2f33"], [-.3, .001, "2a2f33"]], Vector3(0, -.42, .12), 18, Vector3.ONE, Basis(Vector3.UP, PI / 2)); karabin(Vector3(0, 0, .75), 1.5, .1); toczone([[.1, .19, JAS], [-.3, .22, JAS]], Vector3(0, 0, .8), 14); zapisz("okret_dzialko_l")
	quit()
