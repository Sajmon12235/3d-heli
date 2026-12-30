extends "res://narzedzia/blackhawk.gd"
# Little Bird według zdjęć: jajowata kabina ze szklanym przodem, otwarte drzwi z pilotami, belki z karabinami i dużymi zasobnikami, płozy.
# godot --headless --path godot -s narzedzia/littlebird.gd -- [brazowy|oliwkowy|czarny]  (w grze jest brązowy)
const JAJO := [[2.12, -.1, .05, .05, .05, 2], [2.03, -.09, .28, .26, .25, 2], [1.8, -.05, .56, .54, .47, 2], [1.42, .02, .78, .79, .63, 2.1], [1.0, .08, .91, .93, .75, 2.2], [.9, .09, .93, .95, .77, 2.2], [.15, .13, .965, 1.0, .85, 2.3], [.02, .14, .96, 1.0, .86, 2.3], [-.62, .18, .88, .92, .8, 2.3], [-1.0, .25, .73, .78, .64, 2.2], [-1.4, .37, .5, .56, .43, 2.1], [-1.85, .47, .29, .31, .27, 2], [-2.4, .51, .21, .22, .2, 2], [-3.5, .56, .165, .17, .16, 2], [-4.75, .61, .12, .13, .12, 2], [-4.92, .61, .05, .06, .06, 2]]
func barwy_l(k: String) -> void:
	HA = "4f5340"; HB = "3b3e30"; HC2 = "686c55"; HS = "2c2e24"; HN = "c9c8b4"
	if k == "czarny": HA = "363a3c"; HB = "26292b"; HC2 = "52585b"; HS = "191b1c"; HN = "c4c9cc"
	if k == "brazowy": HA = "685c48"; HB = "4d4435"; HC2 = "85775f"; HS = "372f24"; HN = "241f18"
func otwor(z: float, st: float) -> bool: return z > 1.0 and st > -40 or z < .9 and z > .15 and st > -40 and st < 50 or z < .02 and z > -.62 and st > -40 and st < 40
func pilot(x: float) -> void: # w hełmie z goglami, na fotelu, ręce na sterach
	klocek(Vector3(x, -.42, .32), Vector3(.44, .16, .46), CI); klocek(Vector3(x, -.02, .06), Vector3(.44, .76, .12), CI, Basis(Vector3.RIGHT, -.12)); zolnierz(Vector3(x, -.34, .26), "8a8260", 1.25); pion([[.5, .001, "3c4034"], [.48, .1, "3c4034"], [.38, .165, "3c4034"], [.24, .17, "3c4034"], [.2, .13, "3c4034"]], Vector3(x, .14, .28), 12); klocek(Vector3(x, .46, .43), Vector3(.2, .09, .06), "15181a")
	for e in [1, -1]: rura([Vector3(x + e * .1, -.3, .4), Vector3(x + e * .13, -.26, .86), Vector3(x + e * .13, -.58, 1.08)], .075, "7c7556", 6)
	pret(Vector3(x, -.55, .78), Vector3(x, -.16, .7), .02, CI, 5)
func littlebird() -> void:
	var T := JAJO; bryla(T, func(z, st): return "" if otwor(z, st) else HB if st < -50 else HA, Vector3.ZERO, .14, 18)
	bryla(T.map(func(r): return [r[0], r[1], r[2] * .955, r[3] * .955, r[4] * .955, r[5]]).filter(func(r): return r[0] > -1.3 and r[0] < 2.1), func(z, st): return "" if otwor(z, st) else "1f2220", Vector3.ZERO, .2, 18) # ciemne wnętrze
	# szklany przód w cienkiej ramie, ze słupkiem pośrodku
	naklejka(T, 2.115, 1.0, -40, 90, "szklo", .004); naklejka(T, 1.03, .97, -42, 90, HS, .014); naklejka(T, 2.1, 1.0, -43, -39, HS, .014); naklejka(T, 2.11, 1.0, 87, 90, HS, .014); naklejka(T, 1.99, 1.0, 18, 20.5, HS, .012)
	for q in [[.9, .15, -40.0, 50.0], [.02, -.62, -40.0, 40.0]]: # obramowania otwartych drzwi
		naklejka(T, q[0] + .035, q[0] - .01, q[2] - 2, q[3] + 2, HC2, .014); naklejka(T, q[1] + .01, q[1] - .035, q[2] - 2, q[3] + 2, HC2, .014); naklejka(T, q[0] + .03, q[1] - .03, q[2] - 2, q[2] + .8, HC2, .014); naklejka(T, q[0] + .03, q[1] - .03, q[3] - .8, q[3] + 2, HC2, .014)
	klocek(Vector3(0, -.54, .2), Vector3(1.3, .05, 1.7), "2b2e2a"); klocek(Vector3(0, -.5, 1.25), Vector3(.8, .05, .5), "2b2e2a"); klocek(Vector3(0, .15, -.66), Vector3(1.4, 1.3, .05), "2b2e2a"); for x in [.43, -.43]: pilot(x)
	bok([[1.5, -.5, .16], [1.55, .12, .24], [1.3, .24, .24], [1.2, -.5, .16]], CI); for i in 3: klocek(Vector3(-.14 + i * .14, .1, 1.26), Vector3(.1, .1, .02), "4f8f7a", Basis(Vector3.RIGHT, .2)) # tablica przyrządów
	for s in [1, -1]: skrzynka(Vector3(s * .5, -.28, -.3), Vector3(.5, .42, .44), "5a5f43"); klocek(Vector3(s * .55, .2, -.56), Vector3(.4, .5, .1), "8a8260")
	naklejka(T, -.75, -1.05, -20, 24, HS, .006); naklejka(T, -.775, -1.025, -18, 22, HA, .012); for z in [-2.1, -3.3, -4.3]: naklejka(T, z, z - .025, -90, 90, HS, .006)
	# garb silnika z wlotem, wydech z tyłu kadłuba
	var S := [[.5, 1.02, .05, .04, .05, 2], [.4, 1.02, .24, .16, .2, 2.4], [.1, 1.04, .35, .33, .3, 2.7], [-.4, 1.03, .39, .38, .34, 2.7], [-.95, .96, .35, .33, .34, 2.5], [-1.5, .78, .22, .2, .24, 2.2], [-1.9, .68, .06, .06, .08, 2]]
	bryla(S, func(_z, st): return HA if st < 60 else HB); naklejka(S, .38, .12, 6, 50, "0f1110", .012); naklejka(S, .4, .36, 0, 56, HC2, .02); for z in [-.35, -.5, -.65]: naklejka(S, z, z - .08, 8, 40, HS, .012); naklejka(S, -.05, -.075, 0, 90, HS, .006)
	tf = Transform3D(Basis(Vector3.RIGHT, -.42), Vector3(0, .02, -1.42)); toczone([[.2, .2, HB], [.0, .22, "4c4f4b"], [-.26, .21, "4c4f4b"], [-.28, .17, "0d0e0d"], [-.05, .16, "0d0e0d"], [-.05, .001, "0d0e0d"]], Vector3.ZERO, 16); tf = Transform3D.IDENTITY
	maszt(Vector3(0, 1.854, -.135), 1.36, .075, HB); napis_bok(T, "SG-TECH", -2.75, 2, .16, HN)
	var c := Vector3(0, 1.02, -2.05); pret(Vector3(0, .68, -2.05), c - Vector3(0, .11, 0), .014, CI, 5); for i in 10: var a := TAU * i / 10; var b := TAU * (i + 1) / 10; pret(c + Vector3(0, sin(a), cos(a)) * .11, c + Vector3(0, sin(b), cos(b)) * .11, .014, CI, 5) # antena pętlowa
	# ogon: skośny statecznik, płyta na szczycie z tarczami, dolna płetwa z podpórką
	pletwa([[.52, -4.02, .92, .09], [.8, -4.22, .76, .085], [1.45, -4.58, .6, .07], [2.1, -4.86, .5, .05]], func(_i, j, _g): return HB if j > 6 else HA); pletwa([[.66, -4.2, .66, .07], [.15, -4.42, .52, .05], [-.4, -4.72, .32, .03]], HB); rura([Vector3(0, -.36, -4.86), Vector3(0, -.62, -5.02), Vector3(0, -.64, -5.2)], .022, CI, 5)
	poziomy([[0, 2.1, -4.72, .62, .06], [1.1, 2.12, -4.78, .5, .04]], func(_i, j, _g): return HC2 if j < 2 else HB if j > 6 else HA); for s in [1, -1]: pletwa([[1.88, -4.82, .42, .03], [2.12, -4.7, .62, .04], [2.42, -4.92, .42, .03]], HB, s * 1.12); napis3("07", Vector3(s * .075, 1.12, -4.72), Vector3(0, 0, -s), Vector3.UP, .22, HN)
	pret(Vector3(.0, .63, -4.64), Vector3(.3, .648, -4.64), .075, "3a3f41"); swiatla(1.14, 2.14, -4.66); kula(Vector3(0, 2.18, -5.1), .04, "ffffff", 6); kula(Vector3(0, -.74, .2), .05, CZER, 6)
	# belki z uzbrojeniem: karabin sześciolufowy przy kadłubie, duży zasobnik na końcu
	for z in [.34, .02]: pret(Vector3(-1.78, -.34, z), Vector3(1.78, -.34, z), .05, HB, 8)
	for s in [1, -1]:
		klocek(Vector3(s * 1.16, -.3, .18), Vector3(.4, .06, .7), HB); klocek(Vector3(s * 1.2, -.46, .22), Vector3(.24, .24, .66), CI); skrzynka(Vector3(s * 1.12, -.14, .12), Vector3(.34, .26, .46), HB); karabin(Vector3(s * 1.2, -.48, .7), .78, .058)
		klocek(Vector3(s * 1.7, -.4, .18), Vector3(.1, .14, .5), CI); var o := Vector3(s * 1.7, -.68, .2); toczone([[.72, .001, "151716"], [.72, .235, HC2], [.7, .262, HC2], [.4, .262, HC2], [.37, .272, HB], [.31, .272, HB], [.28, .262, HA], [-.6, .262, HA], [-.74, .19, HB], [-.74, .001, CI]], o, 18)
		for i in 19: var r := 0.0 if i == 0 else .1 if i < 7 else .195; var a := TAU * i / 6 if i < 7 else TAU * i / 12 + .26; toczone([[.03 if i < 7 else .0, .001, "d9512f" if i < 7 else "050606"], [.0, .03, "d9512f" if i < 7 else "050606"], [.012, .034, "9da19a"], [.012, .044, "9da19a"], [-.02, .044, "9da19a"]], o + Vector3(cos(a) * r, sin(a) * r, .725), 7)
	# płozy na ukośnych goleniach, duża głowica z kamerami pod nosem
	for s in [1, -1]:
		rura([Vector3(s * 1.05, DOL + .34, 2.02), Vector3(s * 1.05, DOL + .15, 1.84), Vector3(s * 1.05, DOL + .055, 1.6), Vector3(s * 1.05, DOL + .055, -1.35)], .052, CI)
		for q in [[.98, .85], [-.45, -.62]]: rura([Vector3(s * .5, -.56, q[0]), Vector3(s * .98, DOL + .2, q[1]), Vector3(s * 1.05, DOL + .06, q[1])], .055, HB); klocek(Vector3(s * 1.05, DOL + .07, q[1]), Vector3(.13, .1, .24), HB)
	pion([[.26, .14, HB], [.1, .17, HB]], Vector3(0, -.86, 1.5), 12); glowica(Vector3(0, -.86, 1.52), .22, "34383a"); for s in [1, -1]: klocek(Vector3(s * .23, -.84, 1.5), Vector3(.05, .3, .16), HB)
	antena(Vector3(0, -.7, -.35), -.22, CI); for q in [[1.0, .95, .16], [-.6, 1.05, -.2]]: pret(Vector3(.06, q[0], q[1]), Vector3(.06, q[0] + q[2], q[1] + .1), .022, CI, 5)
	zapisz("h_light"); piasta(.21, CI); lopaty(6, 3.42, .22, .14, .08, "9a9c8c"); zapisz("h_light_r")
	# śmigło ogonowe w biało-czerwone pasy
	for i in 4:
		tf = Transform3D(Basis(Vector3.RIGHT, [0.0, PI * .4, PI, PI * 1.4][i]), Vector3.ZERO)
		for q in [[.05, .22, "262a2b"], [.22, .36, "c8392a"], [.36, .5, "f0ece0"], [.5, .63, "c8392a"], [.63, .76, "f0ece0"]]: klocek(Vector3(0, (q[0] + q[1]) / 2, 0), Vector3(.03, q[1] - q[0], .14), q[2])
	tf = Transform3D.IDENTITY; toczone([[.09, .001, STALOWY], [.08, .07, STALOWY], [-.06, .09, "3a3f41"], [-.09, .001, "3a3f41"]], Vector3.ZERO, 10, Vector3.ONE, Basis(Vector3.UP, PI / 2)); zapisz("h_light_t")
func _init() -> void:
	if get_script().resource_path.ends_with("littlebird.gd"): var a := OS.get_cmdline_user_args(); barwy_l(a[0] if a.size() else "brazowy"); littlebird(); quit()
