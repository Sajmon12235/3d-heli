extends "res://narzedzia/wrogowie.gd"
# Behemot, boss z City Hit: grafika/f_titan.res (kadłub), f_titan_t.res (wieża z działem laserowym), subgun.res i subpod.res (małe wieżyczki).
# Dwa masywne moduły gąsienic ze skośnym pancerzem, płaska kanciasta wieża, z prawej działo szynowe, z lewej skrzynia rakiet.
# godot --headless --path godot -s narzedzia/behemot.gd
const A := "6a7560"; const B := "464f43"; const J := "8f9a83"; const C := "2f352e"; const ZAR := "ff6a3c"
func plytka(p: Array, gr: float, k1: String, k2 := C) -> void: # wypukła płyta pancerza ze ściętymi krawędziami
	var n: Vector3 = (p[1] - p[0]).cross(p[2] - p[0]).normalized() * gr; var s := Vector3.ZERO; for v in p: s += v / p.size()
	obrecze([p, p.map(func(v): return v + n * .6), p.map(func(v): return v.lerp(s, .09) + n)], func(i, _j): return k1 if i > 0 else k2)
func obrecze(p: Array, kolor) -> void: # bryła z kolejnych obwodów
	var t := []; var n: int = p[0].size(); var kk := func(i: int, j: int) -> String: return kolor.call(i, j) if kolor is Callable else kolor
	for i in p.size() - 1: for j in n: var j2 := (j + 1) % n; t.append([p[i][j], p[i][j2], p[i + 1][j2], kk.call(i, j)]); t.append([p[i][j], p[i + 1][j2], p[i + 1][j], kk.call(i, j)])
	for e in [0, p.size() - 1]:
		var s := Vector3.ZERO; for v in p[e]: s += v / n
		for j in n: t.append([s, p[e][(j + 1) % n], p[e][j], kk.call(99 if e else 0, j)] if e == 0 else [s, p[e][j], p[e][(j + 1) % n], kk.call(99, j)])
	czesc(t)
func lustro(p: Array, s: float) -> Array:
	var w := p.map(func(v): return Vector3(v.x * s, v.y, v.z))
	if s < 0: w.reverse()
	return w
func kadlub_b() -> void:
	for s in [1, -1]:
		# gąsienica: z przodu odsłonięta, uniesione koła napinające
		gasienica(s * 4.05, 2.5, [[5.75, 1.45, .95], [-5.75, 1.4, .9], [4.3, .68, .66], [-4.3, .68, .66]], [4.3, 2.58, .86, -.86, -2.58, -4.3], .66, s, B, .5)
		for q in [[5.75, 1.45], [-5.75, 1.4]]: toczone([[.3, .001, J], [.3, .3, J], [.22, .36, B], [.22, .62, A], [.1, .72, A], [0, .72, A]], Vector3(s * 5.3, q[1], q[0]), 16, Vector3.ONE, Basis(Vector3.UP, s * PI / 2))
		# górny pancerz modułu: skos z przodu, płaski dach pod małe wieżyczki
		bok([[4.95, 2.32, 1.3], [4.3, 2.72, 1.3], [-5.0, 2.72, 1.3], [-6.3, 2.35, 1.2], [-6.5, 1.95, 1.2], [4.9, 1.95, 1.3]], func(i): return J if i == 0 else A if i in [1, 2] else B, Vector3(s * 4.05, 0, 0))
		# ścięty blok na czole gąsienicy, z belką i uchwytem jak na zdjęciu
		bok([[6.95, 1.75, .62], [6.7, 2.35, .62], [5.4, 2.98, .72], [4.3, 3.0, .72], [4.3, 2.55, .72], [6.0, 2.2, .62]], A, Vector3(s * 4.05, 0, 0)); klocek(Vector3(s * 4.05, 2.78, 5.85), Vector3(.5, .16, 1.1), J, Basis(Vector3.RIGHT, .45)); klocek(Vector3(s * 4.05, 1.9, 6.92), Vector3(.9, .26, .22), C); lampa(Vector3(s * 4.3, 1.9, 7.06), .1); lampa(Vector3(s * 3.8, 1.9, 7.06), .1)
		# boczne płyty: rząd rombów zachodzących na siebie
		klocek(Vector3(s * 5.36, 2.3, -.7), Vector3(.12, .5, 10.4), B)
		for i in 6:
			var z := 3.7 - i * 1.72; plytka(lustro([Vector3(5.36, 2.34, z + .72), Vector3(5.42, 1.62, z + .95), Vector3(5.38, 1.0, z + .42), Vector3(5.38, 1.0, z - .42), Vector3(5.42, 1.62, z - .95), Vector3(5.36, 2.34, z - .72)], s), .16, A if i % 2 else J, C)
			klocek(Vector3(s * 5.56, 1.75, z), Vector3(.05, .1, .8), CR if i in [1, 4] else C)
		# zasobniki na zewnętrznej krawędzi dachu
		for i in 3: var o := Vector3(s * 4.75, 3.0, 1.75 - i * 1.12); klocek(o, Vector3(.85, .56, .96), B); klocek(o + Vector3(0, .3, 0), Vector3(.78, .06, .88), J); for e in [-.24, .24]: klocek(o + Vector3(s * .02, .03, e), Vector3(.9, .6, .07), C)
		for i in 5: klocek(Vector3(s * 3.3, 2.75, 1.9 - i * .8), Vector3(.7, .06, .5), B if i % 2 else J)
		klocek(Vector3(s * 4.05, 2.85, -5.4), Vector3(1.7, .3, 1.1), B); for i in 4: klocek(Vector3(s * 4.05, 3.02, -5.05 - i * .24), Vector3(1.4, .05, .1), C)
		napis_t("77", Vector3(s * 5.33, 2.32, -5.75), .55, s)
	# kadłub między gąsienicami: klin, na nim pochylone płyty i sześciokątny właz kierowcy
	bok([[6.3, .95, 1.7], [6.75, 1.45, 1.75], [6.2, 1.95, 2.0], [3.6, 3.05, 2.75], [-5.9, 3.2, 2.75], [-6.9, 2.6, 2.6], [-7.0, 1.4, 2.6], [-6.1, .9, 2.6], [5.4, .8, 1.9]], func(i): return B if i in [6, 7, 8, 0] else A)
	for s in [1, -1]:
		plytka(lustro([Vector3(.62, 2.02, 6.3), Vector3(1.85, 2.0, 6.15), Vector3(2.5, 3.02, 3.75), Vector3(1.25, 3.05, 3.75)], s), .2, J, B); klocek(Vector3(s * 1.2, 2.02, 6.4), Vector3(.5, .24, .3), C); lampa(Vector3(s * 1.2, 2.02, 6.58), .13)
		klocek(Vector3(s * 1.75, 2.9, 4.6), Vector3(.12, .2, 1.6), C, Basis(Vector3.RIGHT, .4)); pret(Vector3(s * 1.5, 1.25, 6.7), Vector3(s * 1.5, 1.05, 7.15), .12, ME, 8)
	obrecze([[Vector3(.55, 2.2, 5.95), Vector3(.78, 2.55, 5.1), Vector3(.5, 2.95, 4.2), Vector3(-.5, 2.95, 4.2), Vector3(-.78, 2.55, 5.1), Vector3(-.55, 2.2, 5.95)], [Vector3(.42, 2.55, 5.85), Vector3(.62, 2.95, 5.05), Vector3(.42, 3.2, 4.3), Vector3(-.42, 3.2, 4.3), Vector3(-.62, 2.95, 5.05), Vector3(-.42, 2.55, 5.85)]], A); klocek(Vector3(0, 2.52, 5.95), Vector3(.62, .12, .1), ZAR)
	klocek(Vector3(0, 1.45, 6.78), Vector3(2.2, .34, .14), CR); for i in 5: klocek(Vector3(-.88 + i * .44, 1.45, 6.86), Vector3(.16, .34, .03), C, Basis(Vector3.BACK, .5))
	klocek(Vector3(0, 3.2, -.8), Vector3(5.2, .16, 9.0), B)
	# silnik z tyłu: żaluzje, żar i cztery wydechy
	for x in [-1.5, 0, 1.5]: klocek(Vector3(x, 3.32, -4.9), Vector3(1.2, .14, 1.9), C); for i in 5: klocek(Vector3(x, 3.41, -4.2 - i * .36), Vector3(1.1, .06, .12), J, Basis(Vector3.RIGHT, .4)); klocek(Vector3(x, 3.36, -4.4 - i * .36), Vector3(1.0, .05, .08), ZAR)
	for x in [-1.9, -1.1, 1.1, 1.9]: toczone([[.42, .001, ZAR], [.42, .2, ZAR], [.55, .26, C], [.5, .32, C], [-.4, .32, B]], Vector3(x, 2.3, -6.9), 12, Vector3.ONE, Basis(Vector3.UP, PI))
	zapisz("f_titan")
func wieza_b() -> void: # oś obrotu w zerze; lufa działa: x 2.95, y 1.75, z 7.1 (zasady.gd, behemot)
	pion([[.5, 2.5, B], [.35, 2.75, B], [.1, 2.85, J], [-.12, 2.85, C]], Vector3.ZERO, 28)
	var plan := [Vector2(1.25, 3.3), Vector2(2.35, 2.2), Vector2(2.75, .4), Vector2(2.6, -2.0), Vector2(1.7, -3.2), Vector2(-1.7, -3.2), Vector2(-2.6, -2.0), Vector2(-2.75, .4), Vector2(-2.35, 2.2), Vector2(-1.25, 3.3)]
	var ob := func(y: float, k: float, dz := 0.0) -> Array: return plan.map(func(q): return Vector3(q.x * k, y, q.y * k + dz))
	obrecze([ob.call(.4, .86), ob.call(.95, 1.0), ob.call(1.35, .98), ob.call(2.0, .74, -.15), ob.call(2.12, .7, -.15)], func(i, j): return C if i == 0 else B if i == 1 else (A if j % 2 else J) if i == 2 else A)
	# przód: maska z wąskim wizjerem i policzki
	bok([[3.85, .75, .8], [3.95, 1.1, .8], [3.1, 1.75, .95], [1.6, 2.05, 1.0], [1.6, .5, .95], [3.3, .45, .8]], B); klocek(Vector3(0, 1.32, 3.72), Vector3(1.2, .13, .16), ZAR, Basis(Vector3.RIGHT, .6)); klocek(Vector3(0, .85, 3.94), Vector3(.7, .3, .1), C); for s in [1, -1]: klocek(Vector3(s * .62, 1.0, 3.92), Vector3(.2, .5, .16), J)
	for s in [1, -1]:
		pion([[.78, .001, "dfe5df"], [.74, .16, "dfe5df"], [.62, .3, "c3cbc2"], [.44, .38, "c3cbc2"], [.42, .44, C], [.3, .44, C], [.28, .5, J], [0, .54, B]], Vector3(s * 1.05, 2.05, 1.05), 18) # kopuły czujników
		klocek(Vector3(s * .95, 2.2, -.45), Vector3(.9, .22, 1.0), B); klocek(Vector3(s * .95, 2.34, -.45), Vector3(.66, .1, .74), J); klocek(Vector3(s * .95, 2.36, .02), Vector3(.5, .14, .1), "3b6a76")
		plytka(lustro([Vector3(1.5, 1.42, 2.75), Vector3(2.2, 1.42, 1.95), Vector3(1.72, 1.98, 1.35), Vector3(1.2, 1.98, 1.9)], s), .1, A, C)
	for i in 7: klocek(Vector3(0, 2.2, -1.35 - i * .2), Vector3(1.5, .12, .09), C if i % 2 else J, Basis(Vector3.RIGHT, -.3)) # żebra na tylnym dachu
	klocek(Vector3(0, 2.18, .55), Vector3(.7, .16, 1.5), J); klocek(Vector3(0, 1.35, -3.25), Vector3(2.6, .7, .5), B); for i in 5: klocek(Vector3(-1.0 + i * .5, 1.35, -3.52), Vector3(.3, .5, .06), C)
	pret(Vector3(-.7, 2.1, -2.2), Vector3(-.75, 4.3, -2.5), .03, C, 5); pret(Vector3(.6, 2.1, -2.3), Vector3(.62, 3.5, -2.5), .03, C, 5)
	# prawa strona: działo szynowe z laserem, dwie szyny i żarzące się szczeliny
	klocek(Vector3(2.55, 1.6, -.2), Vector3(.8, .8, 1.6), B)
	var osm := func(w: float, h: float, f: float) -> Array: return [Vector2(w, h - f), Vector2(w - f, h), Vector2(f - w, h), Vector2(-w, h - f), Vector2(-w, f - h), Vector2(f - w, -h), Vector2(w - f, -h), Vector2(w, f - h)]
	loftz([[2.9, osm.call(.42, .5, .12)], [2.3, osm.call(.58, .68, .16)], [-1.9, osm.call(.62, .74, .18)], [-2.9, osm.call(.42, .5, .14)]], func(_i, j): return J if j in [1, 0, 2] else A, Vector3(2.95, 1.75, 0))
	for y in [1, -1]: loftz([[7.1, osm.call(.4, .17, .08)], [6.6, osm.call(.44, .2, .08)], [2.6, osm.call(.46, .2, .08)]], A if y > 0 else B, Vector3(2.95, 1.75 + y * .33, 0))
	klocek(Vector3(2.95, 1.75, 4.7), Vector3(.34, .4, 4.3), C); klocek(Vector3(2.95, 1.75, 6.95), Vector3(.3, .3, .1), "ffd9a8"); klocek(Vector3(2.95, 1.75, 6.88), Vector3(.46, .42, .14), ZAR)
	for s in [1, -1]:
		klocek(Vector3(2.95 + s * .4, 1.75, 6.55), Vector3(.12, .92, .6), J); for i in 4: klocek(Vector3(2.95 + s * .2, 1.75, 5.7 - i * .62), Vector3(.1, .34, .34), ZAR, Basis(Vector3.RIGHT, .25)); klocek(Vector3(2.95 + s * .4, 1.75, 5.38 - i * .62), Vector3(.12, .8, .2), B, Basis(Vector3.RIGHT, .25))
	klocek(Vector3(2.95, 2.55, .2), Vector3(.5, .2, 2.6), J); klocek(Vector3(2.95, 2.68, 1.2), Vector3(.34, .3, .5), B); klocek(Vector3(2.95, 2.68, 1.47), Vector3(.22, .18, .04), "7fd0e0"); rura([Vector3(3.5, 1.3, -1.8), Vector3(3.62, 1.2, 0), Vector3(3.5, 1.3, 2.2)], .08, C, 6)
	# lewa strona: skrzynia z sześcioma ciężkimi rakietami i zasobnik
	klocek(Vector3(-2.5, 1.5, .1), Vector3(.7, .7, 1.4), B)
	tf = Transform3D(Basis(Vector3.RIGHT, -.1), Vector3(-3.15, 1.7, .55)); klocek(Vector3.ZERO, Vector3(1.35, 1.75, 2.5), A); klocek(Vector3(0, .9, -.1), Vector3(1.15, .1, 2.0), J); klocek(Vector3(0, 0, -1.35), Vector3(1.1, 1.4, .3), B)
	for y in [-.29, .29]: klocek(Vector3(0, y, 0), Vector3(1.42, .05, 2.4), C)
	for e in [-1, 1]: for j in 3: toczone([[.12, .001, CR], [.1, .1, CR], [-.02, .2, "d9d3bf"], [-.02, .22, "0e0f0d"], [.1, .24, "0e0f0d"], [.14, .24, J], [.14, .29, J], [-.05, .29, J]], Vector3(e * .33, (j - 1) * .57, 1.24), 14)
	klocek(Vector3(-.72, .25, -.3), Vector3(.16, .9, 1.2), J); tf = Transform3D.IDENTITY
	zapisz("f_titan_t")
func male() -> void:
	pion([[.32, .74, B], [.12, .86, B], [-.12, .9, C]], Vector3.ZERO, 14) # podwójne działko w kanciastej osłonie
	loftz([[1.0, [Vector2(.3, .34), Vector2(.36, .62), Vector2(.2, .8), Vector2(-.2, .8), Vector2(-.36, .62), Vector2(-.3, .34)]], [.25, [Vector2(.62, .3), Vector2(.72, .68), Vector2(.42, 1.08), Vector2(-.42, 1.08), Vector2(-.72, .68), Vector2(-.62, .3)]], [-.8, [Vector2(.5, .3), Vector2(.6, .7), Vector2(.36, 1.0), Vector2(-.36, 1.0), Vector2(-.6, .7), Vector2(-.5, .3)]]], func(_i, j): return J if j in [1, 3] else A)
	klocek(Vector3(0, .9, .62), Vector3(.34, .09, .1), ZAR, Basis(Vector3.RIGHT, .4))
	for s in [1, -1]: tf = Transform3D(Basis(Vector3.RIGHT, -.3), Vector3(s * .68, .72, .1)); klocek(Vector3(0, 0, 0), Vector3(.3, .42, 1.1), B); klocek(Vector3(0, .24, 0), Vector3(.22, .06, .9), J); toczone([[2.1, .05, "0e0f0d"], [2.1, .13, C], [1.75, .13, C], [1.7, .08, C], [.5, .09, C]], Vector3.ZERO, 10); tf = Transform3D.IDENTITY
	zapisz("subgun")
	pion([[.32, .74, B], [.12, .86, B], [-.12, .9, C]], Vector3.ZERO, 14); for s in [1, -1]: bok([[.4, .3, .08], [.25, 1.1, .08], [-.3, 1.1, .08], [-.5, .3, .08]], B, Vector3(s * .3, 0, 0)) # dwie skośne wyrzutnie obok siebie
	for s in [1, -1]:
		tf = Transform3D(Basis(Vector3.RIGHT, -.45), Vector3(s * .56, 1.25, 0)); var ks := func(w: float, h: float) -> Array: return [Vector2(w, h * .4), Vector2(w * .7, h), Vector2(-w * .7, h), Vector2(-w, h * .4), Vector2(-w, -h * .4), Vector2(-w * .7, -h), Vector2(w * .7, -h), Vector2(w, -h * .4)]
		loftz([[1.1, ks.call(.5, .56)], [.9, ks.call(.53, .6)], [-.7, ks.call(.53, .6)], [-1.15, ks.call(.36, .42)]], func(_i, j): return J if j in [1, 0, 2] else A); klocek(Vector3(0, .62, 0), Vector3(.3, .1, 1.3), B)
		for i in 2: for j in 3: toczone([[.1, .001, CR], [.02, .11, CR], [.02, .13, "0e0f0d"], [.08, .14, C], [.08, .175, B], [-.04, .175, B]], Vector3((i - .5) * .42, (j - 1) * .36, 1.09), 10)
		tf = Transform3D.IDENTITY
	zapisz("subpod")
func _init() -> void: kadlub_b(); wieza_b(); male(); quit()
