extends "res://narzedzia/comanche.gd"
# Black Hawk według zdjęć: pudełkowaty kadłub, trzy szyby czołowe, garb z dwoma silnikami, wysięgniki, sonda do tankowania.
# godot --headless --path godot -s narzedzia/blackhawk.gd -- [oliwkowy|szary|czarny]  (w grze jest oliwkowy)
var HA := "6f777d"; var HB := "535a60"; var HC2 := "8a9298"; var HS := "42484d"; var HN := "23272a"; const CI := "1a1c1d"
func barwy(k: String) -> void:
	if k == "czarny": HA = "33373b"; HB = "24272a"; HC2 = "4a5055"; HS = "1a1c1e"; HN = "b9bfc3"
	if k == "oliwkowy": HA = "575a48"; HB = "424537"; HC2 = "6f7260"; HS = "34372c"; HN = "20221b"
const TB2 := [[3.02, -.38, .06, .05, .06, 2], [2.95, -.38, .3, .17, .2, 2.3], [2.72, -.35, .55, .31, .35, 2.7], [2.36, -.29, .7, .4, .45, 3.2], [2.05, -.24, .77, .38, .52, 3.8], [1.55, -.18, .82, .31, .6, 4.6], [1.1, -.12, .85, .25, .67, 5.2], [1.0, .0, .86, .74, .78, 5.4], [-1.15, .0, .86, .76, .78, 5.4], [-1.6, .06, .8, .72, .72, 4.4], [-2.2, .2, .6, .58, .56, 3.4], [-2.9, .32, .38, .42, .4, 2.7], [-3.8, .38, .28, .33, .3, 2.4], [-4.6, .43, .2, .26, .22, 2.2], [-5.15, .47, .1, .13, .11, 2]]
func blackhawk() -> void:
	var T := TB2; bryla(T, func(_z, st): return HB if st < -52 else HA, Vector3.ZERO, .16, 14)
	# trzy płaskie szyby czołowe, duże okno boczne kabiny i okienko pod nogami pilota
	var L := Vector3(-1, 1, 1); var A1 := Vector3(.29, .2, 2.16); var A2 := Vector3(.74, .17, 1.8); var A3 := Vector3(.865, .1, 1.02); var B1 := Vector3(.3, .84, 1.5); var B2 := Vector3(.69, .78, 1.24); var B3 := Vector3(.8, .72, 1.02); var D1 := Vector3(.3, .86, .85); var D2 := Vector3(.72, .8, .85)
	tafla([A1, A1 * L, B1 * L, B1], Vector3(0, .5, 1), .035, HA); sciana([B1, B1 * L, D1 * L, D1], HA, Vector3.UP); sciana([A1, A1 * L, A1 * L - Vector3(0, .25, -.1), A1 - Vector3(0, .25, -.1)], HA, Vector3.BACK)
	for s in [1, -1]:
		var m := Vector3(s, 1, 1); var k := Vector3(s, .2, 0); tafla([A1 * m, A2 * m, B2 * m, B1 * m], Vector3(s * .6, .4, 1), .035, HA); tafla([A2 * m, A3 * m, B3 * m, B2 * m], k, .045, HA)
		sciana([B1 * m, B2 * m, D2 * m, D1 * m], HA, Vector3.UP); latka([[B2 * m, B3 * m, D2 * m, HA]], k); sciana([A1 * m, A2 * m, A2 * m - Vector3(0, .25, -.05), A1 * m - Vector3(0, .25, -.05)], HA, Vector3(s * .5, 0, 1)); sciana([A2 * m, A3 * m, A3 * m - Vector3(0, .35, 0), A2 * m - Vector3(0, .35, 0)], HA, k)
		for q in [[A1, B1], [A2, B2], [B1, B2], [A1, A2]]: pret(q[0] * m, q[1] * m, .022, HS, 5)
		pret(Vector3(s * .16, .24, 2.18), Vector3(s * .06, .62, 1.84), .012, CI, 4)
	pret(B1, B1 * L, .022, HS, 5); szyba(T, 2.7, 2.34, -50, -16)
	naklejka(T, 2.42, 2.39, -90, 90, HS, .006)
	# drzwi pilota, okno strzelca, otwarte drzwi ładowni i odsunięte skrzydło z dwoma oknami
	for s in [1, -1]:
		var o := Vector3.ZERO; var g := [s]
		naklejka(T, 1.7, 1.06, -38, 4, HS, .006, o, g); naklejka(T, 1.67, 1.09, -36, 4, HA, .012, o, g); klocek(Vector3(s * .86, -.1, 1.2), Vector3(.05, .04, .12), CI)
		naklejka(T, .95, .5, -14, 36, HC2, .012, o, g); naklejka(T, .91, .54, -11, 33, "101211", .02, o, g)
		naklejka(T, .45, -.37, -38, 36, HC2, .012, o, g); naklejka(T, .41, -.33, -36, 33, "101211", .02, o, g)
		naklejka(T, -.3, -1.32, -38, 37, HS, .03, o, g); naklejka(T, -.325, -1.295, -36.5, 35.5, HA, .045, o, g)
		for z in [-.4, -.84]: naklejka(T, z, z - .36, -4, 29, "191c1d", .053, o, g); naklejka(T, z - .025, z - .335, -2, 27, "szklo", .06, o, g)
		for y in [.655, -.665]: klocek(Vector3(s * .855, y, -.45), Vector3(.06, .045, 1.75), HB)
		# strzelec z sześciolufowym karabinem i dwóch żołnierzy w drzwiach
		zolnierz(Vector3(s * .8, -.06, .7), "6a6e58", .95); pret(Vector3(s * .84, -.18, .74), Vector3(s * 1.1, -.06, .74), .035, STALOWY, 6); klocek(Vector3(s * 1.1, .0, .74), Vector3(.13, .15, .34), "33362f"); karabin(Vector3(s * 1.1, .0, .92), .66, .045); klocek(Vector3(s * 1.02, -.13, .64), Vector3(.12, .2, .2), "5c5f45")
		for z in [.22, -.14]: zolnierz(Vector3(s * .84, -.42, z), "6a6e58", .92); pret(Vector3(s * .84, -.44, z), Vector3(s * .98, -.46, z), .06, "5b5f4a", 6); pret(Vector3(s * .98, -.46, z), Vector3(s * .99, -.78, z), .05, "5b5f4a", 6)
		klocek(Vector3(s * .94, -.8, .05), Vector3(.2, .04, .8), CI)
	# garb przekładni i dwa silniki z okrągłymi wlotami
	var S := [[1.12, .74, .08, .06, .1, 2], [1.0, .76, .34, .2, .2, 2.6], [.65, .8, .5, .42, .3, 3], [.1, .84, .54, .56, .3, 3.2], [-.6, .86, .52, .58, .3, 3.2], [-1.3, .82, .46, .46, .3, 3], [-2.0, .72, .32, .32, .3, 2.6], [-2.8, .6, .14, .16, .2, 2.2], [-3.1, .56, .05, .06, .06, 2]]
	bryla(S, func(_z, st): return HA if st < 62 else HB, Vector3.ZERO, .16); for z in [.42, -1.0]: naklejka(S, z, z - .025, 0, 90, HS, .006)
	var N := [[.36, .0, .25, .25, .25, 2], [.24, .0, .31, .31, .31, 2.1], [-.3, .0, .33, .33, .33, 2.3], [-1.0, .0, .33, .33, .32, 2.4], [-1.35, .0, .28, .28, .28, 2.4], [-1.5, .0, .24, .24, .24, 2.4]]
	for s in [1, -1]:
		var o := Vector3(s * .66, 1.04, 0); bryla(N, HA, o, .16); toczone([[.05, .17, HC2], [.05, .235, HC2], [-.05, .26, HC2]], o + Vector3(0, 0, .36), 18); toczone([[.05, .001, "9aa1a5"], [-.03, .09, "9aa1a5"], [.0, .1, "0e0f0f"], [.0, .18, "0e0f0f"]], o + Vector3(0, 0, .37), 16)
		naklejka(N, .02, .0, -90, 90, HS, .006, o); naklejka(N, -.2, -.85, -24, 34, HS, .006, o, [s]); naklejka(N, -.225, -.825, -21, 31, HA, .012, o, [s]); for z in [-.95, -1.05, -1.15]: naklejka(N, z, z - .05, -10, 34, CI, .012, o, [s])
		tf = Transform3D(Basis(Vector3.UP, -s * .38), o + Vector3(s * .02, .0, -1.45)); klocek(Vector3(0, 0, -.12), Vector3(.44, .42, .56), HB); klocek(Vector3(0, 0, -.41), Vector3(.36, .34, .03), "0e0f0f"); for i in 3: klocek(Vector3(0, -.1 + i * .1, -.42), Vector3(.36, .02, .03), HB)
		tf = Transform3D.IDENTITY; klocek(Vector3(s * .5, .92, -.5), Vector3(.4, .34, 1.4), HA)
	maszt(Vector3(0, 1.848, -.088), 1.4, .1, HB); klocek(Vector3(0, 1.44, -1.05), Vector3(.2, .12, .34), CI); kula(Vector3(0, 1.17, -1.75), .06, CZER, 8)
	# belka ogonowa, skośny statecznik z przekładnią na szczycie i duża płyta pozioma
	rura([Vector3(0, .72, -2.9), Vector3(0, .68, -4.6)], .06, HB); for z in [-2.55, -3.5, -4.4]: naklejka(T, z, z - .025, -90, 90, HS, .006)
	pletwa([[.34, -4.3, 1.12, .2], [.72, -4.62, .92, .18], [1.3, -5.0, .76, .15], [1.86, -5.34, .66, .13], [2.02, -5.46, .5, .1]], func(i, j, _g): return HB if j > 6 or i == 3 else HA); kula(Vector3(.02, 1.84, -5.5), .19, HB, 12); toczone([[.3, .07, STALOWY], [.12, .1, HB], [.0, .16, HB]], Vector3(.0, 1.778, -5.5), 12, Vector3.ONE, Basis(Vector3.UP, PI / 2))
	poziomy([[0, .36, -5.0, .86, .09], [.7, .36, -5.02, .84, .08], [1.42, .36, -5.1, .7, .05]], func(_i, j, _g): return HC2 if j < 2 else HS if j == 6 else HB if j > 6 else HA); kula(Vector3(0, 2.06, -5.76), .045, "ffffff", 6)
	for s in [1, -1]: napis3("07", Vector3(s * .19, 1.02, -5.2), Vector3(0, 0, -s), Vector3.UP, .26, HN)
	napis_bok(T, "SG-TECH", -3.2, 6, .2, HN)
	# wysięgniki opadające ku końcom: zasobnik rakiet i zbiornik paliwa
	for s in [1, -1]:
		plat([[Vector3(s * .6, .86, -.2), .72, .15, Vector3.UP], [Vector3(s * 1.4, .78, -.24), .64, .13, Vector3.UP], [Vector3(s * 2.42, .6, -.3), .54, .09, Vector3.UP]], func(_i, j, _g): return HC2 if j < 2 else HB if j > 6 else HA, 1.0); for z in [-.36, -.72]: pret(Vector3(s * .86, .02, z + .06), Vector3(s * 1.5, .7, z), .04, HB, 6)
		bok([[-.2, .72, .05], [-.12, .42, .05], [-.85, .42, .05], [-.76, .72, .05]], HB, Vector3(s * 1.52, .0, 0)); zasobnik(Vector3(s * 1.52, .2, -.42), .235, 1.35, HB, "c4452f")
		bok([[-.28, .62, .05], [-.2, .36, .05], [-.9, .36, .05], [-.8, .62, .05]], HB, Vector3(s * 2.18, .0, 0)); toczone([[.86, .001, HA], [.8, .08, HA], [.6, .17, HA], [.32, .22, HA], [.27, .22, HC2], [.22, .22, HA], [-.5, .22, HA], [-.86, .13, HA], [-1.02, .02, HA]], Vector3(s * 2.18, .14, -.45), 16)
	swiatla(2.44, .6, -.55)
	# kula kamery pod nosem, sonda do tankowania po prawej, anteny
	glowica(Vector3(0, -.74, 2.72), .2, "1f2224"); toczone([[1.98, .001, STALOWY], [1.97, .035, STALOWY], [1.86, .05, "2c3033"], [1.8, .075, HC2], [1.3, .08, HA], [.0, .085, HA], [-.1, .06, HA]], Vector3(-.62, -.02, 1.95), 12); klocek(Vector3(-.68, -.04, 1.9), Vector3(.26, .22, .5), HA)
	for s in [1, -1]: klocek(Vector3(s * .5, .0, 2.32), Vector3(.1, .1, .14), CI)
	antena(Vector3(0, .8, -2.4), .3, HB); antena(Vector3(0, -.76, -.5), -.22, CI); pret(Vector3(0, .88, 1.3), Vector3(0, 1.14, 1.42), .025, CI); pret(Vector3(.12, -.66, 2.2), Vector3(.12, -.9, 2.34), .025, CI); pret(Vector3(-.4, 1.36, .05), Vector3(-1.06, 1.44, .12), .05, HB); pion([[.08, .1, CI], [-.16, .11, CI]], Vector3(-1.08, 1.38, .12), 12)
	# podwozie
	for s in [1, -1]: rura([Vector3(s * .7, -.6, 1.62), Vector3(s * 1.0, -.86, 1.12)], .07, HB); pret(Vector3(s * .84, -.12, 1.04), Vector3(s * 1.0, -.88, 1.1), .055, STALOWY); pret(Vector3(s * .84, -.12, 1.04), Vector3(s * .92, -.5, 1.07), .08, HB); kolo(Vector3(s * 1.1, DOL + .25, 1.1), .25, .18, "7d8488", "191a1b")
	rura([Vector3(0, .24, -3.9), Vector3(0, -.5, -4.25), Vector3(0, DOL + .18, -4.36)], .055, HB); pret(Vector3(0, .22, -4.5), Vector3(0, -.5, -4.27), .04, STALOWY); for s in [1, -1]: kolo(Vector3(s * .1, DOL + .18, -4.38), .18, .11, "7d8488", "191a1b")
	zapisz("h_hawk")
	piasta(.27, CI); for i in 4: tf = Transform3D(Basis(Vector3.UP, TAU * i / 4), Vector3.ZERO); klocek(Vector3(-.36, .0, 0), Vector3(.44, .15, .2), "3a3f42"); pret(Vector3(-.16, .05, .17), Vector3(-.62, .04, .15), .045, STALOWY, 6)
	tf = Transform3D.IDENTITY; pion([[.16, .001, STALOWY], [.14, .16, STALOWY], [.08, .2, "3a3f42"]], Vector3.ZERO, 14); lopaty(4, 4.36, .35, .2, .22, "9ba1a4", .56); zapisz("h_hawk_r"); smiglo(4, .9, .16); zapisz("h_hawk_t")
func _init() -> void:
	if get_script().resource_path.ends_with("blackhawk.gd"): var a := OS.get_cmdline_user_args(); barwy(a[0] if a.size() else "oliwkowy"); blackhawk(); quit()
