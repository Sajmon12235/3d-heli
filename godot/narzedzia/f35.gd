extends "res://narzedzia/wrogowie.gd"
# Finał Air Force Down: grafika/f_f35.res (samolot pionowego startu w zawisie) i f_lapacz.res (wieżyczka z liną). Dziób w +z.
# godot --headless --path godot -s narzedzia/f35.gd
const B := "64686c"; const J := "7a7f83"; const L := "9aa0a2"; const C := "494d51"; const D := "1a1c1d"; const S := "c9ccca"
func petla(p: Array, kolor: Callable, dno := true) -> void: # bryła z kolejnych obwodów o tej samej liczbie punktów
	var t := []; var n: int = p[0].size()
	for i in p.size() - 1: for j in n: var j2 := (j + 1) % n; var k: String = kolor.call(i, j); t.append([p[i][j], p[i][j2], p[i + 1][j2], k]); t.append([p[i][j], p[i + 1][j2], p[i + 1][j], k])
	if dno:
		for e in [[0, true], [p.size() - 1, false]]:
			var sr := Vector3.ZERO; for v in p[e[0]]: sr += v / n
			for j in n: var a: Vector3 = p[e[0]][j]; var b: Vector3 = p[e[0]][(j + 1) % n]; var k: String = kolor.call(-1 if e[1] else 99, j); t.append([sr, b, a, k] if e[1] else [sr, a, b, k])
	czesc(t)
func plyta(p: Array, gr: float, k1: String, k2: String) -> void: # płaska płyta z wielokąta wypukłego, k1 od strony normalnej
	var n: Vector3 = (p[1] - p[0]).cross(p[2] - p[0]).normalized() * gr / 2; petla([p.map(func(v): return v + n), p.map(func(v): return v - n)], func(i, _j): return k1 if i < 0 else k2 if i > 90 else C)
func odbicie(p: Array, s: float) -> Array:
	var w := p.map(func(v): return Vector3(v.x * s, v.y, v.z))
	if s < 0: w.reverse()
	return w
func _init() -> void:
	# kadłub: krępy, z ostrą krawędzią boczną z przodu, szeroki w środku
	var T := [[7.7, -.12, .03, .03, .03, 1.7], [7.4, -.1, .36, .28, .25, 1.75], [6.6, -.04, .78, .56, .47, 1.7], [5.6, .02, 1.08, .74, .66, 1.65], [4.4, .06, 1.24, .82, .82, 1.75], [3.0, .1, 1.42, .98, 1.0, 2.1], [1.0, .12, 1.55, 1.12, 1.1, 2.5], [-1.5, .12, 1.6, 1.1, 1.08, 2.5], [-3.6, .1, 1.45, .98, .98, 2.4], [-5.2, .06, 1.12, .84, .86, 2.1], [-6.2, .02, .9, .78, .78, 2.0]]
	bryla(T, func(z, st): return "4a4a47" if z > 7.25 else C if st < -20 else B if st < 38 else J if z > 3.0 or z < -4.4 else B, Vector3.ZERO, .3, 18)
	# jaśniejsze pasy pokrycia na grzbiecie i krawędziach paneli
	for q in [[.1, -.18], [-.75, -1.0], [-1.55, -1.8], [-2.35, -2.6], [-3.15, -3.4]]: naklejka(T, q[0], q[1], 22, 62, L); naklejka(T, q[0] + .3, q[0], 50, 62, L); naklejka(T, q[1], q[1] - .3, 22, 34, L)
	naklejka(T, -3.95, -4.12, 5, 86, L); naklejka(T, 6.62, 6.5, -80, 86, L); naklejka(T, 5.9, 3.4, 4, 8, L, .014); naklejka(T, -5.6, -5.75, 0, 88, L)
	# optyka pod nosem
	petla([[Vector3(-.2, -.36, 6.75), Vector3(.2, -.36, 6.75), Vector3(.2, -.4, 6.3), Vector3(-.2, -.4, 6.3)], [Vector3(-.09, -.58, 6.5), Vector3(.09, -.58, 6.5), Vector3(.09, -.58, 6.35), Vector3(-.09, -.58, 6.35)]], func(_i, _j): return "3f5f78")
	# duża kabina: fotel, przyciemniane szkło, rama, owiewka schodząca w grzbiet
	var K := [[6.3, .5, .05, .05, .2, 2.0], [5.8, .56, .48, .42, .2, 2.0], [5.0, .62, .74, .84, .2, 2.0], [4.2, .7, .82, 1.02, .2, 2.0], [3.4, .78, .8, .9, .2, 2.0], [2.75, .9, .68, .56, .2, 2.0]]
	klocek(Vector3(0, .95, 3.85), Vector3(.5, .85, .3), "26221f"); klocek(Vector3(0, 1.36, 3.85), Vector3(.34, .22, .26), "3b352c"); kula(Vector3(0, 1.17, 4.35), .19, "55594a", 10); klocek(Vector3(0, .8, 4.45), Vector3(.5, .45, .5), "3f4437"); klocek(Vector3(0, .8, 5.3), Vector3(.62, .3, .5), D)
	bryla(K, "szklo", Vector3.ZERO, .3, 16)
	naklejka(K, 5.2, 5.08, 0, 90, "2e2b26", .02); naklejka(K, 2.95, 2.75, -5, 90, C, .02); naklejka(K, 6.1, 2.75, -20, 6, C, .02)
	bryla([[2.8, .9, .68, .56, .3, 2.0], [2.5, .95, .6, .42, .3, 2.0], [2.35, .95, .5, .3, .3, 2.0]], B, Vector3.ZERO, .3, 14)
	for s in [1.0, -1.0]:
		# wloty: ścięta krawędź cofnięta ku dołowi i na zewnątrz, wypukłość na kadłubie i czarne wnętrze
		var obw := func(z: float, xi: float, xo: float, g: float, d: float, sk: float) -> Array: return [Vector3(xi * s, g, z), Vector3((xo - .28) * s, g - .02, z - .25 * sk), Vector3(xo * s, g - .5, z - .6 * sk), Vector3((xo - .1) * s, d + .4, z - .85 * sk), Vector3((xo - .45) * s, d, z - .95 * sk), Vector3(xi * s, d + .06, z - .6 * sk)]
		petla([obw.call(3.75, 1.0, 2.0, .78, -.95, 1.0), obw.call(2.4, 1.0, 2.12, .84, -1.02, .5), obw.call(.6, .9, 2.12, .86, -1.02, 0.0), obw.call(-2.2, .9, 1.95, .8, -.95, 0.0), obw.call(-4.2, .7, 1.6, .55, -.7, 0.0)], func(i, j): return D if i < 0 else C if j in [3, 4] else L if i == 0 and j == 0 else J if j == 0 else B)
		var w: Array = obw.call(3.75, 1.0, 2.0, .78, -.95, 1.0); var sr := Vector3.ZERO; for v in w: sr += v / 6.0
		for j in 6: var a: Vector3 = w[j]; var b: Vector3 = w[(j + 1) % 6]; latka([[a + Vector3(0, 0, .02), b + Vector3(0, 0, .02), b.lerp(sr, .12) + Vector3(0, 0, .02), L], [a + Vector3(0, 0, .02), b.lerp(sr, .12) + Vector3(0, 0, .02), a.lerp(sr, .12) + Vector3(0, 0, .02), L]], Vector3.BACK)
		toczone([[1.0, .001, J], [.7, .3, J], [.1, .5, J], [-.5, .5, J], [-.9, .3, J]], Vector3(s * 1.0, .0, 3.75), 12, Vector3(.62, 1.15, 1))
		# skrzydło, noski z jasną krawędzią, opuszczone klapy
		plat([[Vector3(s * 1.5, .22, 1.9), 5.2, .3, Vector3.UP], [Vector3(s * 2.1, .2, 1.1), 4.35, .24, Vector3.UP], [Vector3(s * 4.95, .12, -1.35), 1.75, .1, Vector3.UP], [Vector3(s * 5.35, .1, -1.85), 1.2, .06, Vector3.UP]], func(i, j, g): return (C if i < 2 else B) if not g else L if j < 2 else B if j < 6 else C, 1.0)
		plyta(odbicie([Vector3(2.15, .16, -3.2), Vector3(4.85, .1, -3.05), Vector3(4.8, -.36, -3.62), Vector3(2.2, -.62, -4.15)], s), .09, B if s > 0 else C, C if s > 0 else B)
		for q in [[2.6, 1.3], [3.6, 1.0]]: klocek(Vector3(s * q[0], .02, -2.9), Vector3(.12, .2, q[1]), C)
		for q in [[2.6, .36, -.4, 1.9], [3.5, .29, -.9, 1.5]]: klocek(Vector3(s * q[0], q[1] - .04, q[2] - .35), Vector3(.07, .04, q[3]), L)
		klocek(Vector3(s * 4.3, .24, -1.9), Vector3(.5, .03, .5), "8f2f27", Basis(Vector3.UP, PI / 4))
		# belki ogonowe i duże stery wysokości sięgające za dyszę
		petla([[Vector3(1.0 * s, .42, -3.4), Vector3(1.85 * s, .4, -3.4), Vector3(1.8 * s, -.35, -3.4), Vector3(1.0 * s, -.4, -3.4)], [Vector3(1.05 * s, .3, -5.6), Vector3(1.75 * s, .3, -5.6), Vector3(1.7 * s, -.18, -5.6), Vector3(1.05 * s, -.2, -5.6)], [Vector3(1.25 * s, .14, -6.7), Vector3(1.6 * s, .14, -6.7), Vector3(1.6 * s, 0, -6.7), Vector3(1.25 * s, 0, -6.7)]], func(_i, j): return J if j == 0 else B if j == 1 else C)
		plat([[Vector3(s * 1.6, .08, -4.7), 3.3, .2, Vector3.UP], [Vector3(s * 3.35, .02, -6.1), 1.95, .1, Vector3.UP], [Vector3(s * 3.6, .01, -6.5), 1.3, .05, Vector3.UP]], func(_i, j, g): return C if not g else L if j < 1 else B if j < 6 else C, 1.0)
		# stateczniki w kolorze kadłuba, z jasną krawędzią
		const PO := .4; var O := Vector3(s * 1.45, .42, 0); plat([[O + Vector3(0, 0, -2.5), 3.3, .2, Vector3.RIGHT], [O + Vector3(s * PO * 2.55, 2.55, -4.35), 1.75, .1, Vector3.RIGHT], [O + Vector3(s * PO * 2.8, 2.8, -4.75), 1.2, .05, Vector3.RIGHT]], func(i, j, _g): return L if j < 1 or i == 1 else J if j < 6 else B, 1.0)
		# otwarta komora uzbrojenia z rakietą
		klocek(Vector3(s * .82, -1.0, .75), Vector3(.62, .1, 2.6), D); plyta(odbicie([Vector3(1.2, -1.0, 2.0), Vector3(1.2, -1.0, -.5), Vector3(1.5, -1.65, -.4), Vector3(1.5, -1.65, 1.8)], s), .05, B, S); plyta(odbicie([Vector3(.42, -1.02, 2.0), Vector3(.42, -1.02, -.5), Vector3(.34, -1.55, -.4), Vector3(.34, -1.55, 1.8)], s), .05, S, B)
		toczone([[1.5, .001, "b8322a"], [1.25, .11, "dfe1df"], [-1.1, .11, "dfe1df"], [-1.15, .001, D]], Vector3(s * .85, -1.22, .7), 10); for i in 4: klocek(Basis(Vector3.BACK, PI / 4 + i * PI / 2) * Vector3(.17, 0, 0) + Vector3(s * .85, -1.22, -.2), Vector3(.24, .025, .28), C, Basis(Vector3.BACK, PI / 4 + i * PI / 2))
		# boczne klapy wlotu dodatkowego za wentylatorem
		plyta(odbicie([Vector3(.62, 1.12, .25), Vector3(.62, 1.12, -.95), Vector3(1.05, 1.85, -.85), Vector3(1.05, 1.85, .15)], s), .07, B, L)
		naklejka(T, 5.35, 4.9, -34, -16, L, .013, Vector3.ZERO, [int(s)])
	klocek(Vector3(0, 1.2, -.35), Vector3(1.15, .05, 1.1), D)
	# wentylator nośny i wysoka, jednoczęściowa klapa na tylnym zawiasie
	pion([[1.28, .84, B], [1.28, .74, D], [1.2, .72, D], [1.2, .001, D]], Vector3(0, 0, 1.4), 22); pion([[1.27, .16, S], [1.2, .2, S]], Vector3(0, 0, 1.4), 10)
	for i in 14: var b := Basis(Vector3.UP, i * TAU / 14); klocek(b * Vector3(.42, 0, 0) + Vector3(0, 1.225, 1.4), Vector3(.54, .02, .09), "8d9294", b * Basis(Vector3.RIGHT, .4))
	plyta([Vector3(-.72, 1.2, .5), Vector3(.72, 1.2, .5), Vector3(.92, 2.0, .28), Vector3(.92, 3.25, -.06), Vector3(.62, 3.55, -.14), Vector3(-.62, 3.55, -.14), Vector3(-.92, 3.25, -.06), Vector3(-.92, 2.0, .28)], .09, "c4c6c0", B)
	plyta([Vector3(-.6, 1.5, .48), Vector3(.6, 1.5, .48), Vector3(.74, 2.1, .32), Vector3(.7, 3.1, .05), Vector3(-.7, 3.1, .05), Vector3(-.74, 2.1, .32)], .02, "a9aca6", "a9aca6"); toczone([[.05, .001, S], [.05, .16, S], [0, .2, S]], Vector3(0, 2.4, .27), 12, Vector3.ONE, Basis(Vector3.RIGHT, -.26))
	for s in [-1, 1]: pret(Vector3(s * .5, 1.2, .95), Vector3(s * .62, 2.05, .3), .035, S, 6)
	# wylot wentylatora: kierownice i pokrywy pod kadłubem
	klocek(Vector3(0, -1.0, 2.2), Vector3(.7, .1, 1.1), D)
	# podwozie schowane w locie: widać tylko zarys zamkniętych pokryw
	naklejka(T, 5.5, 3.9, -74, -70, L); naklejka(T, 5.52, 5.46, -88, -70, L); naklejka(T, 3.94, 3.88, -88, -70, L)
	# dysza: trzy obrócone pierścienie, na końcu ząbkowane płatki i żar
	toczone([[.1, .84, C], [-.4, .82, C], [-.42, .8, "3b3b39"], [-.75, .78, "3b3b39"]], Vector3(0, .02, -6.1), 20)
	var o1 := Basis(Vector3.RIGHT, -.62); toczone([[.35, .78, "45443f"], [-.55, .77, "45443f"]], Vector3(0, -.08, -6.95), 20, Vector3.ONE, o1); toczone([[.02, .8, L], [-.05, .8, L]], Vector3(0, -.05, -6.9), 20, Vector3.ONE, o1)
	var o2 := Basis(Vector3.RIGHT, -1.36); var P := Vector3(0, -.55, -7.25); toczone([[.45, .77, "3b3b39"], [-.35, .74, "3b3b39"], [-.4, .7, "7a4a30"], [-.75, .66, "b5622c"]], P, 20, Vector3.ONE, o2)
	for i in 15: var a := i * TAU / 15; var b := o2 * Basis(Vector3.BACK, a); plyta([P + b * Vector3(.66, -.14, -.72), P + b * Vector3(.66, .14, -.72), P + b * Vector3(.57, 0, -1.22)], .05, "ff9a3a", "e07a2a"); plyta([P + b * Vector3(.69, -.13, -.4), P + b * Vector3(.69, .13, -.4), P + b * Vector3(.64, .1, -.95), P + b * Vector3(.64, -.1, -.95)], .05, C, B)
	toczone([[-.7, .62, "ff8a2a"], [-.55, .6, "ff8a2a"], [-.4, .36, "ffc24a"], [-.35, .001, "fff0b0"]], P, 18, Vector3.ONE, o2)
	# działko w zasobniku pod brzuchem
	bryla([[-.2, -1.22, .05, .05, .05, 2.0], [-.7, -1.2, .26, .24, .28, 2.0], [-2.6, -1.12, .28, .24, .28, 2.0], [-3.6, -1.0, .05, .05, .05, 2.0]], C, Vector3.ZERO, .5, 8); pret(Vector3(0, -1.24, -.5), Vector3(0, -1.24, .5), .07, D, 6)
	zapisz("f_f35")
	# wieżyczka: betonowa podstawa, pancerny obrotowy bęben z liną i podwójna wyrzutnia haków w stronę +z
	var Z := "6d7347"; var Z2 := "565c38"
	pion([[.7, 2.0, "9a968a"], [.7, 2.1, "8a867a"], [0, 2.3, "8a867a"], [-1.5, 2.3, "77736a"]], Vector3.ZERO, 12); for i in 6: var b := Basis(Vector3.UP, i * TAU / 6); klocek(b * Vector3(1.85, .76, 0), Vector3(.24, .12, .24), D, b)
	pion([[3.0, 1.15, Z], [2.9, 1.3, Z], [1.2, 1.45, Z2], [.7, 1.5, Z2]], Vector3.ZERO, 14)
	klocek(Vector3(0, 3.75, 0), Vector3(2.0, 1.5, 1.9), Z); klocek(Vector3(0, 4.55, -.1), Vector3(1.6, .16, 1.5), Z2); klocek(Vector3(0, 3.7, .98), Vector3(1.9, .3, .06), "e0b23a")
	for s in [-1, 1]:
		toczone([[.9, .001, D], [.9, .24, D], [-.6, .3, "3a3f40"], [-.6, .001, D]], Vector3(s * .5, 4.1, 1.2), 10)
		toczone([[.22, .001, "b0a48c"], [.22, .62, "b0a48c"], [-.22, .62, "b0a48c"], [-.22, .001, "b0a48c"]], Vector3(s * 1.2, 3.6, -.2), 14, Vector3.ONE, Basis(Vector3.UP, PI / 2)); toczone([[.26, .001, D], [.26, .3, D], [.2, .7, D], [.2, .001, D]], Vector3(s * 1.24, 3.6, -.2), 14, Vector3.ONE, Basis(Vector3.UP, s * PI / 2))
	pret(Vector3(.6, 4.6, -.5), Vector3(.6, 6.0, -.5), .035, D, 5); kula(Vector3(.6, 6.05, -.5), .12, "ff4030", 8)
	zapisz("f_lapacz"); quit()
