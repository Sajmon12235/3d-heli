extends "res://narzedzia/wrogowie.gd"
# Buduje drzewa, skały i zabudowę plansz: grafika/s_<nazwa>.res. Pozycje są w dane/swiat<n>.txt, materiał w shadery/bryla.gdshader.
# godot --headless --path godot -s narzedzia/swiat.gd [-- nazwy]
# Rodzaj powierzchni to dwie ostatnie cyfry koloru: k("b5583f", CEGLA).
const CEGLA := 1; const DACH := 2; const TYNK := 3; const BLACHA := 4; const BETON := 5; const OKNO := 6; const LISC := 7; const SKALA := 8; const MECH := 9; const PAPA := 10; const DESKI := 11; const LAMPA := 12; const STRZECHA := 13; const PIORO := 14
var los := RandomNumberGenerator.new(); var szu := FastNoiseLite.new()
static func k(c: String, id: int) -> String: return c + "%02x" % roundi(id / 16.0 * 255)
func siatka(nazwa: String, l: Array) -> void:
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in l: for i in 3: t.set_uv(q[5][i] if q.size() > 5 else Vector2.ZERO); t.set_color(q[4]); t.set_normal(q[3][i]); t.add_vertex(q[i])
	t.index(); var m := t.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); print(nazwa, ": ", l.size(), " trójkątów, ", m.get_aabb().size.snappedf(.1)); ResourceSaver.save(m, "res://grafika/%s.res" % nazwa, ResourceSaver.FLAG_COMPRESS)
func czworo(p: Array, uv: Array, c: String, n := []) -> void: # czworokąt z UV, p po kolei zgodnie z zegarem od zewnątrz
	p = p.map(func(v): return tf * v); var nn: Vector3 = (p[3] - p[0]).cross(p[1] - p[0]).normalized() if n.is_empty() else Vector3.ZERO; var N: Array = [nn, nn, nn, nn] if n.is_empty() else n.map(func(v): return (tf.basis * v).normalized()); var kol := Color(c)
	tr.append([p[0], p[1], p[2], [N[0], N[1], N[2]], kol, [uv[0], uv[1], uv[2]]]); tr.append([p[0], p[2], p[3], [N[0], N[2], N[3]], kol, [uv[0], uv[2], uv[3]]])
func okno(o: Vector3, w: float, h: float, kat: float, rama := "e9e4d8", parapet := "") -> void: # kat: 0 patrzy w +z, PI/2 w +x
	var b := Basis(Vector3.UP, kat); var x := b.x * w / 2; var y := Vector3(0, h / 2, 0); czworo([o - x + y, o + x + y, o + x - y, o - x - y], [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)], k(rama, OKNO))
	if parapet: klocek(o + b.z * .05 - Vector3(0, h / 2 + .04, 0), Vector3(w + .16, .08, .2), parapet, b)
func okna(w: float, d: float, h0: float, fh: float, n: int, krok: float, ow: float, oh: float, rama: String, parapet := "", pomin := Callable()) -> void: # rzędy okien na czterech ścianach
	for s in 4:
		var kat := s * PI / 2; var dl := w if s % 2 == 0 else d; var gl := d if s % 2 == 0 else w; var ile := int((dl - .8) / krok); var b := Basis(Vector3.UP, kat)
		for i in n: for j in ile:
			if pomin.is_valid() and pomin.call(s, i, j, ile): continue
			okno(b * Vector3((j - (ile - 1) / 2.0) * krok, h0 + (i + .5) * fh, gl / 2 + .03), ow, oh, kat, rama, parapet)
func attyka(w: float, d: float, h: float, c: String, papa := "6a6762", wys := .45, gr := .3) -> void: # dach płaski z murkiem
	klocek(Vector3(0, h + .02, 0), Vector3(w - .1, .06, d - .1), k(papa, PAPA))
	for s in [1, -1]: klocek(Vector3(0, h + wys / 2, s * (d / 2 - gr / 2 + .08)), Vector3(w + .16, wys, gr), c); klocek(Vector3(s * (w / 2 - gr / 2 + .08), h + wys / 2, 0), Vector3(gr, wys, d + .16 - gr * 2), c)
func klima(o: Vector3, s := 1.0) -> void: # klimatyzator z wentylatorem
	klocek(o + Vector3(0, .42 * s, 0), Vector3(1.5, .7, 1.2) * s, "b9bdb9"); klocek(o + Vector3(0, .04, 0), Vector3(1.3, .1, 1) * s, "4a4d4c"); pion([[.86 * s, .001, "2b2e2f"], [.86 * s, .4 * s, "8d9290"], [.86 * s, .48 * s, "8d9290"], [.76 * s, .48 * s, "8d9290"]], o, 12)
	for i in 3: klocek(o + Vector3(0, (.25 + i * .17) * s, .605 * s), Vector3(1.2 * s, .06, .02), "6d7270")
func komin(o: Vector3, h := .7, r := .12) -> void: pion([[h + .1, .001, "7d8180"], [h + .08, r * 1.9, "9aa09e"], [h, r * 1.9, "7d8180"], [h, r, "8b908e"], [0, r, "8b908e"]], o, 8)
func kulka(o: Vector3, r: float, c: String, n := 6) -> void: pion([[r, .001, c], [r * .5, r * .87, c], [-r * .5, r * .87, c], [-r, .001, c]], o, n)
func rura(p: Array, r: float, c: String, n := 8) -> void: for i in p.size() - 1: pret(p[i], p[i + 1], r, c, n)
func antenka(o: Vector3) -> void: pret(o, o + Vector3(0, 2.2, 0), .03, "5a5f60", 5); for i in 3: pret(o + Vector3(-.5 + i * .1, 1.5 + i * .25, 0), o + Vector3(.5 - i * .1, 1.5 + i * .25, 0), .022, "5a5f60", 4)
func talerz(o: Vector3) -> void: pret(o, o + Vector3(0, .5, 0), .05, "6d7270", 6); toczone([[.12, .5, "dfe0da"], [.03, .3, "dfe0da"], [0, .001, "cfd0ca"]], o + Vector3(0, .75, 0), 12, Vector3.ONE, Basis(Vector3.UP, .8) * Basis(Vector3.RIGHT, -.7))

# ---------- rośliny ----------
func kepa(o: Vector3, r: Vector3, c: String, ziarno: float, a := 9, b := 6) -> void: # bryła liści: elipsoida pomarszczona szumem, normalne gładkie
	var P := []; var kol := Color(c)
	for i in b + 1:
		var w := []
		for j in a: var f := PI * i / b; var g := TAU * (j + (i % 2) * .5) / a; var n := Vector3(sin(f) * cos(g), cos(f), sin(f) * sin(g)); var q := 1 + szu.get_noise_3dv(n * 90 + Vector3.ONE * ziarno * 71) * .55; w.append([o + n * r * q, (n * Vector3(1 / r.x, 1 / r.y, 1 / r.z)).normalized()])
		P.append(w)
	for i in b: for j in a:
		var e: Array = P[i][j]; var f: Array = P[i][(j + 1) % a]; var g: Array = P[i + 1][(j + 1) % a]; var h: Array = P[i + 1][j]
		var L := [[e, g, h], [e, f, g]] if i % 2 == 0 else [[e, f, h], [f, g, h]]
		for t in L:
			if (t[0][0] - t[1][0]).length() < 1e-4 or (t[1][0] - t[2][0]).length() < 1e-4 or (t[0][0] - t[2][0]).length() < 1e-4: continue
			if (t[2][0] - t[0][0]).cross(t[1][0] - t[0][0]).dot(t[0][1]) < 0: t = [t[0], t[2], t[1]]
			var cien: Array = t.map(func(v): return v[0].y); var j2: float = clampf(((cien[0] + cien[1] + cien[2]) / 3 - o.y) / r.y * .28 + .92, .62, 1.2); var kk := Color(kol.r * j2, kol.g * j2, kol.b * j2, kol.a).clamp(); tr.append([t[0][0], t[1][0], t[2][0], [t[0][1], t[1][1], t[2][1]], kk])
func pioro(o: Vector3, kat: float, dl: float, sz: float, wznos: float, opad: float, c: String, seg := 5) -> void: # łukowaty liść z dwóch połówek
	var os := Vector3(cos(kat), 0, sin(kat)); var bok2 := Vector3(-os.z, 0, os.x); var P := []
	for i in seg + 1: var u := float(i) / seg; var g := sz * (sin(clampf(u * 1.15 + .08, 0, 1) * PI) * .85 + .15 * (1 - u)); var s := o + os * dl * (u - opad * u * u * .14) + Vector3.UP * (wznos * u * dl - opad * u * u * dl); P.append([s, bok2 * g / 2, g])
	for i in seg: for e in [1, -1]:
		var a: Array = P[i]; var b: Array = P[i + 1]; var v0 := float(i) / seg; var v1 := float(i + 1) / seg; var da := Vector3(0, a[2] * .2, 0); var db := Vector3(0, b[2] * .2, 0); var n: Vector3 = (Vector3.UP * 1.1 + bok2 * e * .35 + os * (v0 - .3) * .5).normalized(); var p := [a[0], b[0], b[0] + b[1] * e - db, a[0] + a[1] * e - da]; var uv := [Vector2(.5, v0), Vector2(.5, v1), Vector2(.5 + .5 * e, v1), Vector2(.5 + .5 * e, v0)]
		if (p[3] - p[0]).cross(p[1] - p[0]).y < 0: p = [p[0], p[3], p[2], p[1]]; uv = [uv[0], uv[3], uv[2], uv[1]]
		czworo(p, uv, k(c, PIORO), [n, n, n, n])
func pien(p: Array, r0: float, r1: float, c: String, n := 7) -> void: # gięty pień: punkty od dołu
	var t := []; var L := p.size()
	for i in L - 1: for j in n:
		var q := []; for e in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]: var a: float = TAU * (e[1] % n) / n; var r: float = lerpf(r0, r1, float(e[0]) / (L - 1)) * (1.12 if e[0] % 2 else .94); q.append(p[e[0]] + Vector3(cos(a) * r, 0, sin(a) * r))
		var kk := c if i % 2 else Color(c).darkened(.13).to_html(false); t.append([q[0], q[2], q[1], kk]); t.append([q[0], q[3], q[2], kk])
	czesc(t)
func palma(nr: int) -> void:
	los.seed = 40 + nr; var g := los.randf_range(.3, .8); var p := []; for i in 7: var u := i / 6.0; p.append(Vector3(g * u * u, 4.3 * u, g * .3 * sin(u * 3)))
	pien(p, .24, .13, "8d6a4b"); pion([[.18, .001, "8d6a4b"], [.1, .3, "8d6a4b"], [-.12, .36, "7a5a40"], [-.2, .2, "7a5a40"]], Vector3.ZERO, 7); var o: Vector3 = p[-1]; kulka(o + Vector3(0, -.05, 0), .22, "6f7a35")
	for i in 4: var a := i * 1.6; kulka(o + Vector3(cos(a) * .24, -.22, sin(a) * .24), .13, "7b5230", 5)
	for i in 7: pioro(o, TAU * i / 7 + los.randf_range(-.2, .2), los.randf_range(2.3, 2.8), .95, .42, los.randf_range(.72, .95), ["5f8a36", "507a30", "6d963d"][i % 3])
	for i in 5: pioro(o, TAU * i / 5 + .4, los.randf_range(1.8, 2.2), .8, .85, .75, ["79a145", "6a9640"][i % 2], 4)
	for i in 4: pioro(o - Vector3(0, .1, 0), TAU * i / 4 + .9, 1.7, .7, -.2, .75, "93803f", 3)
func drzewo(nr: int) -> void:
	los.seed = 9 + nr; pien([Vector3.ZERO, Vector3(.03, .7, 0), Vector3(0, 1.4, .04), Vector3(.05, 2.1, 0)], .2, .12, "6e5440"); for i in 3: var a := i * 2.1 + nr; pret(Vector3(0, 1.4, 0), Vector3(cos(a) * .7, 2.3, sin(a) * .7), .06, "6e5440", 5)
	var K := ["5d8c36", "4f7e30", "6c9a3e", "456f2c"]; kepa(Vector3(0, 2.75, 0), Vector3(1.15, .95, 1.15), k(K[nr % 4], LISC), nr + .1, 10, 6)
	for i in 4: var a := i * 1.57 + nr * .7; kepa(Vector3(cos(a) * .75, 2.35 + los.randf_range(0, .6), sin(a) * .75), Vector3.ONE * los.randf_range(.58, .78), k(K[(nr + i) % 4], LISC), i + nr * 5.3, 7, 5)
	kepa(Vector3(.15, 3.5, -.1), Vector3(.75, .6, .75), k(K[(nr + 2) % 4], LISC), nr * 3 + 9, 8, 5)
func puszcza(nr: int) -> void: # wysokie drzewo dżungli z przyporami i lianami
	los.seed = 77 + nr; pien([Vector3.ZERO, Vector3(.05, 1.2, 0), Vector3(0, 2.4, .1), Vector3(.12, 3.6, 0)], .36, .22, "6a5542", 8); for i in 5: var a := TAU * i / 5; bryla_przypora(a)
	for i in 4: var a := i * 1.6 + nr; pret(Vector3(.05, 2.7, 0), Vector3(cos(a) * 1.4, 4, sin(a) * 1.4), .1, "6a5542", 5)
	var K := ["3f7430", "4c8636", "35662b", "5d973f"]; kepa(Vector3(0, 4.7, 0), Vector3(1.9, 1.2, 1.9), k(K[nr % 4], LISC), nr + 4.0, 11, 6)
	for i in 5: var a := i * 1.26 + nr; kepa(Vector3(cos(a) * 1.5, 4.1 + los.randf_range(0, .7), sin(a) * 1.5), Vector3(1.05, .75, 1.05) * los.randf_range(.85, 1.15), k(K[(nr + i) % 4], LISC), i * 3 + nr, 8, 5)
	kepa(Vector3(.2, 5.8, .1), Vector3(1.1, .7, 1.1), k(K[3 - nr % 2], LISC), nr * 2 + 31, 8, 5)
	for i in 3: var a := i * 2 + .5; pret(Vector3(cos(a) * 1.3, 4, sin(a) * 1.3), Vector3(cos(a) * 1.25, 1.6 + i * .4, sin(a) * 1.25), .025, "4a6a30", 4)
func bryla_przypora(a: float) -> void: var d := Vector3(cos(a), 0, sin(a)); var b := Vector3(-d.z, 0, d.x) * .06; czesc([[d * .9 + b, d * .9 - b, Vector3(0, 1.3, 0) + d * .2, "5e4a39"], [d * .9 + b, Vector3(0, 1.3, 0) + d * .2, b, "5e4a39"], [d * .9 - b, -b, Vector3(0, 1.3, 0) + d * .2, "5e4a39"]], false)
func sosna() -> void:
	pien([Vector3.ZERO, Vector3(0, .6, 0), Vector3(0, 1.2, 0)], .17, .13, "5f4937")
	for i in 5:
		var y := .75 + i * .68; var r := 1.35 - i * .23
		for j in 9 - i: pioro(Vector3(0, y + .55, 0), TAU * j / (9 - i) + i * .5, r, .75 - i * .07, -.18, .32, ["2f5f37", "3a6f40", "2a5531"][(i + j) % 3], 3)
	kepa(Vector3(0, 2.1, 0), Vector3(.62, 1.7, .62), k("2c5a34", LISC), 3.3, 7, 5)
func krzak(nr: int) -> void: # suchy krzak na pustyni
	los.seed = nr; for i in 9: pioro(Vector3.ZERO, TAU * i / 9 + los.randf_range(-.2, .2), los.randf_range(.75, 1.1), .3, los.randf_range(.6, 1.0), .5, ["8f8a4a", "a39a55", "7a7c40"][i % 3], 3)
	kepa(Vector3(.1, .2, 0), Vector3(.38, .3, .38), k("868348", LISC), nr + .6, 6, 4)
func paproc(nr: int) -> void:
	los.seed = 5 + nr; for i in 9: pioro(Vector3.ZERO, TAU * i / 9 + los.randf_range(-.15, .15), los.randf_range(1.05, 1.4), .52, los.randf_range(.65, .95), .8, ["4f9138", "3c7a2f", "62a545"][i % 3], 4)
	for i in 4: pioro(Vector3(0, .05, 0), i * 1.6, .7, .35, 1.3, .7, "79b552", 3)
func trawa() -> void: for i in 8: pioro(Vector3.ZERO, i * .8, .7 + (i % 3) * .12, .2, 1.0, .75, ["9db35a", "86a04a", "b3c06c"][i % 3], 2)

# ---------- skały ----------
func skalka(o: Vector3, r: Vector3, c: Array, ziarno: float, id: int, a := 9, b := 5) -> void: # głaz: ściany płaskie, spłaszczony spód
	var P := []
	for i in b + 1:
		var w := []
		for j in a: var f := PI * i / b; var g := TAU * (j + (i % 2) * .5) / a; var n := Vector3(sin(f) * cos(g), cos(f), sin(f) * sin(g)); var q := 1 + szu.get_noise_3dv(n * 55 + Vector3.ONE * ziarno * 37) * .9; var v := n * q; v.y = maxf(v.y, -.25); w.append(o + v * r)
		P.append(w)
	var t := []; var p0 := prog; prog = .93
	for i in b: for j in a: var e: Vector3 = P[i][j]; var f: Vector3 = P[i][(j + 1) % a]; var g: Vector3 = P[i + 1][(j + 1) % a]; var h: Vector3 = P[i + 1][j]; var kk := k(c[(i * 3 + j) % c.size()], id); t.append([e, g, f, kk]); t.append([e, h, g, kk])
	czesc(t); prog = p0
func glaz(nr: int, id: int, c: Array) -> void:
	los.seed = nr; skalka(Vector3(0, .35, 0), Vector3(1, .72, .85), c, nr + .5, id); if nr % 2: skalka(Vector3(.95, .18, .5), Vector3(.45, .36, .4), c, nr + 7.5, id, 7, 4)
	skalka(Vector3(-.85, .12, .55), Vector3(.28, .22, .3), c, nr + 3.5, id, 6, 4); skalka(Vector3(.2, .1, 1.05), Vector3(.2, .16, .18), c, nr + 11.5, id, 6, 4)
func stol(nr: int, asp: float, id: int, c: Array) -> void: # skała stołowa o promieniu 1 i wysokości asp: warstwy, żleby i piarg u stóp
	var n := 34; var PR := [[1.3, 0.0], [1.2, .1], [1.1, .24], [1.05, .3], [1.045, .42], [1.0, .47], [.985, .6], [1.0, .64], [.945, .7], [.93, .84], [.955, .88], [.94, .97], [.86, 1.0], [.5, 1.01]]; var P := []
	for i in PR.size():
		var w := []; for j in n:
			var a := TAU * j / n; var kie := Vector3(cos(a), 0, sin(a)); var z := szu.get_noise_3dv(kie * 60 + Vector3(nr * 50, 0, 0)); var zl := absf(szu.get_noise_3dv(kie * 190 + Vector3(0, nr * 40, 0))); var u: float = PR[i][1]
			var r: float = PR[i][0] * (1 + z * .22) - (.16 - minf(zl, .16)) * .75 * sin(clampf(u, .08, 1) * PI * .9) + szu.get_noise_3dv(kie * 260 + Vector3(0, i * 9, nr * 9)) * .05
			w.append(Vector3(kie.x * r, u * asp * (1 + szu.get_noise_3dv(kie * 80 + Vector3(9, nr * 9, i)) * (.1 if u > .05 else 0.0)), kie.z * r))
		P.append(w)
	var t := []; var p0 := prog; prog = .9
	for i in PR.size() - 1: for j in n: var j2 := (j + 1) % n; var kk := k(c[mini(i, c.size() - 1)], id); t.append([P[i][j], P[i + 1][j2], P[i][j2], kk]); t.append([P[i][j], P[i + 1][j], P[i + 1][j2], kk])
	var s := Vector3(0, asp * 1.015, 0); for j in n: t.append([P[-1][j], s, P[-1][(j + 1) % n], k(c[-1], id)])
	czesc(t); prog = p0; los.seed = nr
	for i in 11: var a := los.randf() * TAU; var r := los.randf_range(1.18, 1.42); skalka(Vector3(cos(a) * r, .02, sin(a) * r), Vector3.ONE * los.randf_range(.04, .11), c.slice(0, 4), i + nr * 13.0, id, 6, 4)

# ---------- zabudowa ----------
func dom_pustynny(kopula: bool) -> void:
	var S := k("e6cda0", TYNK); var S2 := k("dcbf8e", TYNK); klocek(Vector3(0, 1.2, 0), Vector3(4.2, 2.4, 3.6), S); attyka(4.2, 3.6, 2.4, S2, "c2a274", .32, .26)
	for i in 6: pret(Vector3(-1.75 + i * .7, 2.1, 1.7), Vector3(-1.75 + i * .7, 2.1, 2.08), .06, "7a5a3c", 6)
	klocek(Vector3(.75, .78, 1.81), Vector3(1.0, 1.56, .06), S2); klocek(Vector3(.75, .74, 1.85), Vector3(.78, 1.46, .05), k("3f6d6a", DESKI)); klocek(Vector3(.75, .05, 2.05), Vector3(1.1, .1, .5), k("cdb488", BETON))
	for q in [[Vector3(-.9, 1.35, 1.83), 0.0], [Vector3(2.13, 1.35, .7), PI / 2], [Vector3(2.13, 1.35, -.8), PI / 2], [Vector3(-2.13, 1.35, 0), -PI / 2], [Vector3(-.6, 1.35, -1.83), PI]]:
		okno(q[0], .62, .8, q[1], "6b4a30", "d2b483"); var b := Basis(Vector3.UP, q[1]); for s in [1, -1]: klocek(q[0] + b * Vector3(s * .48, 0, .03), Vector3(.3, .82, .05), k("4b7a74", DESKI), b)
	if kopula: pion([[1.32, .001, S], [1.27, .3, S], [1.08, .72, S], [.75, 1.0, S], [.3, 1.14, S], [.25, 1.24, S2], [0, 1.24, S2]], Vector3(-.75, 2.42, -.4), 16); pret(Vector3(-.75, 3.7, -.4), Vector3(-.75, 4.15, -.4), .035, "b08d3e", 6)
	else: klocek(Vector3(-.95, 3.2, -.6), Vector3(1.9, 1.6, 1.9), S); tf = Transform3D(Basis.IDENTITY, Vector3(-.95, 0, -.6)); attyka(1.9, 1.9, 4.0, S2, "c2a274", .26, .2); tf = Transform3D.IDENTITY; okno(Vector3(-.95, 3.3, .38), .5, .6, 0, "6b4a30", "d2b483"); okno(Vector3(.03, 3.3, -.6), .5, .6, PI / 2, "6b4a30", "d2b483")
	for q in [[.35, .15], [1.85, .15], [.35, 1.45], [1.85, 1.45]]: pret(Vector3(q[0], 2.45, q[1]), Vector3(q[0], 3.55, q[1]), .04, "6b4a30", 5)
	for i in 6: klocek(Vector3(.4 + i * .28, 3.55 - absf(i - 2.5) * .02, .8), Vector3(.28, .04, 1.6), "c5523a" if i % 2 else "e8d9b8")
	for q in [[1.75, 1.95, .2], [-1.75, 2.0, .24], [-1.4, 2.15, .16]]: pion([[q[2] * 2.2, .001, "5e3a26"], [q[2] * 2.2, q[2] * .6, "b0683f"], [q[2] * 1.7, q[2] * .55, "b0683f"], [q[2] * 1.1, q[2], "b0683f"], [0, q[2] * .55, "9a5834"]], Vector3(q[0], 0, q[1]), 9)
	for i in 6: klocek(Vector3(-2.35, .2 + i * .4, 1.4 - i * .45), Vector3(.5, .4 + i * .8 if false else .4, .45), S2)
func chata() -> void:
	var D := k("9a744a", DESKI); var B := "6d5038"
	for x in [-1.7, 1.7]: for z in [-1.3, 1.3]: pret(Vector3(x, 0, z), Vector3(x, 3.0, z), .09, B, 6)
	klocek(Vector3(0, 1.05, .3), Vector3(4, .14, 3.8), D); klocek(Vector3(0, 1.95, -.2), Vector3(3.1, 1.7, 2.4), k("b8935c", DESKI)); klocek(Vector3(.5, 1.8, 1.02), Vector3(.75, 1.35, .05), "3b2b1e"); okno(Vector3(-.8, 2.05, 1.03), .7, .6, 0, "5a4028", "7d5c3c"); okno(Vector3(1.58, 2.05, -.2), .8, .6, PI / 2, "5a4028", "7d5c3c")
	for x in [-1.95, 1.95]: pret(Vector3(x, 1.75, 2.1), Vector3(x, 1.75, -1.4), .045, B, 5)
	pret(Vector3(-1.95, 1.75, 2.1), Vector3(-.1, 1.75, 2.1), .045, B, 5); for x in [-1.95, -1.0, -.1, 1.95]: pret(Vector3(x, 1.1, 2.1), Vector3(x, 1.8, 2.1), .045, B, 5)
	for i in 5: klocek(Vector3(.9, .1 + i * .22, 3.0 - i * .19), Vector3(.9, .07, .22), D)
	pret(Vector3(.45, 0, 3.15), Vector3(.45, 1.1, 2.15), .05, B, 5); pret(Vector3(1.35, 0, 3.15), Vector3(1.35, 1.1, 2.15), .05, B, 5)
	var H := k("c2a05a", STRZECHA); var H2 := k("a5854a", STRZECHA) # dach czterospadowy w trzech warstwach
	for q in [[2.5, 2.35, 2.55, 3.1], [2.0, 1.85, 3.0, 3.55], [1.45, 1.25, 3.42, 4.15]]:
		var y0: float = q[2]; var y1: float = q[3]; var a := [Vector3(-q[0], y0, q[1]), Vector3(q[0], y0, q[1]), Vector3(q[0], y0, -q[1]), Vector3(-q[0], y0, -q[1])]; var s := .5 if q[0] > 1.5 else .55; var g := [Vector3(-q[0] * s, y1, q[1] * s if q[0] > 1.5 else .05), Vector3(q[0] * s, y1, q[1] * s if q[0] > 1.5 else .05), Vector3(q[0] * s, y1, -q[1] * s if q[0] > 1.5 else -.05), Vector3(-q[0] * s, y1, -q[1] * s if q[0] > 1.5 else -.05)]; var t := []
		for i in 4: var j := (i + 1) % 4; var d := Vector3(0, -.16, 0); t.append([a[i], g[i], g[j], H]); t.append([a[i], g[j], a[j], H]); t.append([a[i], a[j], a[j] + d, H2]); t.append([a[i], a[j] + d, a[i] + d, H2])
		t.append([a[0] + Vector3(0, -.16, 0), a[1] + Vector3(0, -.16, 0), a[2] + Vector3(0, -.16, 0), H2]); t.append([a[0] + Vector3(0, -.16, 0), a[2] + Vector3(0, -.16, 0), a[3] + Vector3(0, -.16, 0), H2]); t.append([g[0], g[3], g[2], H]); t.append([g[0], g[2], g[1], H]); czesc(t)
	pret(Vector3(-.95, 4.15, 0), Vector3(.95, 4.15, 0), .11, "8f7340", 6); pion([[.75, .001, "3f7f98"], [.7, .3, "8a5e38"], [.35, .34, "8a5e38"], [0, .28, "8a5e38"]], Vector3(-2.3, 0, 1.6), 10)
func balkon(o: Vector3, w: float, kat: float, c: String) -> void:
	var b := Basis(Vector3.UP, kat); klocek(o + b.z * .5, Vector3(w, .12, 1.0), c, b); klocek(o + b.z * .97 + Vector3(0, .62, 0), Vector3(w, .06, .06), "4a5052", b); for s in [1, -1]: klocek(o + b * Vector3(s * (w / 2 - .03), .62, .5), Vector3(.06, .06, 1), "4a5052", b)
	klocek(o + b.z * .97 + Vector3(0, .34, 0), Vector3(w - .05, .46, .03), "9db4b8", b); if los.randf() < .6: kepa(o + b * Vector3(w * .3, .3, .7), Vector3(.22, .22, .22), k("5d8c36", LISC), los.randf() * 9, 6, 4)
func drzwi_klatki(o: Vector3, kat := 0.0, c := "5f4334") -> void: var b := Basis(Vector3.UP, kat); klocek(o + Vector3(0, 1.0, 0) + b.z * .04, Vector3(1.7, 2.0, .08), "d9d4c6", b); klocek(o + Vector3(0, .92, 0) + b.z * .08, Vector3(1.3, 1.75, .06), c, b); okno(o + Vector3(-.3, 1.15, 0) + b.z * .13, .45, .9, kat, c); okno(o + Vector3(.3, 1.15, 0) + b.z * .13, .45, .9, kat, c); klocek(o + Vector3(0, 2.15, 0) + b.z * .5, Vector3(2.1, .12, 1.0), "8d9290", b); klocek(o + Vector3(0, .08, 0) + b.z * .5, Vector3(2, .16, .9), k("b9b5a8", BETON), b)
func blok_a() -> void: # kamienica z balkonami
	los.seed = 3; var S := k("dccdaa", TYNK); var C := "c0a27e"; klocek(Vector3(0, 3.35, 0), Vector3(12, 6.7, 8), S); klocek(Vector3(0, .45, 0), Vector3(12.14, .9, 8.14), k("a08a74", CEGLA)); for i in 2: klocek(Vector3(0, .85 + (i + 1) * 1.95 - .02, 0), Vector3(12.16, .14, 8.16), C)
	okna(12, 8, .8, 1.95, 3, 1.75, .95, 1.15, "f0ebdf", "cfc0a0", func(s, i, j, n): return s == 0 and i == 0 and j == n / 2); drzwi_klatki(Vector3(0, 0, 4.0)); for i in [1, 2]: for x in [-3.5, 3.5]: balkon(Vector3(x, .95 + i * 1.95 - .1, 4.0), 2.9, 0, C); balkon(Vector3(-x, .95 + i * 1.95 - .1, -4.0), 2.9, PI, C)
	attyka(12, 8, 6.7, C); klima(Vector3(-4, 6.75, -1.6)); klima(Vector3(-2, 6.75, -1.6)); klima(Vector3(3.4, 6.75, 2)); klocek(Vector3(1.6, 7.45, -1.2), Vector3(2.4, 1.5, 2.4), S); klocek(Vector3(1.6, 8.25, -1.2), Vector3(2.7, .14, 2.7), C); klocek(Vector3(1.6, 7.3, .03), Vector3(.8, 1.2, .05), "6a7376"); antenka(Vector3(2.3, 8.3, -1.8)); talerz(Vector3(-.4, 6.75, 2.4)); komin(Vector3(5, 6.75, -2.6)); komin(Vector3(4.4, 6.75, -2.6)); for s in [1, -1]: pret(Vector3(5.7, 0, s * 4.07), Vector3(5.7, 6.7, s * 4.07), .07, "8f7b62", 6)
func blok_b() -> void: # ceglany blok ze zbiornikiem na wodę
	los.seed = 8; var S := k("a65f47", CEGLA); var C := "d8cdb8"; klocek(Vector3(0, 3.35, 0), Vector3(9, 6.7, 9), S); klocek(Vector3(0, .4, 0), Vector3(9.14, .8, 9.14), k("bdb6a6", BETON)); klocek(Vector3(0, 6.45, 0), Vector3(9.3, .2, 9.3), C)
	okna(9, 9, .8, 1.95, 3, 1.62, .85, 1.25, "ece7da", C, func(s, i, j, n): return s == 0 and i == 0 and j == n / 2 ); for s in 4: var b := Basis(Vector3.UP, s * PI / 2); for i in 3: for j in 5: klocek(b * Vector3((j - 2) * 1.62, .8 + (i + .5) * 1.95 + .7, 4.53), Vector3(1.05, .14, .08), C, b)
	drzwi_klatki(Vector3(0, 0, 4.5), 0, "2f4a5a"); attyka(9, 9, 6.7, C, "5f5d59")
	for x in [-.7, .7]: for z in [-.7, .7]: pret(Vector3(2.2 + x, 6.7, -2 + z), Vector3(2.2 + x * .9, 8.0, -2 + z * .9), .07, "5a4a3c", 5)
	pion([[10.3, .001, "6b5a4a"], [9.75, 1.15, "6b5a4a"], [9.7, 1.02, k("8f6a48", DESKI)], [8.0, 1.05, k("8f6a48", DESKI)], [7.95, .001, "6b5a4a"]], Vector3(2.2, 0, -2), 14); for y in [8.3, 9.2]: pion([[y + .05, 1.08, "4a4d4c"], [y - .05, 1.08, "4a4d4c"]], Vector3(2.2, 0, -2), 14)
	klima(Vector3(-2.6, 6.75, 1.8)); klima(Vector3(-2.6, 6.75, -.2)); komin(Vector3(0, 6.75, 3)); komin(Vector3(.6, 6.75, 3)); klocek(Vector3(-2, 7.3, -2.8), Vector3(2, 1.2, 1.8), S)
	for i in 3: klocek(Vector3(4.95, 1.9 + i * 1.95, 1.6), Vector3(.9, .06, 2.6), "4a4d4c"); klocek(Vector3(5.38, 2.4 + i * 1.95, 1.6), Vector3(.05, .05, 2.6), "4a4d4c"); klocek(Vector3(5.38, 2.15 + i * 1.95, 1.6), Vector3(.04, .04, 2.6), "4a4d4c"); if i: klocek(Vector3(4.95, .95 + i * 1.95, 1.6), Vector3(.5, .05, 2.6), "565a59", Basis(Vector3.RIGHT, .72)) # schody pożarowe
func biurowiec() -> void:
	var R := "dfe5e4"; klocek(Vector3(0, .4, 0), Vector3(9.4, .8, 9.4), k("c3c0b4", BETON)); klocek(Vector3(0, 3.9, 0), Vector3(8.6, 6.6, 8.6), "2f4a58")
	for s in 4:
		var kat := s * PI / 2; var b := Basis(Vector3.UP, kat)
		for i in 5: for j in 6: okno(b * Vector3((j - 2.5) * 1.42, .85 + (i + .5) * 1.27, 4.36), 1.38, 1.2, kat, "a9c2ca")
	for i in 6: klocek(Vector3(0, .85 + i * 1.27, 0), Vector3(8.95, .14, 8.95), R)
	for x in [-4.4, 4.4]: for z in [-4.4, 4.4]: klocek(Vector3(x, 3.9, z), Vector3(.5, 6.6, .5), R)
	klocek(Vector3(0, 7.3, 0), Vector3(9.2, .4, 9.2), R); klocek(Vector3(0, 7.52, 0), Vector3(8.7, .06, 8.7), k("6b6f70", PAPA)); pion([[7.68, .001, "565b5d"], [7.68, 2.7, "e8c04a"], [7.68, 2.9, "565b5d"], [7.5, 2.95, "565b5d"]], Vector3(.6, 0, .6), 24)
	for q in [[-.55, 0, .4, 2.0], [.55, 0, .4, 2.0], [0, 0, 1.2, .4]]: klocek(Vector3(.6 + q[0], 7.7, .6 + q[1]), Vector3(q[2], .04, q[3]), "f2efe2")
	klima(Vector3(-3.1, 7.55, -2.6)); klima(Vector3(-1.2, 7.55, -3.1)); antenka(Vector3(3.6, 7.5, -3.6)); klocek(Vector3(0, 1.1, 4.75), Vector3(3.6, .14, 1.4), R); for x in [-1.6, 1.6]: pret(Vector3(x, .8, 5.3), Vector3(x, 0, 5.3) if false else Vector3(x, 0, 5.35), .07, "8d9290", 6)
	for i in 3: klocek(Vector3(0, .12 + i * .24, 5.2 - i * .3), Vector3(4, .24, .6), k("b9b5a8", BETON))
func sklep() -> void:
	los.seed = 2; var S := k("d3c6aa", TYNK); klocek(Vector3(0, 1.65, 0), Vector3(12, 3.3, 8), S); klocek(Vector3(0, .25, 0), Vector3(12.12, .5, 8.12), k("8f8578", BETON)); attyka(12, 8, 3.3, "9d4636", "6a6762", .5)
	for i in 6: okno(Vector3(-4.75 + i * 1.9, 1.35, 4.04), 1.8, 1.7, 0, "3e4a4c")
	for i in 3: okno(Vector3(6.04, 1.35, 2.4 - i * 2.2), 1.9, 1.6, PI / 2, "3e4a4c")
	klocek(Vector3(.95, 1.05, 4.1), Vector3(1.5, 2.1, .1), "33413f"); okno(Vector3(.58, 1.1, 4.17), .66, 1.9, 0, "33413f"); okno(Vector3(1.32, 1.1, 4.17), .66, 1.9, 0, "33413f")
	for i in 16: var x := -5.6 + i * .747; var c := "c4452f" if i % 2 else "f1e8d4"; klocek(Vector3(x, 2.5, 4.75), Vector3(.747, .06, 1.5), c, Basis(Vector3.RIGHT, .32)); klocek(Vector3(x, 2.18, 5.45), Vector3(.747, .26, .04), c)
	klocek(Vector3(-2.6, 4.15, 3.85), Vector3(5, 1.1, .3), "e2a93b"); for i in 6: klocek(Vector3(-4.4 + i * .72, 4.15, 4.02), Vector3(.44, .5 + (i % 3) * .08, .05), "5a3322")
	for x in [-4.6, -.6]: pret(Vector3(x, 3.7, 3.7), Vector3(x, 4.6, 3.2), .05, "4a4d4c", 5)
	klima(Vector3(3, 3.35, -1.6), 1.15); klima(Vector3(.7, 3.35, -1.6), 1.15); klima(Vector3(3.6, 3.35, 1.4)); komin(Vector3(-4, 3.35, -2.4), .9, .2); komin(Vector3(-3.2, 3.35, -2.4), .6, .14); klocek(Vector3(-1.6, 3.55, -.6), Vector3(1.8, .4, 1.8), "9fb7be"); klocek(Vector3(-1.6, 3.77, -.6), Vector3(1.6, .08, 1.6), "c5dbe0")
	for i in 3: klocek(Vector3(-6.4, .35 + (i % 2) * .5, -2 + i * .8), Vector3(.7, .7, .7), k("a57b4c", DESKI))
	klocek(Vector3(-2, 1.3, -4.05), Vector3(2.6, 2.4, .1), k("7d8688", BLACHA))
func dom_szereg(c: Array, ceg: Array, dach: String, lustro: bool) -> void:
	los.seed = 5; for i in 3:
		var x := -4.0 + i * 4; var h := 3.7 + (.5 if i == 1 else 0.0); var S := k(c[i], CEGLA if ceg[i] else TYNK); klocek(Vector3(x, h / 2, 0), Vector3(3.96, h, 6.6), S); klocek(Vector3(x, .2, 0), Vector3(4.02, .4, 6.7), k("a29a8b", BETON))
		var D := k(dach, DACH); var t := []; var g := h + 1.75; var X := x - 2.06; var Y := x + 2.06; var z := 3.62; var y := h - .12 # połacie z okapem i szczytami
		t.append_array([[Vector3(X, y, z), Vector3(X, g, 0), Vector3(Y, g, 0), D], [Vector3(X, y, z), Vector3(Y, g, 0), Vector3(Y, y, z), D], [Vector3(Y, y, -z), Vector3(Y, g, 0), Vector3(X, g, 0), D], [Vector3(Y, y, -z), Vector3(X, g, 0), Vector3(X, y, -z), D]]); var d := Vector3(0, -.14, 0)
		for s in [[X, -1], [Y, 1]]: var q := [Vector3(s[0], y, z), Vector3(s[0], g, 0), Vector3(s[0], y, -z)]; t.append_array([[q[0], q[1], q[1] + d, "8a7458"], [q[0], q[1] + d, q[0] + d, "8a7458"], [q[1], q[2], q[2] + d, "8a7458"], [q[1], q[2] + d, q[1] + d, "8a7458"]])
		for s in [z, -z]: t.append_array([[Vector3(X, y, s), Vector3(Y, y, s), Vector3(Y, y - .14, s), "8a7458"], [Vector3(X, y, s), Vector3(Y, y - .14, s), Vector3(X, y - .14, s), "8a7458"]])
		t.append_array([[Vector3(X, y - .14, z), Vector3(Y, y - .14, z), Vector3(Y, y - .14, -z), "8a7458"], [Vector3(X, y - .14, z), Vector3(Y, y - .14, -z), Vector3(X, y - .14, -z), "8a7458"]]); dodaj(t.slice(0, 4), t[0][3] == "" or true if false else skierowane(t[0])); for q in t.slice(4): dodaj([q], false)
		for s in [1.98, -1.98]: for e in [[Vector3(x + s, h - .15, 3.28), Vector3(x + s, h - .15, -3.28), Vector3(x + s, g - .14, 0)]]: latka([[e[0], e[1], e[2], S]], Vector3(s, 0, 0))
		pret(Vector3(X, g + .02, 0), Vector3(Y, g + .02, 0), .1, "8d4030", 6); pret(Vector3(X, h - .22, 3.66), Vector3(Y, h - .22, 3.66), .08, "7d8486", 6)
		var dx := -.95 if (i % 2 == 0) != lustro else .95; klocek(Vector3(x + dx, .95, 3.33), Vector3(1.15, 1.8, .1), "ece6d8"); klocek(Vector3(x + dx, .9, 3.38), Vector3(.9, 1.6, .08), ["7a3b2c", "2f5560", "4d5a35"][i]); klocek(Vector3(x + dx, 1.95, 3.7), Vector3(1.4, .1, .8), "8d4030", Basis(Vector3.RIGHT, .2)); klocek(Vector3(x + dx, .1, 3.7), Vector3(1.2, .2, .7), k("b9b5a8", BETON))
		okno(Vector3(x - dx, 1.35, 3.34), 1.2, 1.1, 0, "f0ebdf", "e3dccb"); for e in [-.95, .95]: okno(Vector3(x + e, 2.95 + (.35 if i == 1 else 0.0), 3.34), .9, 1.0, 0, "f0ebdf", "e3dccb"); okno(Vector3(x + e, 2.9, -3.34), .9, 1.0, PI, "f0ebdf", "e3dccb"); okno(Vector3(x + e, 1.3, -3.34), .9, 1.0, PI, "f0ebdf", "e3dccb")
		klocek(Vector3(x + 1.1, g - .1, -1.0), Vector3(.7, 1.5, .6), k("8f4f3c", CEGLA)); klocek(Vector3(x + 1.1, g + .68, -1.0), Vector3(.84, .1, .74), "b9b2a4"); for e in [-.15, .15]: komin(Vector3(x + 1.1 + e, g + .72, -1.0), .2, .07)
		if i != 1: klocek(Vector3(x - .4, h + .75, 2.0), Vector3(1.2, 1.1, 1.3), S); okno(Vector3(x - .4, h + .8, 2.67), .8, .7, 0, "f0ebdf"); klocek(Vector3(x - .4, h + 1.36, 2.0), Vector3(1.45, .1, 1.55), "8d4030", Basis(Vector3.RIGHT, .08))
	for s in [1, -1]: for z in [1.4, -1.4]: okno(Vector3(s * 6.0, 1.9, z), .85, 1.05, s * PI / 2, "f0ebdf", "e3dccb")
func skierowane(q: Array) -> bool: return (q[1] - q[0]).cross(q[2] - q[0]).y > 0
func wiezowiec() -> void:
	klocek(Vector3(0, 8.1, 0), Vector3(11, 16.2, 11), k("a3aaa9", BETON)); klocek(Vector3(0, .8, 0), Vector3(11.3, 1.6, 11.3), "5d686b"); okna(11, 11, .9, 2.15, 7, 1.68, 1.35, 1.35, "c4cccb"); for i in 7: klocek(Vector3(0, 1.0 + i * 2.15, 0), Vector3(11.16, .2, 11.16), "7f8b8e")
	attyka(11, 11, 16.2, "7f8b8e"); klocek(Vector3(0, 17.2, -1), Vector3(4, 2, 4), k("8b9594", BETON)); klima(Vector3(3.4, 16.25, 2.6), 1.4); klima(Vector3(-3.4, 16.25, 2.6), 1.4); pret(Vector3(0, 18.2, -1), Vector3(0, 22, -1), .08, "c04a34", 6)
func plomba() -> void:
	klocek(Vector3(0, 5.6, 0), Vector3(15, 11.2, 8), k("cbbb9d", TYNK)); klocek(Vector3(0, .6, 0), Vector3(15.2, 1.2, 8.2), k("94573f", CEGLA)); okna(15, 8, .8, 2.05, 5, 1.72, 1.0, 1.2, "efe9dc", "b89a78"); los.seed = 4; for i in 4: for x in [-5.2, 0, 5.2]: balkon(Vector3(x, .9 + (i + 1) * 2.05 - .1, 4), 2.8, 0, "a87556")
	attyka(15, 8, 11.2, "a0674e"); klocek(Vector3(3, 12.0, 0), Vector3(3, 1.6, 3), k("b7aa8e", TYNK)); klima(Vector3(-3, 11.25, 1), 1.2); klima(Vector3(-5, 11.25, 1), 1.2); antenka(Vector3(3.8, 12.8, -.8))
func auto(typ: int, c: String) -> void:
	var L := 1.95; var pr: Array = [[[L, .42, .74], [L, .72, .78], [1.0, .93, .82], [.55, .95, .8], [-.05, 1.42, .64], [-1.0, 1.44, .64], [-1.5, 1.0, .78], [-L, .92, .78], [-L, .42, .74], [-1.6, .3, .74], [1.6, .3, .74]], [[L, .42, .74], [L, .74, .78], [1.05, .96, .82], [.75, .98, .8], [.15, 1.5, .66], [-1.5, 1.5, .66], [-L, 1.0, .78], [-L, .42, .74], [-1.6, .3, .74], [1.6, .3, .74]], [[L, .42, .76], [L, .85, .8], [1.35, 1.05, .82], [.95, 1.75, .72], [-1.85, 1.78, .72], [-L, 1.0, .8], [-L, .42, .76], [-1.6, .3, .76], [1.6, .3, .76]]][typ]; bok(pr, c)
	var G := "2b3a42"; var g: Array = [[[.48, .98, .812], [-.02, 1.36, .672], [-.95, 1.37, .672], [-1.36, 1.02, .8]], [[.68, 1.0, .812], [.17, 1.43, .692], [-1.45, 1.43, .692], [-1.78, 1.02, .8]], [[1.18, 1.1, .832], [.95, 1.66, .752], [.1, 1.66, .752], [.1, 1.1, .832]]][typ]
	for s in [1, -1]: latka([[Vector3(s * g[0][2], g[0][1], g[0][0]), Vector3(s * g[1][2], g[1][1], g[1][0]), Vector3(s * g[2][2], g[2][1], g[2][0]), G], [Vector3(s * g[0][2], g[0][1], g[0][0]), Vector3(s * g[2][2], g[2][1], g[2][0]), Vector3(s * g[3][2], g[3][1], g[3][0]), G]], Vector3(s, .2, 0)); if typ < 2: klocek(Vector3(s * .76, 1.18, -.5), Vector3(.05, .42, .08), c)
	var A: Array = [[[.5, .985], [-.02, 1.4], .6], [[.7, 1.0], [.19, 1.48], .62], [[1.3, 1.12], [.99, 1.72], .68]][typ]; latka([[Vector3(-A[2], A[0][1] + .02, A[0][0] + .02), Vector3(A[2], A[0][1] + .02, A[0][0] + .02), Vector3(A[2] * .92, A[1][1] + .01, A[1][0] + .02), G], [Vector3(-A[2], A[0][1] + .02, A[0][0] + .02), Vector3(A[2] * .92, A[1][1] + .01, A[1][0] + .02), Vector3(-A[2] * .92, A[1][1] + .01, A[1][0] + .02), G]], Vector3(0, .5, 1))
	if typ < 2: var y: float = 1.43 if typ == 0 else 1.49; var z0 := -1.03 if typ == 0 else -1.52; var z1 := -1.46 if typ == 0 else -1.9; latka([[Vector3(-.6, y - .03, z0), Vector3(.6, y - .03, z0), Vector3(.66, 1.06, z1), G], [Vector3(-.6, y - .03, z0), Vector3(.66, 1.06, z1), Vector3(-.66, 1.06, z1), G]], Vector3(0, .5, -1))
	for z in [1.22, -1.22]: for s in [1, -1]: kolo(Vector3(s * .74, .33, z), .33, .22)
	for s in [1, -1]: klocek(Vector3(s * .55, .68, L), Vector3(.34, .15, .06), k("fff1c8", LAMPA)); klocek(Vector3(s * .6, .78, -L), Vector3(.28, .14, .06), "b3261c")
	klocek(Vector3(0, .42, L + .01), Vector3(1.5, .16, .1), "3a3e40"); klocek(Vector3(0, .42, -L - .01), Vector3(1.5, .16, .1), "3a3e40")
func latarnia() -> void: pion([[.5, .001, "3a4247"], [.45, .1, "3a4247"], [0, .14, "3a4247"]], Vector3.ZERO, 8); rura([Vector3(0, .3, 0), Vector3(0, 3.6, 0), Vector3(0, 3.95, .35), Vector3(0, 4.0, 1.1)], .055, "3a4247", 6); klocek(Vector3(0, 4.0, 1.3), Vector3(.3, .1, .6), "4b5459"); klocek(Vector3(0, 3.94, 1.3), Vector3(.22, .04, .5), k("fff1b8", LAMPA))
func lawka() -> void:
	for i in 3: klocek(Vector3(0, .5, -.16 + i * .17), Vector3(1.9, .06, .14), "9a6a42"); if i < 2: klocek(Vector3(0, .72 + i * .18, -.3 - i * .04), Vector3(1.9, .13, .05), "9a6a42")
	for s in [-.75, .75]: klocek(Vector3(s, .25, 0), Vector3(.08, .5, .5), "33393c"); klocek(Vector3(s, .7, -.3), Vector3(.07, .5, .06), "33393c")
func fontanna() -> void:
	var K := k("c9c2ae", BETON); pion([[.62, 3.0, K], [.72, 3.05, K], [.72, 3.45, K], [.5, 3.5, K], [.15, 3.7, K], [0, 3.7, K]], Vector3.ZERO, 28); pion([[.55, .001, "3d94a3"], [.55, 3.05, "4fa7b2"]], Vector3.ZERO, 28)
	pion([[2.35, .001, "bfe6e6"], [2.3, 1.3, "8fd0d6"], [2.34, 1.35, K], [2.34, 1.5, K], [2.15, 1.45, K], [1.75, .5, K], [1.2, .3, K], [.7, .6, K], [.5, .8, K]], Vector3.ZERO, 20); pion([[3.5, .001, "e6f6f5"], [3.2, .1, "e6f6f5"], [2.3, .24, "c9ecec"]], Vector3.ZERO, 8); for i in 8: var a := TAU * i / 8; rura([Vector3(cos(a) * 1.35, 2.3, sin(a) * 1.35), Vector3(cos(a) * 1.75, 2.0, sin(a) * 1.75), Vector3(cos(a) * 2.0, .6, sin(a) * 2.0)], .05, "d3f0f0", 4)
func bramka() -> void:
	for z in [-2.2, 2.2]: pret(Vector3(0, 0, z), Vector3(0, 1.8, z), .07, "f1eee2", 6); pret(Vector3(0, 1.8, z), Vector3(-.9, 0, z), .03, "c9c9c2", 4)
	pret(Vector3(0, 1.8, -2.2), Vector3(0, 1.8, 2.2), .07, "f1eee2", 6); for i in 9: var z := -2.2 + i * .55; pret(Vector3(0, 1.8, z), Vector3(-.9, 0, z), .012, "dcdcd4", 3)
	for i in 4: pret(Vector3(-.2 * i - .1, 1.6 - i * .4, -2.2), Vector3(-.2 * i - .1, 1.6 - i * .4, 2.2), .012, "dcdcd4", 3)
func most() -> void:
	var D := k("a37b4f", DESKI); var B := "6b4d34"; los.seed = 1; for i in 27: klocek(Vector3(los.randf_range(-.05, .05), .13, -9.1 + i * .7), Vector3(6.6 + los.randf_range(-.15, .15), .12, .64), ["a37b4f", "94704a", "b08a5c", "8a6743"][i % 4])
	for s in [1, -1]: klocek(Vector3(s * 3.0, .02, 0), Vector3(.35, .22, 18.9), B); pret(Vector3(s * 3.25, 1.15, -9.3), Vector3(s * 3.25, 1.15, 9.3), .08, B, 6); pret(Vector3(s * 3.25, .7, -9.3), Vector3(s * 3.25, .7, 9.3), .05, B, 6); for i in 8: pion([[1.3, .001, B], [1.26, .13, B], [0, .15, B]], Vector3(s * 3.25, 0, -9.1 + i * 2.6), 7)

# ---------- lotnisko ----------
func luk(R: float, dl: float, sy: float, c: String, o: Vector3, n := 14) -> void: # dach łukowy wzdłuż z
	var t := []; for i in n: var a := PI * i / n; var b := PI * (i + 1) / n; var p := [Vector3(cos(a) * R, sin(a) * R * sy, dl / 2), Vector3(cos(b) * R, sin(b) * R * sy, dl / 2), Vector3(cos(b) * R, sin(b) * R * sy, -dl / 2), Vector3(cos(a) * R, sin(a) * R * sy, -dl / 2)].map(func(v): return v + o); t.append([p[0], p[1], p[2], c]); t.append([p[0], p[2], p[3], c]); t.append([o + Vector3(0, 0, dl / 2), p[1], p[0], c]); t.append([o - Vector3(0, 0, dl / 2), p[3], p[2], c])
	czesc(t)
func hangar(sc: String, da: String, ci: String) -> void:
	var S := k(sc, BLACHA); klocek(Vector3(0, 1.2, 0), Vector3(20, 2.4, 15), S); klocek(Vector3(0, .2, 0), Vector3(20.2, .4, 15.2), k("a5a294", BETON)); luk(10, 15, .48, S, Vector3(0, 2.4, 0)); luk(10.22, 14.3, .48, k(da, BLACHA), Vector3(0, 2.42, -.1), 18)
	for z in [-6.9, -3.5, 0, 3.5, 6.7]: luk(10.36, .3, .485, ci, Vector3(0, 2.42, z), 18)
	klocek(Vector3(0, 2.55, 7.45), Vector3(14.4, 5.1, .2), "15191b"); klocek(Vector3(0, 5.2, 7.7), Vector3(15.4, .4, .6), ci); klocek(Vector3(0, .08, 8.6), Vector3(15, .06, 2), k("9a9c98", BETON))
	for s in [1, -1]:
		for i in 2: var x: float = s * (1.8 + i * 3.6); klocek(Vector3(x, 2.5, 7.75 + i * .17), Vector3(3.55, 4.9, .14), k(sc if i == 0 else da, BLACHA)); for y in [.4, 2.5, 4.6]: klocek(Vector3(x, y, 7.84 + i * .17), Vector3(3.5, .12, .06), ci)
		for z in [-4.5, -1.5, 1.5, 4.5]: okno(Vector3(s * 10.04, 1.6, z), 1.6, .8, s * PI / 2, "8f999b")
	klocek(Vector3(0, 6.3, 7.52), Vector3(3.4, .9, .12), "e8e4d6"); for i in 4: klocek(Vector3(-1.1 + i * .72, 6.3, 7.6), Vector3(.42, .5, .04), ci)
	for z in [-4, 0, 4]: pion([[.9, .001, "7d8180"], [.8, .7, "aab0ae"], [.45, .7, "7d8180"], [.45, .45, "8b908e"], [0, .5, "8b908e"]], Vector3(0, 7.2, z), 10)
	klocek(Vector3(-11.3, 1.2, -3), Vector3(2.6, 2.4, 6), k("c2bdae", TYNK)); klocek(Vector3(-11.3, 2.5, -3), Vector3(2.9, .2, 6.3), ci); okno(Vector3(-12.64, 1.4, -2), 1.2, .8, -PI / 2); klocek(Vector3(-11.3, 1, .04), Vector3(.9, 1.9, .08), "5a666b"); klima(Vector3(-11.3, 2.6, -4)); for i in 3: pion([[1.1, .001, "8a3a28"], [1.08, .36, "a8452e"], [0, .36, "a8452e"]], Vector3(11, 0, -5 + i * .85), 9)
func terminal() -> void:
	var R := "e6eae8"; klocek(Vector3(0, 2.8, 0), Vector3(44, 5.6, 13), k("d3d6d2", BETON))
	for i in 20: for j in 2: okno(Vector3(-19.95 + i * 2.1, 1.75 + j * 2.0, 6.54), 2.0, 1.9, 0, "b9cad0"); okno(Vector3(-19.95 + i * 2.1, 1.75 + j * 2.0, -6.54), 2.0, 1.9, PI, "b9cad0")
	for i in 11: klocek(Vector3(-21 + i * 4.2, 2.8, 6.75), Vector3(.3, 5.6, .5), R)
	klocek(Vector3(0, 5.75, .4), Vector3(46, .35, 15), R); tf = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0, 5.7, 0)); luk(6.8, 44, .3, k("8fa3ad", BLACHA), Vector3.ZERO, 12); for i in 12: luk(6.9, .25, .305, R, Vector3(0, 0, -21 + i * 3.8), 12)
	tf = Transform3D.IDENTITY; for i in 5: klocek(Vector3(-16 + i * 8, 7.75, 0), Vector3(3, .5, 3), "9fc4d0")
	for x in [-12, 0, 12]:
		klocek(Vector3(x, 3.6, 11), Vector3(2.4, 2.3, 10), k("bfc7c8", BLACHA)); for s in [1, -1]: for i in 4: okno(Vector3(x + s * 1.23, 3.8, 8 + i * 2), 1.7, .9, s * PI / 2, "aab5b8")
		klocek(Vector3(x, 3.6, 16.5), Vector3(3.4, 2.8, 2.4), "a5b0b3"); for i in 4: klocek(Vector3(x, 3.6, 17.8 + i * .12), Vector3(2.9 - (i % 2) * .2, 2.5 - (i % 2) * .2, .1), "4a5052")
		for s in [1, -1]: pret(Vector3(x + s * .8, 0, 14.5), Vector3(x + s * .8, 2.6, 14.5), .16, "7d8688", 8); kolo(Vector3(x + s * 1.1, .4, 14.5), .4, .3)
		klocek(Vector3(x, .5, 14.5), Vector3(2.2, .3, .8), "e0a23a")
	for x in [-19, 19]: klima(Vector3(x, 5.9, -4.5), 1.6)
func wieza_kontroli() -> void:
	var B := k("d2d3cb", BETON); klocek(Vector3(4, 1.7, 0), Vector3(9, 3.4, 8), B); tf = Transform3D(Basis.IDENTITY, Vector3(4, 0, 0)); attyka(9, 8, 3.4, "9aa3a3"); okna(9, 8, .4, 2.6, 1, 1.7, 1.2, 1.2, "e8ebe8"); tf = Transform3D.IDENTITY
	pion([[12.8, 2.1, B], [6, 2.2, B], [0, 2.9, B]], Vector3.ZERO, 12); for y in [4, 7, 10]: pion([[y + .12, 2.42, "9aa3a3"], [y - .12, 2.44, "9aa3a3"]], Vector3.ZERO, 12)
	for i in 4: okno(Vector3(0, 5.4 + i * 1.9, 2.28), .6, 1.0, 0, "e8ebe8")
	pion([[14.2, 4.0, "c7cccb"], [14.1, 4.1, "c7cccb"], [13.7, 4.1, "c7cccb"], [12.8, 2.1, "aeb6b6"]], Vector3.ZERO, 12); for i in 12: var a := TAU * (i + .5) / 12; var o := Vector3(sin(a), 0, cos(a)); var p := Vector3(cos(a), 0, -sin(a)); czworo([o * 4.2 - p * 1.08 + Vector3(0, 16.7, 0), o * 4.2 + p * 1.08 + Vector3(0, 16.7, 0), o * 3.6 + p * .93 + Vector3(0, 14.2, 0), o * 3.6 - p * .93 + Vector3(0, 14.2, 0)], [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)], k("4a5a60", OKNO))
	pion([[17.4, .001, "e8ebe8"], [17.3, 3.6, "e8ebe8"], [17.1, 4.6, "e8ebe8"], [16.7, 4.6, "c04a34"], [16.6, 4.3, "e8ebe8"]], Vector3.ZERO, 12); pret(Vector3(0, 17.3, 0), Vector3(0, 22, 0), .09, "c04a34", 6); klocek(Vector3(1.6, 18.2, 0), Vector3(3, .8, .3), "dfe3e0", Basis(Vector3.UP, .6)); pret(Vector3(1.6, 17.3, 0), Vector3(1.6, 18, 0), .1, "7d8688", 6); for i in 3: pret(Vector3(-1.5 - i * .5, 17.2, -1), Vector3(-1.5 - i * .5, 19 + i * .3, -1), .035, "7d8688", 4)
	pion([[14.9, 4.35, "7d8688"], [14.82, 4.35, "7d8688"]], Vector3.ZERO, 12)
func kontenery() -> void:
	for q in [[-6, 0, -4, "b5432f"], [.5, 0, -4, "2f6690"], [7, 0, -4, "cf9436"], [-6, 1, -4, "4b7f55"], [.5, 1, -4, "b5432f"], [-6, 0, -1, "8d959a"], [.5, 0, -1, "cf9436"], [7, 0, -1, "4b7f55"], [-6, 0, 5, "2f6690"], [.5, 0, 5, "8d959a"], [.5, 1, 5, "4b7f55"]]:
		var o := Vector3(q[0], 1.22 + q[1] * 2.45, q[2]); klocek(o, Vector3(5.9, 2.3, 2.36), k(q[3], BLACHA)); var c := Color(q[3]).darkened(.3).to_html(false); for y in [-1.15, 1.15]: for s in [1, -1]: klocek(o + Vector3(0, y, s * 1.17), Vector3(6, .14, .12), c); klocek(o + Vector3(s * 2.95, y, 0), Vector3(.12, .14, 2.36), c)
		for x in [-2.95, 2.95]: for z in [-1.17, 1.17]: klocek(o + Vector3(x, 0, z), Vector3(.14, 2.42, .14), c)
		for e in [-.35, .35]: pret(o + Vector3(2.98, -1.1, e), o + Vector3(2.98, 1.1, e), .035, "c9c9c2", 4)
	klocek(Vector3(7, .5, 5), Vector3(1.6, 1, 2.6), "e0a23a"); klocek(Vector3(7, 1.7, 5.3), Vector3(1.4, .1, 1.4), "33393c"); for x in [-.6, .6]: for z in [-.5, .6]: pret(Vector3(7 + x, 1, 5.3 + z), Vector3(7 + x, 1.7, 5.3 + z), .05, "33393c", 5)
	for x in [-.6, .6]: klocek(Vector3(7 + x * .5, 1.3, 3.6), Vector3(.12, 2.6, .12), "33393c")
	for x in [-.7, .7]: for z in [4.1, 5.9]: kolo(Vector3(7 + x, .35, z), .35, .28)
func zbiornik() -> void:
	var W := k("dfe2de", BLACHA); pion([[.35, 7.0, k("a5a89f", BETON)], [0, 7.1, k("a5a89f", BETON)]], Vector3.ZERO, 24); pion([[6.25, .001, "cfd4d2"], [6.1, 1.2, "cfd4d2"], [5.3, 5.3, "e6e9e6"], [5.2, 5.4, W], [.3, 5.4, W]], Vector3.ZERO, 28); pion([[4.3, 5.46, "b5432f"], [3.75, 5.46, "b5432f"]], Vector3.ZERO, 28); for y in [1.7, 5.15]: pion([[y + .06, 5.5, "b9bfbc"], [y - .06, 5.5, "b9bfbc"]], Vector3.ZERO, 28)
	for i in 18: var a := .2 + i * .1; var y := .5 + i * .28; klocek(Vector3(cos(a) * 5.85, y, sin(a) * 5.85), Vector3(.85, .06, .5), "6d7678", Basis(Vector3.UP, -a)); pret(Vector3(cos(a) * 6.2, y, sin(a) * 6.2), Vector3(cos(a) * 6.2, y + .9, sin(a) * 6.2), .03, "e0a23a", 4)
	for i in 24: var a := TAU * i / 24; pret(Vector3(cos(a) * 5.3, 5.3, sin(a) * 5.3), Vector3(cos(a) * 5.3, 6.1, sin(a) * 5.3), .03, "e0a23a", 4)
	pion([[6.12, 5.33, "e0a23a"], [6.04, 5.33, "e0a23a"]], Vector3.ZERO, 24); rura([Vector3(5.4, .7, -1.5), Vector3(6.8, .7, -1.5), Vector3(6.8, .7, 3)], .2, "8d959a", 8); pion([[.35, .001, "b5432f"], [.33, .35, "b5432f"], [.27, .35, "b5432f"]], Vector3(6.8, .7, 0), 10); komin(Vector3(0, 6.1, 0), .5, .25)
func cysterna_lot() -> void:
	klocek(Vector3(0, .75, 0), Vector3(1.8, .3, 6), "2b2f31"); bok([[3.1, .7, .95], [3.15, 1.4, .98], [2.75, 2.35, .9], [1.45, 2.4, .9], [1.4, .7, .98]], "e0a23a"); klocek(Vector3(0, 1.9, 3.0), Vector3(1.7, .75, .06), "26343c", Basis(Vector3.RIGHT, -.38)); for s in [1, -1]: klocek(Vector3(s * .96, 1.85, 2.15), Vector3(.05, .6, .8), "26343c"); klocek(Vector3(s * .6, 1.0, 3.18), Vector3(.3, .2, .06), k("fff1c8", LAMPA))
	toczone([[2.15, .001, "dfe2de"], [2.05, .8, "dfe2de"], [1.9, 1.05, "dfe2de"], [-1.9, 1.05, "dfe2de"], [-2.05, .8, "dfe2de"], [-2.15, .001, "dfe2de"]], Vector3(0, 1.95, -.95), 16); for z in [-2.2, -.95, .3]: toczone([[.12, 1.08, "b5432f"], [-.12, 1.08, "b5432f"]], Vector3(0, 1.95, z), 16)
	klocek(Vector3(0, 3.02, -.95), Vector3(.6, .06, 3.2), "7d8688"); for z in [2.1, -1.1, -2.3]: for s in [1, -1]: kolo(Vector3(s * .92, .45, z), .45, .35)
func wozki() -> void:
	bok([[4.0, .35, .7], [4.0, .9, .72], [3.3, 1.05, .72], [2.1, 1.05, .72], [2.1, .35, .7]], "e0a23a"); klocek(Vector3(0, 1.3, 2.5), Vector3(1.1, .5, .3), "26343c"); for s in [1, -1]: pret(Vector3(s * .6, 1, 2.2), Vector3(s * .6, 2, 2.2), .04, "33393c", 5); pret(Vector3(s * .6, 1, 3.2), Vector3(s * .6, 2, 3.0), .04, "33393c", 5); for z in [3.5, 2.5]: kolo(Vector3(s * .65, .3, z), .3, .22)
	klocek(Vector3(0, 2.02, 2.6), Vector3(1.4, .07, 1.2), "e0a23a"); los.seed = 6
	for i in 3:
		var z := -i * 2.5; klocek(Vector3(0, .5, z), Vector3(1.5, .12, 2), "6b7276"); pret(Vector3(0, .45, z + 1), Vector3(0, .45, z + 1.6), .04, "33393c", 4)
		for a in 3: for b in 2: klocek(Vector3(-.4 + b * .75, .82 + (a % 2) * .05, z - .6 + a * .6), Vector3(.62, .5, .45), ["8f4a35", "3f6790", "56744a", "3b3f45", "b08a4a"][(a * 2 + b + i) % 5], Basis(Vector3.UP, los.randf_range(-.15, .15))); if a < 2: klocek(Vector3(-.3 + b * .55, 1.28, z - .4 + a * .7), Vector3(.5, .36, .6), ["3b3f45", "8f4a35", "4b7f78"][(a + b + i) % 3], Basis(Vector3.UP, los.randf_range(-.3, .3)))
		for s in [1, -1]: for e in [.7, -.7]: kolo(Vector3(s * .62, .24, z + e), .24, .16)
func maszt_lamp() -> void: pion([[.6, .001, "9a9c98"], [.6, .4, "9a9c98"], [0, .5, "9a9c98"]], Vector3.ZERO, 8); pion([[8.2, .001, "8b9496"], [8.2, .09, "8b9496"], [.6, .2, "8b9496"]], Vector3.ZERO, 8); klocek(Vector3(0, 8, 0), Vector3(2.8, .12, .5), "6d7678"); for i in 4: klocek(Vector3(-1.05 + i * .7, 8.2, .25), Vector3(.55, .42, .22), "4b5459", Basis(Vector3.RIGHT, .5)); klocek(Vector3(-1.05 + i * .7, 8.14, .37), Vector3(.45, .32, .04), k("fff1b8", LAMPA), Basis(Vector3.RIGHT, .5))
func rekaw() -> void:
	pret(Vector3.ZERO, Vector3(0, 5, 0), .07, "d9ddda", 6); var p := []; for i in 6: p.append([i * .75, .55 - i * .07, "e4e2d8" if i % 2 else "d9562c"])
	toczone(p, Vector3(.15, 4.8, 0), 10, Vector3.ONE, Basis(Vector3.UP, PI / 2) * Basis(Vector3.RIGHT, .12)); klocek(Vector3(0, .15, 0), Vector3(1, .3, 1), k("a5a89f", BETON))
func odrzutowiec(ps: String, og: String) -> void: # samolot pasażerski dwusilnikowy, dziób w +z
	var W := "eef0ed"; var S := "c9cfd1"; bryla([[21, 4.0, .1, .1, .1, 2.0], [20, 4.05, 1.0, .85, .9, 2.0], [18, 4.15, 1.9, 1.7, 1.75, 2.0], [15, 4.3, 2.45, 2.4, 2.4, 2.0], [-12, 4.3, 2.5, 2.5, 2.5, 2.0], [-17, 4.8, 1.8, 1.9, 1.7, 2.0], [-22, 5.4, .8, .95, .7, 2.0], [-24.5, 5.7, .2, .3, .2, 2.0]], func(_z, st): return W if st > -14 else (ps if st > -26 else S), Vector3.ZERO, 3.2, 14)
	for s in [1, -1]: for i in 22: klocek(Vector3(s * 2.44, 4.75, 13 - i * 1.15), Vector3(.12, .42, .42), "26343c")
	for s in [1, -1]: klocek(Vector3(s * 2.45, 4.3, 15), Vector3(.12, 1.6, .9), S)
	latka([[Vector3(-1.5, 5.15, 17.6), Vector3(1.5, 5.15, 17.6), Vector3(1.3, 5.85, 16.5), "1b2a33"], [Vector3(-1.5, 5.15, 17.6), Vector3(1.3, 5.85, 16.5), Vector3(-1.3, 5.85, 16.5), "1b2a33"]], Vector3(0, 1, 1))
	poziomy([[1.6, 3.3, 5.6, 7.2, .8], [7.5, 3.8, 1.8, 4.6, .45], [18, 4.7, -5.6, 2.0, .2], [18.6, 5.9, -6.4, 1.0, .1]], "d5dadb"); poziomy([[.8, 5.6, -18.2, 3.6, .35], [7, 6.0, -21.4, 1.5, .15]], "d5dadb"); pletwa([[6.3, -14.5, 7.5, .5], [8, -17.4, 5.2, .4], [13.6, -21.8, 2.6, .22]], og)
	for s in [1, -1]:
		toczone([[2.2, .82, "1a1f22"], [2.35, 1.05, ps], [1.9, 1.14, ps], [.6, 1.12, W], [-1.2, .8, W], [-1.6, .55, "6b7276"], [-2.2, .2, "6b7276"], [-2.4, .001, "6b7276"]], Vector3(s * 6.6, 2.5, 4.4), 16); toczone([[2.16, .001, "33393c"], [2.14, .84, "15191b"]], Vector3(s * 6.6, 2.5, 4.4), 14); klocek(Vector3(s * 6.6, 3.5, 3.6), Vector3(.25, .9, 2.6), W)
		pret(Vector3(s * 2.2, 3, -1), Vector3(s * 2.2, .7, -1), .16, "8d959a", 6); for z in [-1.7, -.3]: for e in [-.35, .35]: kolo(Vector3(s * 2.2 + e, .62, z), .62, .4)
	pret(Vector3(0, 3, 14.5), Vector3(0, .5, 14.5), .13, "8d959a", 6); for e in [-.3, .3]: kolo(Vector3(e, .5, 14.5), .5, .3)

func _init() -> void:
	if not get_script().resource_path.ends_with("swiat.gd"): return
	szu.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; szu.frequency = .012; szu.seed = 3; var PS := ["c98c5c", "bd7a4c", "b56e45", "d09a68", "a9623f", "c4824f", "b8704a", "d6a372", "b06a45", "bf7d50", "d2a070", "c99162", "deb486"]; var DZ := ["6d6a58", "77745f", "625f50", "7f7c66", "58564a", "6c6a57", "757260", "7f7d68", "615f51", "6a6856", "78755f", "7b8a55", "7c9a4e"]
	var M := {"palm": palma.bind(0), "palm2": palma.bind(1), "palm3": palma.bind(2), "tree": drzewo.bind(0), "tree2": drzewo.bind(1), "tree3": drzewo.bind(2), "jtree": puszcza.bind(0), "jtree2": puszcza.bind(1), "pine": sosna, "bush": krzak.bind(0), "bush2": krzak.bind(1), "fern": paproc.bind(0), "fern2": paproc.bind(1), "grass": trawa,
		"stone": glaz.bind(0, SKALA, ["b98058", "a86f4b", "c99368"]), "stone2": glaz.bind(1, SKALA, ["b98058", "a86f4b", "c99368"]), "stone3": glaz.bind(4, SKALA, ["ad7650", "9c6444", "c08a60"]), "jstone": glaz.bind(2, MECH, ["7d7c6e", "6c6b5f", "8b8a7a"]), "jstone2": glaz.bind(3, MECH, ["7d7c6e", "6c6b5f", "8b8a7a"]),
		"house": dom_pustynny.bind(false), "house2": dom_pustynny.bind(true), "hut": chata, "fa": blok_a, "fb": blok_b, "of": biurowiec, "sh": sklep, "ta": dom_szereg.bind(["e2bf8c", "a9624a", "d6a184"], [0, 1, 0], "a5503a", false), "tb": dom_szereg.bind(["b0694e", "e0d2a8", "b4c0a2"], [1, 0, 0], "8a4a3c", true), "tower": wiezowiec, "slab": plomba, "c0": auto.bind(0, "b83a2a"), "c1": auto.bind(1, "dcd8cb"), "c2": auto.bind(2, "3f6b8c"), "lamp": latarnia, "bench": lawka, "fo": fontanna, "goal": bramka, "most": most,
		"h0": hangar.bind("c3c8c3", "7f94a0", "55686f"), "h1": hangar.bind("cfc7b6", "9c5540", "6f3a2d"), "h2": hangar.bind("b9c0be", "8b9688", "5f6b5d"), "term": terminal, "wieza": wieza_kontroli, "conts": kontenery, "tank": zbiornik, "bow": cysterna_lot, "cart": wozki, "mast": maszt_lamp, "sock": rekaw, "ja": odrzutowiec.bind("c23f2e", "c23f2e"), "jb": odrzutowiec.bind("2f8576", "24705f"),
		"lw": func(): pion([[.4, .001, k("fff6c8", LAMPA)], [.36, .14, k("fff6c8", LAMPA)], [.15, .17, k("fff6c8", LAMPA)], [.15, .22, "4b5459"], [0, .24, "4b5459"]], Vector3.ZERO, 8), "lb": func(): pion([[.4, .001, k("4aa8ff", LAMPA)], [.36, .14, k("4aa8ff", LAMPA)], [.15, .17, k("4aa8ff", LAMPA)], [.15, .22, "4b5459"], [0, .24, "4b5459"]], Vector3.ZERO, 8)}
	for i in 6: M["mesaA%d" % i] = stol.bind(i, [.6, .72, .85, 1.0, .72, .85][i], SKALA, PS); M["mesaB%d" % i] = stol.bind(i + 7, [.6, .72, .85, 1.0, .72, .85][i], MECH, DZ)
	var chce := OS.get_cmdline_user_args(); for n in M: if chce.is_empty() or n in chce: tf = Transform3D.IDENTITY; prog = .766; mniej = .5 if n in ["cart", "bow", "ja", "jb", "lamp", "c0", "c1", "c2", "conts"] else 1.0; M[n].call(); zapisz("s_" + n)
	quit()
