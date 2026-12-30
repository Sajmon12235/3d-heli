extends "res://narzedzia/bryly.gd"
# Buduje pięć śmigłowców: grafika/h_<id>.res (kadłub), _r (wirnik), _t (śmigło ogonowe), _g (działko).
# godot --headless --path godot -s narzedzia/smiglowce.gd
# Wirniki i działka obracają się wokół punktów z dane/wspolne.txt (craft). Płozy i koła kończą się na y = -1.13.
const DOL := -1.13; const CZERN := "1c1e1d"; const GUMA := "17191a"; const STALOWY := "7d8488"; const ZIEL := "5cff9a"; const CZER := "ff5040"; const PIASEK := "e9b44a"
var glowny := true # skrypt okret.gd korzysta z tych samych funkcji i nic tu nie zapisuje

# ---------- wspólne części ----------
func swiatla(x: float, y: float, z: float) -> void: for s in [1, -1]: kula(Vector3(s * x, y, z), .045, ZIEL if s > 0 else CZER, 6)
func zasobnik(o: Vector3, r: float, dl: float, k: String, rakiety: String) -> void: # zasobnik lekkich rakiet z siedmioma rurami
	toczone([[dl * .5, .001, CZERN], [dl * .5, r * .93, k], [dl * .5 - .03, r, k], [dl * .32, r, "3a3d39"], [dl * .29, r, k], [-dl * .4, r, k], [-dl * .5, r * .72, CZERN], [-dl * .5, .001, CZERN]], o, 16)
	for i in 7: var a := TAU * i / 6; var q := Vector3(cos(a), sin(a), 0) * r * .6 if i < 6 else Vector3.ZERO; toczone([[.09, .001, rakiety], [0, r * .19, rakiety], [-.02, r * .19, rakiety]], o + q + Vector3(0, 0, dl * .5), 7)
func pocisk(o: Vector3, r: float, dl: float, k: String, glowica: String) -> void: # ciężka rakieta ze skrzydełkami
	toczone([[dl * .5, .001, glowica], [dl * .5 - r * .5, r * .72, glowica], [dl * .5 - r * 1.5, r, k], [dl * .22, r, PIASEK], [dl * .19, r, k], [-dl * .5, r, CZERN], [-dl * .5, .001, CZERN]], o, 10)
	for i in 4: tf = tf * Transform3D(Basis(Vector3.BACK, PI / 4 + i * PI / 2), o); klocek(Vector3(r * 1.6, 0, -dl * .38), Vector3(r * 1.3, .012, dl * .16), k); tf = tf * Transform3D(Basis(Vector3.BACK, PI / 4 + i * PI / 2), o).affine_inverse()
func lopaty(n: int, R: float, c: float, kon: float, skos: float, pas: String, przerwa := .42) -> void: # łopaty z piastą, mankietem i końcówką skośną do tyłu
	for i in n:
		tf = Transform3D(Basis(Vector3.UP, TAU * i / n), Vector3.ZERO); pret(Vector3(-.1, 0, 0), Vector3(-przerwa - .12, .01, 0), .05, STALOWY); klocek(Vector3(-przerwa * .8, .01, 0), Vector3(przerwa * .55, .1, .13), "3a3f41")
		var y := func(x: float) -> float: return .03 - .1 * pow(x / R, 2)
		plat([[Vector3(-przerwa, .01, c * .3), c * .6, .06, Vector3.UP], [Vector3(-przerwa - .3, y.call(przerwa + .3), c * .42), c, .05, Vector3.UP], [Vector3(-R * .84, y.call(R * .84), c * .42), c, .04, Vector3.UP], [Vector3(-R * .845, y.call(R * .845), c * .42), c, .04, Vector3.UP], [Vector3(-R * .9, y.call(R * .9), c * .42), c, .036, Vector3.UP], [Vector3(-R * .905, y.call(R * .905), c * .42), c, .036, Vector3.UP], [Vector3(-R, y.call(R), c * .42 - skos), kon, .02, Vector3.UP]], func(k, j, _g): return pas if k == 3 else "5b6164" if j < 1 and k > 0 else "26292a" if k < 5 else "1d2021", 1.0)
	tf = Transform3D.IDENTITY
func piasta(r: float, kap: String) -> void: pion([[.17, .001, kap], [.15, r * .6, kap], [.09, r * .95, kap], [.03, r, "34393b"], [-.05, r, "34393b"], [-.08, r * .7, CZERN], [-.12, .001, CZERN]], Vector3.ZERO)
func smiglo(n: int, r: float, c: float, katy := []) -> void: # śmigło ogonowe w płaszczyźnie yz
	for i in n:
		tf = Transform3D(Basis(Vector3.RIGHT, katy[i] if katy.size() else TAU * i / n), Vector3.ZERO); plat([[Vector3(0, .05, c * .3), c * .6, .035, Vector3.RIGHT], [Vector3(0, .2, c * .5), c, .03, Vector3.RIGHT], [Vector3(0, r * .82, c * .5), c, .024, Vector3.RIGHT], [Vector3(0, r, c * .4), c * .8, .014, Vector3.RIGHT]], func(k, _j, _g): return "d9d4c2" if k == 2 else "262a2b", 1.0)
	tf = Transform3D.IDENTITY; toczone([[.09, .001, STALOWY], [.08, .07, STALOWY], [-.06, .09, "3a3f41"], [-.09, .001, "3a3f41"]], Vector3.ZERO, 10, Vector3.ONE, Basis(Vector3.UP, PI / 2))
func maszt(p: Vector3, dol: float, r: float, k: String) -> void: # maszt, tarcza sterująca i popychacze
	pion([[p.y - .05, r, STALOWY], [dol, r * 1.25, STALOWY]], Vector3(p.x, 0, p.z), 10); pion([[p.y - .24, r * 1.2, "4a5052"], [p.y - .25, r * 2.7, "4a5052"], [p.y - .31, r * 2.7, "4a5052"], [p.y - .33, r * 1.2, "4a5052"]], Vector3(p.x, 0, p.z), 14)
	for i in 4: var a := TAU * (i + .5) / 4; pret(Vector3(p.x + cos(a) * r * 2.3, p.y - .28, p.z + sin(a) * r * 2.3), Vector3(p.x + cos(a) * r * 1.8, p.y - .02, p.z + sin(a) * r * 1.8), .018, STALOWY, 5)
	pion([[dol + .16, r * 1.3, k], [dol + .06, r * 2.4, k], [dol - .1, r * 3.4, k]], Vector3(p.x, 0, p.z), 14)
func plozy(x: float, z0: float, z1: float, wsp: Array, k: String) -> void: # wsp: [z, x przy kadłubie, y przy kadłubie]
	for s in [1, -1]:
		rura([Vector3(s * x, DOL + .3, z0 + .34), Vector3(s * x, DOL + .13, z0 + .2), Vector3(s * x, DOL + .055, z0), Vector3(s * x, DOL + .05, z1)], .05, k)
		for q in wsp: rura([Vector3(s * q[1], q[2], q[0]), Vector3(s * (x - .1), DOL + .24, q[0]), Vector3(s * x, DOL + .06, q[0])], .045, k); klocek(Vector3(s * x, DOL + .07, q[0]), Vector3(.13, .1, .2), k)
func glowica(o: Vector3, r: float, k: String) -> void: # kula kamery pod nosem
	kula(o, r, k, 14); pion([[r * 1.25, r * .75, k], [r * .5, r * .95, k]], o, 12); toczone([[r * 1.02, .001, "2f5f78"], [r * 1.02, r * .42, "2f5f78"], [r * .8, r * .5, CZERN]], o, 12); toczone([[r * .98, .001, "8c3a2a"], [r * .98, r * .17, "8c3a2a"], [r * .7, r * .2, CZERN]], o + Vector3(r * .5, r * .3, -.02), 8)
func karabin(o: Vector3, dl: float, r: float) -> void: # sześciolufowy
	for i in 6: var a := TAU * i / 6; pret(o + Vector3(cos(a) * r, sin(a) * r, 0), o + Vector3(cos(a) * r, sin(a) * r, dl), r * .36, "2b2f31", 5)
	for z in [.45, .92]: toczone([[.05, r * .9, STALOWY], [.04, r * 1.5, STALOWY], [-.04, r * 1.5, STALOWY], [-.05, r * .9, STALOWY]], o + Vector3(0, 0, dl * z), 10)
	toczone([[.06, r * .9, "33383a"], [0, r * 1.7, "33383a"], [-.3, r * 1.7, "33383a"], [-.34, .001, "33383a"]], o, 10)
func antena(p: Vector3, h: float, k: String) -> void: tf = Transform3D(Basis.IDENTITY, p); plat([[Vector3(0, -.03, .09), .18, .03, Vector3.RIGHT], [Vector3(0, h, .0), .08, .015, Vector3.RIGHT]], func(_i, _j, _g): return k, 1.0); tf = Transform3D.IDENTITY

# ---------- Little Bird: jajowata kabina, płozy, ławki z uzbrojeniem, stateczniki na szczycie ogona ----------
func light() -> void:
	const A := "62633f"; const B := "4b4c30"; const C := "7b7c58"; const G := "173d49"; const GL := "2f6474"
	var T := [[2.16, -.17, .05, .05, .05, 2], [2.08, -.16, .28, .26, .26, 2], [1.86, -.1, .54, .52, .48, 2], [1.4, .02, .79, .81, .7, 2.1], [.8, .1, .93, .95, .84, 2.2], [.1, .14, .96, .99, .88, 2.2], [-.5, .17, .9, .95, .84, 2.2], [-1.0, .23, .73, .8, .66, 2.1], [-1.45, .34, .47, .56, .42, 2], [-1.95, .43, .25, .29, .24, 2], [-3.4, .51, .17, .19, .17, 2], [-4.8, .57, .12, .14, .12, 2], [-4.98, .57, .06, .07, .06, 2]]
	bryla(T, func(z, st): return "3a3b27" if z < -4.72 else B if st < -38 else A)
	# przednia bańka: dwie szyby górne, dwie dolne, słupek środkowy
	szyba(T, 2.02, 1.02, 8, 56, G, GL); szyba(T, 1.98, .92, 61, 86, G, GL); szyba(T, 2.02, 1.32, -42, 2, G, GL); szyba(T, .84, .2, 62, 84, "1b3138", "35606d") # okna dachowe
	for q in [[.86, -.02], [-.14, -.86]]: # drzwi z oknami i klamką
		naklejka(T, q[0], q[1], -40, 50, C, .008); naklejka(T, q[0] - .04, q[1] + .04, -38, 48, A, .012); szyba(T, q[0] - .1, q[1] + .1, -2, 42, G, GL); naklejka(T, q[1] + .2, q[1] + .1, -12, -8, CZERN, .025)
	naklejka(T, -1.05, -1.4, -10, 24, C, .012); naklejka(T, -2.5, -2.66, -90, 90, PIASEK, .006); naklejka(T, -4.2, -4.3, -90, 90, B, .006)
	# garb silnika z wlotem i dwiema rurami wydechu
	var S := [[.52, 1.0, .04, .04, .04, 2], [.42, 1.0, .22, .2, .2, 2.4], [.1, 1.02, .36, .4, .3, 2.6], [-.5, 1.0, .4, .44, .34, 2.6], [-1.0, .92, .36, .4, .34, 2.4], [-1.5, .74, .22, .24, .24, 2.2], [-1.75, .66, .06, .07, .07, 2]]
	bryla(S, func(_z, st): return B if st < 60 else "55563a"); naklejka(S, .36, .1, 8, 48, CZERN, .012); for z in [-.35, -.5, -.65, -.8]: naklejka(S, z, z - .07, 10, 44, "2b2c1f", .012)
	for s in [1, -1]: tf = Transform3D(Basis(Vector3.UP, -s * .22), Vector3(s * .3, .32, -1.2)); toczone([[.1, .12, B], [-.1, .17, STALOWY], [-.42, .19, STALOWY], [-.44, .15, CZERN], [-.2, .13, CZERN], [-.2, .001, CZERN]], Vector3.ZERO, 14); tf = Transform3D.IDENTITY
	maszt(Vector3(0, 1.854, -.135), 1.4, .07, B)
	# ogon: płetwa górna i dolna, statecznik z tarczami na końcach
	pletwa([[.5, -4.05, .85, .07], [.75, -4.3, .68, .07], [1.4, -4.62, .56, .06], [2.08, -4.8, .5, .05]], A); pletwa([[.62, -4.25, .6, .06], [.1, -4.45, .5, .05], [-.42, -4.72, .3, .03]], B); pret(Vector3(0, -.38, -4.85), Vector3(0, -.62, -5.0), .025, CZERN)
	poziomy([[0, 2.08, -4.7, .6, .05], [1.02, 2.1, -4.74, .5, .04]], func(_i, j, _g): return A if j < 6 else B)
	for s in [1, -1]: pletwa([[1.78, -4.78, .4, .03], [2.1, -4.62, .66, .04], [2.42, -4.82, .42, .03]], B, s * 1.04)
	pret(Vector3(.02, .62, -4.66), Vector3(.3, .648, -4.64), .07, "3a3f41"); swiatla(1.06, 2.12, -4.6); kula(Vector3(0, 2.16, -5.1), .04, "ffffff", 6)
	# uzbrojenie na ławkach: karabiny bliżej kadłuba, rakiety na końcach
	plat([[Vector3(-1.86, -.37, .4), .34, .09, Vector3.UP], [Vector3(1.86, -.37, .4), .34, .09, Vector3.UP]], func(_i, _j, _g): return B, 1.0)
	for s in [1, -1]:
		klocek(Vector3(s * 1.17, -.45, .2), Vector3(.3, .26, .72), "343730"); klocek(Vector3(s * 1.0, -.2, .1), Vector3(.24, .22, .4), B); karabin(Vector3(s * 1.17, -.47, .72), .72, .055)
		klocek(Vector3(s * 1.64, -.42, .22), Vector3(.1, .16, .4), CZERN); zasobnik(Vector3(s * 1.64, -.62, .27), .2, 1.15, B, "e8402a")
	plozy(1.02, 1.62, -1.5, [[.86, .5, -.62], [-.62, .5, -.58]], "2a2c26"); glowica(Vector3(0, -.8, 1.5), .2, "2c2f2c")
	antena(Vector3(0, -.68, .2), -.24, CZERN); antena(Vector3(0, .72, -2.6), .26, B); for s in [1, -1]: pret(Vector3(s * .16, -.3, 2.0), Vector3(s * .16, -.33, 2.36), .02, CZERN, 5)
	pret(Vector3(.05, .93, 1.02), Vector3(.05, 1.12, 1.1), .025, CZERN); pret(Vector3(.05, -.62, 1.0), Vector3(.05, -.86, 1.12), .025, CZERN) # noże do lin
	zapisz("h_light"); piasta(.2, "55563a"); lopaty(6, 3.42, .21, .13, .07, PIASEK); zapisz("h_light_r"); smiglo(4, .75, .13, [0.0, PI * .4, PI, PI * 1.4]); zapisz("h_light_t")

# ---------- Black Hawk: szeroka kabina z otwartymi drzwiami, dwa silniki, wysięgniki, pochylone śmigło ogonowe ----------
func hawk() -> void:
	const A := "5f5a4e"; const B := "444138"; const C := "7a7466"; const G := "173b46"; const GL := "336674"
	var T := [[2.98, -.34, .05, .05, .05, 2], [2.92, -.34, .26, .2, .2, 2.2], [2.68, -.32, .52, .38, .36, 2.5], [2.36, -.22, .7, .56, .5, 2.8], [1.98, -.06, .8, .74, .7, 3.1], [1.62, .02, .86, .86, .8, 3.5], [1.2, .03, .88, .89, .84, 3.8], [-1.0, .03, .88, .89, .84, 3.8], [-1.5, .09, .8, .83, .76, 3.4], [-2.1, .22, .58, .64, .58, 2.8], [-2.7, .32, .36, .42, .4, 2.4], [-3.4, .36, .28, .32, .3, 2.2], [-4.6, .42, .19, .22, .2, 2.1], [-5.2, .46, .12, .14, .13, 2]]
	bryla(T, func(z, st): return "38352e" if st < -58 else B if st < -30 else A)
	# szyby czołowe z ramą, okna boczne kabiny, okienka w podłodze
	szyba(T, 2.5, 1.72, 46, 86, G, GL); szyba(T, 2.42, 1.98, 8, 41, G, GL); naklejka(T, 1.9, 1.24, -50, 42, C, .008); naklejka(T, 1.87, 1.27, -48, 40, A, .012); szyba(T, 1.82, 1.34, 3, 36, G, GL); szyba(T, 2.66, 2.3, -58, -14, G, GL)
	naklejka(T, 2.96, 2.72, -90, 90, B, .008)
	# otwarte drzwi ładowni: ciemne wnętrze, ławka, strzelec i odsunięte skrzydło drzwi z oknami
	naklejka(T, 1.12, -.12, -46, 40, "14130f", .01); naklejka(T, 1.16, -.16, 40, 43, C, .02); naklejka(T, 1.16, -.16, -49, -46, C, .02)
	naklejka(T, -.12, -1.3, -46, 42, C, .02); naklejka(T, -.16, -1.26, -44, 40, A, .03); for z in [-.24, -.76]: szyba(T, z, z - .4, 2, 32, G, GL)
	for s in [1, -1]:
		kula(Vector3(s * .82, .3, .52), .17, "6f7550"); klocek(Vector3(s * .76, .0, .5), Vector3(.24, .4, .34), "585d40"); klocek(Vector3(s * .86, .31, .64), Vector3(.12, .09, .1), CZERN); pret(Vector3(s * .84, .05, .56), Vector3(s * 1.05, -.04, .66), .05, "585d40", 6)
		pret(Vector3(s * .84, -.34, .72), Vector3(s * 1.07, -.16, .72), .035, STALOWY, 6); klocek(Vector3(s * 1.07, -.08, .62), Vector3(.13, .16, .36), "33362f"); klocek(Vector3(s * 1.0, -.2, .56), Vector3(.12, .2, .22), "5c5f45"); karabin(Vector3(s * 1.07, -.07, .82), .66, .045)
	# grzbiet i dwa silniki z wlotami i tłumikami wydechu
	var S := [[1.1, .92, .06, .06, .06, 2], [.95, .94, .28, .2, .2, 2.6], [.3, .98, .38, .5, .3, 3], [-.4, 1.0, .38, .54, .3, 3], [-1.2, .96, .34, .48, .3, 2.8], [-1.9, .84, .26, .28, .3, 2.4], [-2.5, .7, .1, .1, .1, 2]]
	bryla(S, func(_z, st): return A if st < 55 else B)
	var N := [[.86, 0, .2, .2, .2, 2.2], [.7, 0, .27, .25, .25, 2.4], [.1, 0, .3, .29, .28, 2.6], [-.7, 0, .3, .29, .28, 2.6], [-1.15, .0, .24, .24, .24, 2.3], [-1.35, .0, .2, .2, .2, 2]]
	for s in [1, -1]:
		var o := Vector3(s * .56, 1.13, 0); bryla(N, A, o); toczone([[.05, .16, C], [.04, .2, C], [-.05, .21, C]], o + Vector3(0, 0, .86), 14); toczone([[.03, .001, "6a7074"], [-.02, .1, CZERN], [-.02, .17, CZERN]], o + Vector3(0, 0, .88), 14)
		for z in [.3, .1, -.1]: naklejka(N, z, z - .1, -8, 22, "2c2a24", .012, o, [s]); naklejka(N, .5, .44, -90, 90, C, .008, o, [s])
		tf = Transform3D(Basis(Vector3.UP, -s * .3), o + Vector3(0, 0, -1.2)); toczone([[.1, .2, B], [-.1, .24, B], [-.52, .24, B], [-.62, .2, CZERN], [-.5, .16, CZERN], [-.5, .001, CZERN]], Vector3.ZERO, 14, Vector3(1, .92, 1)); tf = Transform3D.IDENTITY
	maszt(Vector3(0, 1.848, -.088), 1.46, .085, B)
	# ogon: skośna belka, statecznik poziomy, śmigło po prawej
	pletwa([[.38, -4.2, 1.1, .16], [.7, -4.55, .95, .15], [1.3, -4.95, .78, .13], [1.95, -5.3, .66, .1], [2.12, -5.42, .5, .08]], func(i, j, _g): return B if j > 6 or i == 3 else A); poziomy([[0, .3, -4.72, .86, .08], [.7, .3, -4.74, .82, .07], [1.36, .3, -4.86, .62, .05]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A)
	naklejka(T, -3.0, -3.16, -90, 90, PIASEK, .006); naklejka(T, -3.24, -3.3, -90, 90, PIASEK, .006); pret(Vector3(.02, 1.76, -5.5), Vector3(.26, 1.778, -5.5), .085, "3a3f41"); rura([Vector3(0, .62, -2.6), Vector3(0, .62, -4.4)], .06, B)
	# wysięgniki: zasobnik rakiet i zbiornik paliwa
	for s in [1, -1]:
		plat([[Vector3(s * .72, .78, -.18), .62, .13, Vector3.UP], [Vector3(s * 2.24, .52, -.22), .5, .09, Vector3.UP]], func(_i, j, _g): return C if j < 2 else A, 1.0); pret(Vector3(s * .84, .1, -.44), Vector3(s * 1.42, .62, -.44), .045, B, 6); pret(Vector3(s * .84, .1, -.62), Vector3(s * 1.42, .62, -.62), .035, B, 6)
		klocek(Vector3(s * 1.5, .52, -.45), Vector3(.08, .24, .5), CZERN); zasobnik(Vector3(s * 1.5, .27, -.34), .22, 1.25, B, "e8402a")
		klocek(Vector3(s * 2.1, .44, -.45), Vector3(.07, .24, .5), CZERN); toczone([[.78, .001, A], [.72, .08, A], [.52, .18, A], [.25, .225, A], [.2, .225, C], [.16, .225, A], [-.5, .225, A], [-.85, .13, A], [-1.0, .02, A]], Vector3(s * 2.1, .16, -.4), 16); klocek(Vector3(s * 2.1, .16, -1.22), Vector3(.5, .02, .2), B); klocek(Vector3(s * 2.1, .16, -1.22), Vector3(.02, .5, .2), B)
	swiatla(2.27, .53, -.4); kula(Vector3(0, 2.16, -5.7), .045, "ffffff", 6); kula(Vector3(0, 1.38, -1.5), .06, CZER, 8)
	# podwozie
	for s in [1, -1]: pret(Vector3(s * .72, -.55, 1.3), Vector3(s * .98, -.86, 1.06), .07, STALOWY); pret(Vector3(s * .8, -.2, .98), Vector3(s * .98, -.84, 1.06), .05, "b9bfc3"); kolo(Vector3(s * 1.05, DOL + .22, 1.05), .22, .17)
	pret(Vector3(0, .2, -4.0), Vector3(0, -.86, -4.12), .055, STALOWY); pret(Vector3(0, .1, -3.7), Vector3(0, -.6, -4.05), .035, STALOWY); kolo(Vector3(.09, DOL + .16, -4.15), .16, .1); kolo(Vector3(-.09, DOL + .16, -4.15), .16, .1); pret(Vector3(-.12, -.96, -4.15), Vector3(.12, -.96, -4.15), .03, STALOWY)
	glowica(Vector3(0, -.8, 2.35), .16, "2c2f2c"); klocek(Vector3(.62, 1.5, -.1), Vector3(.12, .12, .3), B); pret(Vector3(.3, 1.5, .1), Vector3(1.05, 1.36, .35), .05, B); pion([[.06, .09, CZERN], [-.1, .09, CZERN]], Vector3(1.05, 1.3, .35), 10) # wciągarka ratownicza
	antena(Vector3(0, .8, -2.0), .3, B); antena(Vector3(0, -.76, -.4), -.2, CZERN); rura([Vector3(.42, -.52, 1.3), Vector3(.42, -.6, 3.2)], .035, C) # sonda do tankowania
	pret(Vector3(0, .84, 1.55), Vector3(0, 1.12, 1.68), .025, CZERN)
	zapisz("h_hawk"); piasta(.26, B); lopaty(4, 4.36, .33, .2, .16, PIASEK, .5); zapisz("h_hawk_r"); smiglo(4, .9, .16); zapisz("h_hawk_t")

# ---------- Cobra: wąski kadłub, długa kabina na dwie osoby, skrzydełka, płozy ----------
func cobra_kadlub() -> void:
	const A := "6d7248"; const B := "515635"; const C := "868b60"; const G := "173a45"; const GL := "33656f"
	var T := [[3.02, -.02, .05, .05, .05, 2], [2.94, -.02, .2, .17, .18, 2.2], [2.6, .0, .37, .3, .36, 2.5], [1.9, .03, .5, .46, .5, 2.8], [1.1, .05, .57, .58, .57, 3], [.2, .07, .61, .7, .6, 3], [-.8, .11, .61, .74, .58, 3], [-1.45, .2, .51, .62, .48, 2.8], [-1.95, .32, .39, .44, .38, 2.4], [-2.6, .4, .3, .33, .31, 2.2], [-3.8, .52, .21, .23, .21, 2], [-5.0, .64, .14, .15, .14, 2], [-5.2, .66, .06, .06, .06, 2]]
	bryla(T, func(_z, st): return B if st < -34 else A)
	naklejka(T, 1.7, .95, -30, 14, C, .008); naklejka(T, 1.66, .99, -28, 12, A, .013); naklejka(T, .3, -.5, -28, 6, C, .008); naklejka(T, .26, -.46, -26, 4, A, .013); naklejka(T, -1.0, -1.5, -10, 20, C, .01); naklejka(T, -2.3, -2.44, -90, 90, PIASEK, .006); naklejka(T, -4.4, -4.52, -90, 90, B, .006)
	# kabina w dwóch stopniach: strzelec niżej z przodu, pilot wyżej z tyłu
	var K := [[2.42, .38, .05, .04, .05, 2], [2.3, .4, .22, .12, .2, 2.4], [2.0, .46, .36, .34, .3, 2.8], [1.6, .5, .42, .54, .4, 3], [1.22, .52, .44, .62, .4, 3], [.9, .54, .46, .78, .4, 3], [.55, .56, .47, .93, .4, 3], [.0, .58, .46, .96, .4, 3], [-.4, .58, .43, .88, .4, 2.8], [-.7, .56, .3, .66, .3, 2.4]]
	bryla(K, C); for q in [[2.2, 1.72], [1.64, 1.12], [1.0, .5], [.42, -.16]]: szyba(K, q[0], q[1], -4 if q[0] < 2.1 else 10, 46, G, GL); naklejka(K, q[0], q[1], 51, 86, "1f4957", .022); naklejka(K, q[0] - .06, lerpf(q[0], q[1], .6), 56, 68, GL, .032)
	# silnik: wloty po bokach, żaluzje, jedna dysza z tyłu
	var S := [[-.25, .9, .2, .3, .2, 2.4], [-.45, .92, .44, .6, .3, 2.8], [-.9, .92, .48, .66, .32, 2.8], [-1.4, .86, .42, .54, .32, 2.6], [-1.9, .78, .3, .34, .28, 2.3], [-2.15, .76, .26, .27, .26, 2]]
	bryla(S, func(_z, st): return B if st < 58 else "474b2f"); for z in [-.95, -1.1, -1.25, -1.4]: naklejka(S, z, z - .08, 8, 40, "26281b", .012)
	var N := [[.12, .0, .1, .13, .13, 2.2], [-.1, .0, .15, .2, .2, 2.5], [-.7, .0, .15, .2, .2, 2.5], [-1.15, .0, .05, .08, .08, 2]]
	for s in [1, -1]: bryla(N, A, Vector3(s * .56, .86, 0)); toczone([[.02, .001, CZERN], [.02, .11, CZERN], [-.04, .13, C]], Vector3(s * .56, .86, .12), 12, Vector3(.8, 1, 1))
	toczone([[.1, .25, B], [-.05, .27, STALOWY], [-.4, .24, STALOWY], [-.42, .19, CZERN], [-.2, .18, CZERN], [-.2, .001, CZERN]], Vector3(0, .8, -2.1), 16); maszt(Vector3(0, 2.322, -.392), 1.66, .085, B)
	# ogon
	pletwa([[.55, -4.35, .95, .1], [1.0, -4.72, .72, .1], [1.7, -5.18, .58, .08], [2.42, -5.62, .46, .05], [2.52, -5.72, .34, .03]], func(i, j, _g): return B if j > 6 or i == 3 else A); pletwa([[.6, -4.5, .6, .06], [.2, -4.8, .42, .05], [-.05, -5.0, .24, .03]], B); poziomy([[.1, .52, -3.5, .55, .06], [1.3, .54, -3.62, .42, .04]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A)
	pret(Vector3(.03, 1.96, -5.55), Vector3(.27, 1.977, -5.568), .08, "3a3f41"); kula(Vector3(0, 2.52, -5.95), .04, "ffffff", 6); rura([Vector3(0, .78, -2.4), Vector3(0, .78, -4.7)], .045, B)
	# skrzydełka: lekkie rakiety bliżej, ciężkie na końcach
	for s in [1, -1]:
		plat([[Vector3(s * .4, .2, .3), .82, .14, Vector3.UP], [Vector3(s * 2.12, .14, .08), .56, .08, Vector3.UP]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A, 1.0)
		klocek(Vector3(s * 1.22, .02, -.12), Vector3(.08, .2, .5), CZERN); zasobnik(Vector3(s * 1.22, -.22, -.02), .22, 1.3, C, "e8402a"); klocek(Vector3(s * 1.95, .0, -.12), Vector3(.07, .16, .4), CZERN); pocisk(Vector3(s * 1.95, -.17, -.05), .125, 1.5, "3a3f3a", "e8402a")
	swiatla(2.16, .15, -.15)
	plozy(.96, 1.85, -1.35, [[.95, .4, -.45], [-.75, .4, -.42]], "2a2c24"); glowica(Vector3(0, -.12, 2.98), .19, "2f332e"); pion([[.12, .3, B], [-.1, .26, B], [-.14, .2, CZERN]], Vector3(0, -.46, 2.175), 14)
	antena(Vector3(0, .66, -2.9), .26, B); antena(Vector3(0, -.46, -.2), -.2, CZERN); rura([Vector3(.28, .28, 2.72), Vector3(.28, .3, 3.12)], .018, CZERN, 5); pret(Vector3(0, 1.48, .2), Vector3(0, 1.7, .3), .025, CZERN)
func cobra() -> void:
	cobra_kadlub(); zapisz("h_cobra")
	piasta(.17, "515635"); klocek(Vector3(0, .0, 0), Vector3(1.3, .12, .22), "474b2f"); lopaty(2, 4.28, .46, .4, .06, PIASEK, .66); zapisz("h_cobra_r"); smiglo(2, .88, .22); zapisz("h_cobra_t")
	kula(Vector3(0, .0, 0), .19, "474b2f"); klocek(Vector3(0, -.03, .16), Vector3(.2, .18, .24), "2b2f31"); karabin(Vector3(0, -.03, .3), 1.0, .06); zapisz("h_cobra_g")

# ---------- Apache: szeroki, płaskie szyby, gondole silników po bokach, radar nad wirnikiem, koła ----------
func ah64() -> void:
	const A := "6f6048"; const B := "574b33"; const C := "887860"; const G := "1d3f50"; const GL := "3f7389"
	var T := [[3.16, -.16, .16, .13, .13, 2.4], [3.08, -.16, .26, .2, .22, 2.6], [2.75, -.1, .5, .4, .42, 3], [2.0, -.04, .66, .54, .56, 3.4], [1.3, .0, .76, .62, .64, 3.6], [.2, .05, .82, .72, .7, 3.6], [-.8, .1, .8, .74, .68, 3.4], [-1.5, .18, .66, .64, .56, 3], [-2.1, .27, .48, .46, .4, 2.6], [-2.8, .33, .36, .34, .3, 2.3], [-4.2, .42, .24, .24, .22, 2.1], [-5.6, .5, .16, .17, .16, 2], [-5.95, .52, .08, .08, .08, 2]]
	bryla(T, func(_z, st): return B if st < -40 else A)
	# boczne komory awioniki z klapami
	var E := [[2.35, .0, .1, .12, .12, 2.4], [2.05, .0, .24, .24, .25, 3.2], [.7, .0, .26, .27, .28, 3.4], [.1, .0, .2, .24, .24, 3], [-.4, .0, .06, .08, .08, 2]]
	for s in [1, -1]:
		var o := Vector3(s * .66, -.27, 0); bryla(E, A, o); for z in [1.9, 1.4, .9]: naklejka(E, z, z - .42, -20, 34, C, .008, o, [s]); naklejka(E, z - .03, z - .39, -17, 31, A, .013, o, [s])
	# kabina z płaskich szyb, w dwóch stopniach
	var K := [[2.62, .3, .3, .06, .1, 3], [2.4, .32, .42, .24, .2, 3.6], [2.0, .4, .5, .58, .3, 4.4], [1.5, .44, .54, .72, .3, 4.6], [1.3, .46, .55, .78, .3, 4.6], [.95, .5, .57, 1.06, .3, 4.6], [.65, .52, .57, 1.14, .3, 4.6], [.0, .54, .55, 1.12, .3, 4.4], [-.35, .54, .48, .9, .3, 3.6], [-.5, .54, .3, .7, .3, 3]]
	bryla(K, C); for q in [[2.52, 2.02], [1.94, 1.42], [1.24, .74], [.66, .0]]: szyba(K, q[0], q[1], 0, 42, G, GL); naklejka(K, q[0], q[1], 52, 86, "275064", .022); naklejka(K, q[0] - .05, lerpf(q[0], q[1], .55), 58, 70, GL, .032)
	# grzbiet i silniki
	var S := [[.0, .9, .2, .3, .2, 2.6], [-.25, .94, .44, .62, .3, 3], [-.9, .94, .46, .66, .3, 3], [-1.6, .86, .36, .44, .3, 2.6], [-2.3, .7, .14, .16, .14, 2.2]]
	bryla(S, func(_z, st): return A if st < 50 else B)
	var N := [[.42, .0, .26, .25, .25, 2.2], [.25, .0, .34, .33, .33, 2.5], [-.3, .0, .39, .39, .38, 2.8], [-1.1, .0, .38, .38, .37, 2.8], [-1.55, .02, .3, .3, .3, 2.4], [-1.7, .02, .26, .26, .26, 2.2]]
	for s in [1, -1]:
		var o := Vector3(s * 1.0, .86, 0); bryla(N, A, o); toczone([[.06, .2, C], [.05, .26, C], [-.06, .28, C]], o + Vector3(0, 0, .42), 16); toczone([[.1, .001, "8a9094"], [.0, .1, "8a9094"], [.02, .12, CZERN], [.0, .22, CZERN]], o + Vector3(0, 0, .43), 14)
		naklejka(N, -.2, -.95, -26, 26, C, .008, o, [s]); naklejka(N, -.24, -.91, -23, 23, A, .013, o, [s]); for z in [-1.05, -1.18, -1.31]: naklejka(N, z, z - .07, -20, 24, "2b251b", .012, o, [s])
		tf = Transform3D(Basis(Vector3.UP, -s * .2), o + Vector3(0, .02, -1.66)); toczone([[.05, .25, B], [-.12, .27, B], [-.46, .22, B], [-.5, .17, CZERN], [-.3, .15, CZERN], [-.3, .001, CZERN]], Vector3.ZERO, 14, Vector3(1.05, .85, 1)); tf = Transform3D.IDENTITY; klocek(Vector3(s * .62, .82, -.6), Vector3(.4, .5, 1.3), A)
	# maszt z radarem ponad wirnikiem
	maszt(Vector3(0, 2.19, -.423), 1.6, .1, B); pion([[2.9, .001, C], [2.88, .24, C], [2.8, .4, C], [2.7, .46, "9a8a70"], [2.6, .44, C], [2.5, .3, B], [2.44, .12, B], [2.2, .09, STALOWY]], Vector3(0, 0, -.423), 22)
	# ogon: statecznik pionowy, płyta pozioma, kółko
	pletwa([[.45, -4.85, 1.25, .13], [.9, -5.25, .98, .13], [1.6, -5.7, .72, .1], [2.24, -6.05, .55, .07], [2.32, -6.12, .42, .05]], func(i, j, _g): return B if j > 6 or i == 3 else A); poziomy([[0, .5, -5.55, .6, .07], [.8, .5, -5.56, .58, .06], [1.55, .5, -5.62, .46, .04]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A)
	pret(Vector3(.03, 1.64, -6.0), Vector3(.2, 1.645, -6.016), .09, "3a3f41"); kula(Vector3(0, 2.36, -6.35), .045, "ffffff", 6); naklejka(T, -3.2, -3.34, -90, 90, PIASEK, .006); naklejka(T, -4.6, -5.3, -20, 40, C, .01)
	# skrzydła: zasobniki rakiet i ciężkie rakiety po cztery na belce
	for s in [1, -1]:
		plat([[Vector3(s * .6, .1, .62), 1.05, .17, Vector3.UP], [Vector3(s * 2.66, .06, .42), .82, .1, Vector3.UP]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A, 1.0)
		klocek(Vector3(s * 1.5, -.08, .1), Vector3(.1, .22, .7), CZERN); zasobnik(Vector3(s * 1.5, -.36, .16), .25, 1.45, B, "e8402a")
		klocek(Vector3(s * 2.3, -.08, .1), Vector3(.1, .24, .6), CZERN); klocek(Vector3(s * 2.3, -.3, .1), Vector3(.52, .05, .9), "33362f"); klocek(Vector3(s * 2.3, -.34, .1), Vector3(.05, .3, .9), "33362f")
		for a in [-.19, .19]: for b in [-.18, -.5]: pocisk(Vector3(s * 2.3 + a, b, .14), .095, 1.35, "33372f", "e9b44a")
	swiatla(2.7, .07, .1)
	# wieżyczka czujników na nosie: kula nocna u góry, dzienna pod nią
	toczone([[.22, .001, "2c2822"], [.18, .13, "2c2822"], [-.06, .15, "2c2822"], [-.1, .001, "2c2822"]], Vector3(0, .14, 3.12), 14); toczone([[.01, .001, "39708c"], [.0, .08, "39708c"]], Vector3(0, .14, 3.35), 10); pion([[.17, .16, "332e27"], [.13, .24, "332e27"], [-.13, .24, "332e27"], [-.2, .15, "332e27"], [-.2, .001, "332e27"]], Vector3(0, -.22, 3.16), 16)
	for s in [1, -1]: klocek(Vector3(s * .13, -.2, 3.38), Vector3(.15, .2, .06), "39708c" if s > 0 else "8c4a30")
	for s in [1, -1]: pret(Vector3(s * .62, -.4, 1.5), Vector3(s * .98, -.84, .92), .085, B); pret(Vector3(s * .78, -.2, .9), Vector3(s * .98, -.84, .92), .05, "b9bfc3"); kolo(Vector3(s * 1.06, DOL + .25, .9), .25, .18)
	pret(Vector3(0, .36, -5.4), Vector3(0, -.84, -5.72), .06, B); pret(Vector3(0, .4, -5.75), Vector3(0, -.5, -5.62), .035, STALOWY); kolo(Vector3(0, DOL + .17, -5.75), .17, .13)
	antena(Vector3(0, .7, -2.7), .3, B); antena(Vector3(0, -.58, -.6), -.2, CZERN); rura([Vector3(.3, 1.1, 1.62), Vector3(.3, 1.35, 1.7)], .025, CZERN, 5); pret(Vector3(0, 1.62, .4), Vector3(0, 1.86, .5), .03, CZERN)
	zapisz("h_ah64"); piasta(.27, B); lopaty(4, 4.28, .36, .22, .2, PIASEK, .52); zapisz("h_ah64_r"); smiglo(4, .86, .15, [0.0, PI * .36, PI, PI * 1.36]); zapisz("h_ah64_t")
	pion([[.08, .2, "2c2822"], [-.06, .2, "2c2822"], [-.1, .12, "2c2822"]], Vector3.ZERO, 12); klocek(Vector3(0, -.05, .1), Vector3(.24, .2, .6), "2b2f31"); klocek(Vector3(0, .06, -.05), Vector3(.16, .1, .5), "4a4e4e"); toczone([[1.62, .02, CZERN], [1.62, .075, "2b2f31"], [1.45, .075, "2b2f31"], [1.42, .045, STALOWY], [.7, .05, STALOWY], [.68, .08, "2b2f31"], [.3, .09, "2b2f31"]], Vector3(0, -.05, 0), 12); zapisz("h_ah64_g")

# ---------- Comanche: kanciasty, z ostrą krawędzią na burcie, śmigło w obudowie, zakryta piasta ----------
func rah() -> void:
	const A := "848b91"; const B := "5c636a"; const C := "a6adb2"; const G := "17404d"; const GL := "3c7787"; const CZR := "e23a2c"
	var T := [[3.3, .06, -.17, -.09, -.02], [3.16, .2, -.32, -.08, .06], [2.75, .45, -.53, -.05, .2], [1.85, .74, -.75, .0, .5], [.9, .9, -.83, .05, .8], [.0, .96, -.84, .09, 1.0], [-.9, .95, -.76, .13, 1.06], [-1.6, .82, -.6, .18, 1.0], [-2.3, .64, -.38, .25, .9], [-3.4, .46, -.06, .35, .78], [-4.4, .36, .18, .45, .76]]
	bryla(T, func(_z, st): return B if st < 0 else A, Vector3.ZERO, .3)
	naklejka(T, 3.2, -4.3, -3, 3, C, .012) # jaśniejsza krawędź burty
	naklejka(T, .75, -.55, -38, -8, C, .008); naklejka(T, .7, -.5, -36, -10, B, .014); naklejka(T, 2.1, 1.3, 8, 30, C, .008); naklejka(T, 2.06, 1.34, 10, 28, A, .014); naklejka(T, -1.2, -1.9, 8, 40, C, .008); naklejka(T, -1.24, -1.86, 10, 38, A, .014)
	for i in 5: naklejka(T, -2.5 - i * .32, -2.72 - i * .32, -34, -10, "25282b", .014) # szczeliny chłodzące wydech w belce ogonowej
	# kabina
	var K := [[2.5, .1, .1, .2, .24], [2.3, .3, .12, .3, .42], [1.85, .46, .2, .46, .92], [1.4, .54, .24, .6, 1.2], [1.05, .57, .28, .7, 1.36], [.5, .58, .3, .8, 1.5], [.0, .56, .3, .86, 1.52], [-.4, .5, .3, .86, 1.44], [-.6, .4, .3, .8, 1.3]]
	bryla(K, C, Vector3.ZERO, .3); for q in [[2.26, 1.74], [1.66, 1.12], [1.0, .46], [.36, -.26]]: szyba(K, q[0], q[1], 4, 44, G, GL); naklejka(K, q[0], q[1], 54, 86, "235161", .022)
	# grzbiet, wloty i zakryta piasta
	var S := [[-.1, .3, .8, 1.1, 1.3], [-.5, .54, .8, 1.15, 1.86], [-1.0, .56, .8, 1.15, 1.92], [-1.7, .48, .75, 1.05, 1.6], [-2.6, .3, .7, .85, 1.08], [-3.4, .1, .7, .74, .8]]
	bryla(S, func(_z, st): return A if st < 0 else B, Vector3.ZERO, .3)
	var N := [[.2, .14, .56, .76, .98], [-.1, .25, .5, .78, 1.12], [-.8, .27, .5, .8, 1.14], [-1.6, .16, .56, .78, 1.0], [-2.0, .04, .7, .78, .84]]
	for s in [1, -1]: bryla(N, C, Vector3(s * .74, 0, 0), .3); klocek(Vector3(s * .76, .78, .2), Vector3(.24, .34, .04), CZERN); klocek(Vector3(s * .76, .98, .19), Vector3(.3, .04, .1), C)
	pion([[2.24, .14, STALOWY], [2.12, .2, "24282b"], [2.0, .42, "24282b"], [1.88, .58, "24282b"], [1.76, .62, "2f3438"], [1.66, .5, B]], Vector3(0, 0, -.54), 20)
	# śmigło ogonowe w obudowie: gruby pierścień z żebrami, nad nim skośny statecznik i płyta pozioma
	tf = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0, .648, -5.4)); toczone([[.17, .69, C], [.2, .74, A], [.17, .86, A], [.08, .95, B], [-.08, .95, B], [-.17, .86, A], [-.2, .74, A], [-.17, .69, C], [.17, .69, "2a2e31"]], Vector3.ZERO, 32); tf = Transform3D.IDENTITY
	plat([[Vector3(0, .5, -4.25), .5, .5, Vector3.RIGHT], [Vector3(0, .82, -4.25), .5, .42, Vector3.RIGHT]], func(_i, _j, _g): return A, 1.0)
	for i in 3: tf = Transform3D(Basis(Vector3.RIGHT, i * PI / 3 + .3), Vector3(-.12, .648, -5.4)); klocek(Vector3.ZERO, Vector3(.05, 1.4, .07), B)
	tf = Transform3D.IDENTITY; toczone([[.12, .001, B], [.1, .13, B], [-.06, .15, B]], Vector3(-.1, .648, -5.4), 12, Vector3.ONE, Basis(Vector3.UP, -PI / 2))
	pletwa([[1.4, -5.15, 1.05, .12], [1.8, -5.5, .85, .1], [2.24, -5.88, .66, .08]], func(_i, j, _g): return A if j < 6 else B); poziomy([[0, 2.27, -5.8, .84, .08], [1.25, 2.29, -6.02, .5, .04]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A); pletwa([[-.1, -5.0, .7, .08], [-.45, -5.3, .3, .05]], B)
	# skrzydełka z rakietami
	for s in [1, -1]:
		plat([[Vector3(s * .7, -.14, .55), .95, .13, Vector3.UP], [Vector3(s * 1.52, -.17, .3), .62, .07, Vector3.UP]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A, 1.0); klocek(Vector3(s * 1.2, -.26, .0), Vector3(.5, .05, .7), CZERN)
		pocisk(Vector3(s * 1.05, -.4, .1), .105, 1.4, "33383c", CZR); pocisk(Vector3(s * 1.36, -.4, .1), .105, 1.4, "33383c", CZR)
	swiatla(1.55, -.16, -.05); kula(Vector3(0, 2.34, -6.3), .045, "ffffff", 6)
	# czujniki na nosie, podwozie, działko
	klocek(Vector3(0, .1, 3.0), Vector3(.34, .2, .34), "25292c"); for s in [1, -1]: klocek(Vector3(s * .09, .11, 3.18), Vector3(.12, .12, .03), "39708c" if s > 0 else "8c4a30")
	for s in [1, -1]: klocek(Vector3(s * .62, -.78, .8), Vector3(.05, .3, .7), B, Basis(Vector3.BACK, s * .3)); pret(Vector3(s * .5, -.7, .85), Vector3(s * .8, -.92, .8), .07, STALOWY); kolo(Vector3(s * .9, DOL + .21, .8), .21, .15)
	pret(Vector3(0, .0, -3.5), Vector3(0, -.9, -3.75), .055, STALOWY); kolo(Vector3(0, DOL + .16, -3.78), .16, .12); pion([[.12, .24, B], [-.08, .22, B], [-.12, .16, CZERN]], Vector3(0, -.62, 2.52), 14)
	antena(Vector3(0, .9, -2.9), .22, B); antena(Vector3(0, -.8, -.4), -.16, CZERN)
	zapisz("h_rah"); pion([[.14, .001, "24282b"], [.12, .2, "24282b"], [.02, .34, "24282b"], [-.08, .36, "24282b"], [-.12, .2, "24282b"]], Vector3.ZERO, 20); lopaty(5, 4.05, .32, .12, .26, C, .4); zapisz("h_rah_r"); smiglo(8, .67, .14); zapisz("h_rah_t")
	pion([[.08, .19, "25292c"], [-.08, .19, "25292c"], [-.13, .1, "25292c"]], Vector3.ZERO, 12); klocek(Vector3(0, -.03, .16), Vector3(.24, .19, .5), "2b2f31"); for s in [1, -1]: karabin(Vector3(s * .06, -.03, .45), .95, .035)
	klocek(Vector3(0, -.03, 1.1), Vector3(.24, .1, .1), CZR); zapisz("h_rah_g")
func _init() -> void:
	if glowny and get_script().resource_path.ends_with("smiglowce.gd"): light(); hawk(); cobra(); ah64(); rah(); quit()
