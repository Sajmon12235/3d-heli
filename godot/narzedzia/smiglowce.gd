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
	const A := "62633f"; const B := "4b4c30"; const C := "7b7c58"
	var T := [[2.16, -.17, .05, .05, .05, 2], [2.08, -.16, .28, .26, .26, 2], [1.86, -.1, .54, .52, .48, 2], [1.4, .02, .79, .81, .7, 2.1], [.8, .1, .93, .95, .84, 2.2], [.1, .14, .96, .99, .88, 2.2], [-.5, .17, .9, .95, .84, 2.2], [-1.0, .23, .73, .8, .66, 2.1], [-1.45, .34, .47, .56, .42, 2], [-1.95, .43, .25, .29, .24, 2], [-3.4, .51, .17, .19, .17, 2], [-4.8, .57, .12, .14, .12, 2], [-4.98, .57, .06, .07, .06, 2]]
	bryla(T, func(z, st): return "3a3b27" if z < -4.72 else B if st < -38 else A)
	# przednia bańka: po jednej dużej szybie z każdej strony słupka
	szyba(T, 2.02, .98, func(u): return lerpf(-34, 2, u), 86.5)
	for q in [[.86, -.02], [-.14, -.86]]: # drzwi z oknami i klamką
		naklejka(T, q[0], q[1], -40, 50, C, .008); naklejka(T, q[0] - .04, q[1] + .04, -38, 48, A, .012); if q[0] > 0: szyba(T, q[0] - .1, q[1] + .1, -2, 42)
		naklejka(T, q[1] + .24, q[1] + .12, -14, -10, CZERN, .025)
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
	const A := "5f5a4e"; const B := "444138"; const C := "7a7466"
	var T := [[2.98, -.34, .05, .05, .05, 2], [2.92, -.34, .26, .2, .2, 2.2], [2.68, -.32, .52, .38, .36, 2.5], [2.36, -.22, .7, .56, .5, 2.8], [1.98, -.06, .8, .74, .7, 3.1], [1.62, .02, .86, .86, .8, 3.5], [1.2, .03, .88, .89, .84, 3.8], [-1.0, .03, .88, .89, .84, 3.8], [-1.5, .09, .8, .83, .76, 3.4], [-2.1, .22, .58, .64, .58, 2.8], [-2.7, .32, .36, .42, .4, 2.4], [-3.4, .36, .28, .32, .3, 2.2], [-4.6, .42, .19, .22, .2, 2.1], [-5.2, .46, .12, .14, .13, 2]]
	bryla(T, func(z, st): return "38352e" if st < -58 else B if st < -30 else A)
	# szyby czołowe z ramą, okna boczne kabiny, okienka w podłodze
	szyba(T, 2.5, 1.74, func(u): return lerpf(24, 47, u), 86.5); naklejka(T, 1.9, 1.24, -50, 42, C, .008); naklejka(T, 1.87, 1.27, -48, 40, A, .012); szyba(T, 1.82, 1.34, 3, 36)
	naklejka(T, 2.96, 2.72, -90, 90, B, .008)
	# otwarte drzwi ładowni: ciemne wnętrze, ławka, strzelec i odsunięte skrzydło drzwi z oknami
	naklejka(T, 1.12, -.12, -46, 40, "14130f", .01); naklejka(T, 1.16, -.16, 40, 43, C, .02); naklejka(T, 1.16, -.16, -49, -46, C, .02)
	naklejka(T, -.12, -1.3, -46, 42, C, .02); naklejka(T, -.16, -1.26, -44, 40, A, .03); szyba(T, -.4, -1.0, 2, 32)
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

# ---------- Cobra: piaskowa AH-1F według zdjęcia: wąski, wysoki kadłub, płaskie szyby, czarny wydech, trzylufowe działko ----------
const PIA := "c4ab7c"; const PIA2 := "a89066"; const PIA3 := "d4be92"
const LITERY := {"S": [[1, 2], [0, 2], [0, 1], [1, 1], [1, 0], [0, 0]], "G": [[1, 2], [0, 2], [0, 0], [1, 0], [1, 1], [.5, 1]], "-": [[.1, 1], [.9, 1]], "T": [[0, 2], [1, 2], [.5, 2], [.5, 0]], "E": [[1, 2], [0, 2], [0, 1], [.8, 1], [0, 1], [0, 0], [1, 0]], "C": [[1, 2], [0, 2], [0, 0], [1, 0]], "H": [[0, 2], [0, 0], [0, 1], [1, 1], [1, 2], [1, 0]], "0": [[0, 0], [1, 0], [1, 2], [0, 2], [0, 0]], "7": [[0, 2], [1, 2], [.35, 0]]}
func napis_bok(T: Array, t: String, z: float, st: float, h: float, k: String) -> void: # napis na obu burtach, z to jego środek
	for s in [1, -1]: for i in t.length():
		var p: Array = LITERY[t[i]]; for j in p.size() - 1:
			var f := func(q: Array) -> Vector3: var zz: float = z - s * ((i * 1.5 + q[0]) - t.length() * .75 + .25) * h * .42; var a := pkt(T, zz, st, .012); return Vector3(s * a.x, a.y + (q[1] - 1) * h / 2, zz)
			var a: Vector3 = f.call(p[j]); var b: Vector3 = f.call(p[j + 1]); var u := (b - a).normalized() * h * .07; var n := Vector3(0, -u.z, u.y); a -= u; b += u; sciana([a - n, a + n, b + n, b - n], k, Vector3(s, 0, 0))
func cobra_kadlub() -> void:
	const A := PIA; const B := PIA2; const C := PIA3; const SZEW := "97805a"
	var T := [[3.0, .16, .2, .17, .2, 3], [2.93, .14, .31, .27, .32, 3], [2.55, .06, .41, .46, .5, 3.4], [1.9, .02, .48, .6, .6, 3.8], [.9, .02, .52, .68, .66, 4], [-.3, .06, .54, .76, .7, 4], [-1.0, .1, .51, .72, .68, 3.6], [-1.6, .16, .44, .56, .58, 3], [-2.2, .24, .34, .4, .45, 2.6], [-2.9, .32, .26, .3, .33, 2.3], [-4.4, .47, .18, .21, .2, 2.1], [-5.3, .58, .13, .15, .14, 2], [-5.5, .6, .05, .06, .06, 2]]
	bryla(T, func(_z, st): return B if st < -52 else A)
	for q in [[1.55, .75, -30, 12], [.6, -.25, -34, 10], [2.35, 1.7, -30, 4]]: naklejka(T, q[0], q[1], q[2], q[3], SZEW, .006); naklejka(T, q[0] - .025, q[1] + .025, q[2] + 1.5, q[3] - 1.5, A, .011)
	naklejka(T, -.45, -.95, -12, 14, SZEW, .006); naklejka(T, -.475, -.925, -10.5, 12.5, C, .011); for z in [-2.6, -4.0]: naklejka(T, z, z - .03, -90, 90, SZEW, .006)
	# wał napędu śmigła wzdłuż grzbietu belki
	rura([Vector3(0, .62, -2.3), Vector3(0, .69, -4.8)], .06, A); napis_bok(T, "SG-TECH", -3.12, 0, .19, "2a2721")
	# kabina z płaskich tafli: czołowa, strzelca, pilota i jedna dachowa
	var y := .5; var S0 := Vector3(.3, y, 2.5); var S2 := Vector3(.49, y + .1, 1.02); var S3 := Vector3(.51, y + .14, .02); var S4 := Vector3(.46, y + .2, -.6); var T1 := Vector3(.29, 1.2, 1.78); var T2 := Vector3(.34, 1.36, .96); var T3 := Vector3(.35, 1.46, .02); var T4 := Vector3(.33, 1.5, -.6); var L := Vector3(-1, 1, 1)
	tafla([S0, S0 * L, T1 * L, T1], Vector3(0, .6, 1), .045, A); tafla([T1, T1 * L, T2 * L, T2], Vector3.UP, .045, A); sciana([T2, T2 * L, T3 * L, T3], A, Vector3.UP); sciana([T3, T3 * L, T4 * L, T4], A, Vector3.UP); sciana([S0, S0 * L, S0 * L - Vector3(0, .3, -.1), S0 - Vector3(0, .3, -.1)], A, Vector3.BACK)
	for s in [1, -1]:
		var m := Vector3(s, 1, 1); var k := Vector3(s, .2, 0); tafla([S0 * m, S2 * m, T2 * m, T1 * m], k, .045, A); tafla([S2 * m, S3 * m, T3 * m, T2 * m], k, .045, A); sciana([S3 * m, S4 * m, T4 * m, T3 * m], A, k)
		for q in [[S0, S2], [S2, S3], [S3, S4]]: sciana([q[0] * m, q[1] * m, q[1] * m - Vector3(0, .35, 0), q[0] * m - Vector3(0, .35, 0)], A, Vector3(s, 0, 0))
		pret(S2 * m, T2 * m, .022, B, 5); pret(S0 * m, T1 * m, .022, B, 5)
	pret(T1, T1 * L, .022, B, 5)
	# wysoka obudowa przekładni przechodząca w silnik
	var P := [[-.05, 1.05, .28, .36, .3, 3], [-.2, 1.08, .36, .54, .4, 3.4], [-.6, 1.08, .4, .64, .5, 3.6], [-1.05, 1.02, .4, .62, .5, 3.4], [-1.45, .94, .38, .46, .5, 3], [-1.9, .88, .36, .4, .42, 2.5], [-2.3, .86, .33, .34, .36, 2.1]]
	bryla(P, A); naklejka(P, -.62, -.65, -40, 70, SZEW, .006); naklejka(P, -1.38, -1.41, -60, 90, SZEW, .006)
	for s in [1, -1]: # gondola silnika z pionowym wlotem i szewronem
		var N := [[-.82, .0, .12, .3, .3, 3], [-.9, .0, .19, .36, .36, 3.2], [-1.5, .0, .21, .37, .38, 3], [-2.0, .01, .17, .33, .33, 2.6], [-2.3, .02, .1, .26, .26, 2.2]]
		var o := Vector3(s * .28, .84, 0); bryla(N, A, o); naklejka(N, -.9, -1.1, -58, 58, "14130f", .012, o, [s]); naklejka(N, -.87, -.9, -62, 62, C, .02, o, [s]); naklejka(N, -1.1, -1.13, -62, 62, C, .02, o, [s])
		naklejka(N, -1.36, -1.56, func(u): return lerpf(-46, 34, u), func(u): return lerpf(-18, 58, u), "23211c", .012, o, [s]); naklejka(N, -1.56, -1.76, func(u): return lerpf(34, -46, u), func(u): return lerpf(58, -18, u), "23211c", .012, o, [s])
		for z in [-1.88, -1.97, -2.06]: naklejka(N, z, z - .05, -14, 34, "4a4130", .012, o, [s])
	# duży czarny wydech
	toczone([[.12, .3, B], [.0, .34, "2c2a27"], [-.1, .36, "211f1d"], [-.5, .36, "1b1a18"], [-.56, .33, "2c2a27"], [-.56, .27, "0d0c0b"], [-.2, .25, "0d0c0b"], [-.2, .001, "0d0c0b"]], Vector3(0, .88, -2.3), 20); for i in 6: var a := TAU * i / 6; pret(Vector3(cos(a) * .06, .88 + sin(a) * .06, -2.8), Vector3(cos(a) * .27, .88 + sin(a) * .27, -2.8), .02, "2c2a27", 4)
	maszt(Vector3(0, 2.322, -.392), 1.72, .085, A)
	for q in [[.0, .3, .12], [-.12, .22, .1]]: rura([Vector3(q[2], 1.48, q[0]), Vector3(q[2], 1.48 + q[1] * .7, q[0] + .1), Vector3(q[2], 1.48 + q[1], q[0] + .26)], .02, "2c2a27", 5) # przecinaki lin
	# ogon: szeroki, skośny statecznik, płyta pozioma, podpórka i długa antena
	pletwa([[.5, -4.42, .95, .1], [.8, -4.6, .86, .1], [1.5, -5.06, .78, .09], [2.2, -5.5, .7, .07], [2.36, -5.64, .54, .05]], func(_i, j, _g): return B if j > 6 else A); napis_bok([[-4, 1.2, .1, .1, .1, 2], [-7, 1.2, .1, .1, .1, 2]], "07", -5.28, 0, .26, "2a2721")
	poziomy([[.1, .46, -3.78, .58, .06], [1.25, .46, -3.88, .48, .04]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A); pret(Vector3(0, .45, -5.1), Vector3(0, .02, -5.72), .03, "3a372f"); pret(Vector3(.0, .7, -4.3), Vector3(.0, 2.5, -4.75), .012, "3a372f", 4)
	pret(Vector3(.03, 1.96, -5.55), Vector3(.27, 1.977, -5.568), .09, B); kula(Vector3(0, 2.38, -5.9), .04, CZER, 6)
	# skrzydełka: duży zasobnik lekkich rakiet przy kadłubie, wyrzutnia ciężkiej rakiety na końcu
	for s in [1, -1]:
		plat([[Vector3(s * .4, .14, .02), .95, .15, Vector3.UP], [Vector3(s * 1.75, .06, -.12), .66, .1, Vector3.UP]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A, 1.0)
		klocek(Vector3(s * 1.02, -.06, -.4), Vector3(.09, .22, .6), B); zasobnik(Vector3(s * 1.02, -.34, -.3), .25, 1.5, A, "e8402a")
		klocek(Vector3(s * 1.6, -.02, -.4), Vector3(.08, .16, .5), B); toczone([[.78, .1, "2c2a27"], [.78, .155, C], [.7, .17, C], [-.7, .17, C], [-.8, .1, "2c2a27"], [-.8, .001, "2c2a27"]], Vector3(s * 1.6, -.24, -.3), 14); toczone([[.92, .001, "e8402a"], [.84, .07, "e8402a"], [.7, .1, "e8402a"]], Vector3(s * 1.6, -.24, -.3), 10); toczone([[.35, .175, SZEW], [.31, .175, SZEW]], Vector3(s * 1.6, -.24, -.3), 14)
	swiatla(1.78, .06, -.3)
	# celownik w nosie, kołnierz działka, płozy
	klocek(Vector3(0, .24, 3.0), Vector3(.36, .3, .2), B); klocek(Vector3(.05, .24, 3.11), Vector3(.2, .2, .02), "20414f"); klocek(Vector3(-.1, .2, 3.11), Vector3(.07, .1, .02), "8c4a30"); pion([[.12, .33, "3a372f"], [-.06, .3, "2c2a27"], [-.12, .24, "2c2a27"]], Vector3(0, -.44, 2.175), 16)
	for s in [1, -1]:
		rura([Vector3(s * .92, DOL + .36, 2.02), Vector3(s * .92, DOL + .16, 1.86), Vector3(s * .92, DOL + .06, 1.6), Vector3(s * .92, DOL + .06, -1.5)], .055, B)
		for z in [1.0, -.8]: rura([Vector3(s * .3, -.6, z), Vector3(s * .62, -.68, z), Vector3(s * .82, -.84, z), Vector3(s * .92, DOL + .08, z)], .06, A); klocek(Vector3(s * .92, DOL + .08, z), Vector3(.14, .12, .24), A)
	kula(Vector3(.12, -.74, 1.25), .08, "e9e3cf", 8); pion([[.0, .04, B], [-.1, .06, B]], Vector3(.12, -.6, 1.25), 8); antena(Vector3(0, -.64, -.3), -.2, "3a372f"); swiatla(.55, .5, -.75)
func cobra_dzialko(o: Vector3) -> void: # trzylufowe
	pion([[.1, .2, "2c2a27"], [-.08, .22, "2c2a27"], [-.14, .14, "2c2a27"]], o, 14); klocek(o + Vector3(0, -.04, .16), Vector3(.24, .2, .4), "33302a"); klocek(o + Vector3(.13, .02, .05), Vector3(.12, .16, .34), "3f3b33")
	for i in 3: var a := TAU * i / 3 + .5; pret(o + Vector3(cos(a) * .05, -.04 + sin(a) * .05, .3), o + Vector3(cos(a) * .05, -.04 + sin(a) * .05, 1.42), .028, "4a4842", 6)
	for z in [.36, .8, 1.3]: toczone([[.03, .05, "26241f"], [.03, .092, "26241f"], [-.03, .092, "26241f"], [-.03, .05, "26241f"]], o + Vector3(0, -.04, z), 12)
func cobra() -> void:
	cobra_kadlub(); zapisz("h_cobra")
	piasta(.17, "3a372f"); klocek(Vector3(0, .0, 0), Vector3(1.3, .13, .24), "3a372f"); klocek(Vector3(0, .13, 0), Vector3(.14, .1, .9), "3a372f"); lopaty(2, 4.28, .54, .5, .04, PIASEK, .66); zapisz("h_cobra_r"); smiglo(2, .88, .24); zapisz("h_cobra_t"); cobra_dzialko(Vector3.ZERO); zapisz("h_cobra_g")

# ---------- Apache: AH-64D według zdjęcia: ciemna oliwka, płaskie szyby w dwóch stopniach, płaski radar nad wirnikiem, skrzynie po bokach ----------
func ah64() -> void:
	const A := "4b4a3a"; const B := "36352a"; const C := "5f5d48"; const SZEW := "313026"; const CZ := "22221e"; const MET := "4a4a44"
	var T := [[3.12, -.12, .2, .2, .22, 3], [3.0, -.12, .36, .3, .34, 3.4], [2.7, -.08, .5, .42, .48, 4], [1.9, -.03, .62, .5, .6, 4.4], [1.0, .0, .7, .54, .68, 4.6], [.0, .03, .74, .64, .72, 4.6], [-.8, .08, .74, .8, .7, 4.4], [-1.5, .18, .62, .72, .58, 3.6], [-2.1, .3, .46, .5, .44, 3], [-2.8, .36, .34, .36, .32, 2.6], [-4.2, .44, .25, .25, .23, 2.3], [-5.6, .52, .17, .18, .17, 2.1], [-5.95, .54, .08, .09, .09, 2]]
	bryla(T, func(_z, st): return B if st < -50 else A)
	for z in [-2.35, -3.3, -4.5]: naklejka(T, z, z - .03, -90, 90, SZEW, .006)
	naklejka(T, -2.5, -3.1, -14, 22, SZEW, .006); naklejka(T, -2.53, -3.07, -12, 20, A, .011); napis_bok(T, "SG-TECH", -3.92, 4, .19, "1c1c17"); rura([Vector3(0, .82, -2.3), Vector3(0, .74, -4.9)], .07, A)
	# długie skrzynie awioniki po bokach, od nosa po skrzydło
	var E := [[2.78, .02, .12, .14, .16, 4], [2.6, .0, .24, .25, .28, 5], [1.6, .0, .29, .29, .33, 6], [.1, .0, .29, .29, .33, 6], [-.55, .02, .24, .24, .28, 5], [-.85, .06, .06, .1, .1, 3]]
	for s in [1, -1]:
		var o := Vector3(s * .66, -.2, 0); bryla(E, func(_z, st): return B if st < -50 else C if st > 45 else A, o)
		for q in [[2.42, 1.78], [1.7, 1.0], [.92, .3]]: naklejka(E, q[0], q[1], -34, 34, SZEW, .006, o, [s]); naklejka(E, q[0] - .03, q[1] + .03, -31, 31, A, .012, o, [s])
		for i in 3: naklejka(E, .1 - i * .12, .03 - i * .12, -20, 20, CZ, .012, o, [s])
	# kabina z płaskich tafli: strzelec z przodu niżej, pilot za nim wyżej
	var S0 := Vector3(.34, .34, 2.66); var S2 := Vector3(.62, .46, 1.4); var S3 := Vector3(.64, .52, .3); var S4 := Vector3(.6, .6, -.3)
	var T1 := Vector3(.38, .98, 2.02); var T2 := Vector3(.44, 1.06, 1.4); var T3 := Vector3(.43, 1.5, .98); var T4 := Vector3(.44, 1.58, .3); var T5 := Vector3(.44, 1.58, -.3); var L := Vector3(-1, 1, 1)
	tafla([S0, S0 * L, T1 * L, T1], Vector3(0, .6, 1), .045, A); tafla([T1, T1 * L, T2 * L, T2], Vector3.UP, .045, A); tafla([T2, T2 * L, T3 * L, T3], Vector3(0, .6, 1), .05, A); sciana([T3, T3 * L, T4 * L, T4], A, Vector3.UP); sciana([T4, T4 * L, T5 * L, T5], A, Vector3.UP); sciana([S0, S0 * L, S0 * L - Vector3(0, .3, -.05), S0 - Vector3(0, .3, -.05)], A, Vector3.BACK)
	for s in [1, -1]:
		var m := Vector3(s, 1, 1); var k := Vector3(s, .2, 0); tafla([S0 * m, S2 * m, T2 * m, T1 * m], k, .05, A); tafla([S2 * m, S3 * m, T4 * m, T3 * m], k, .055, A); latka([[S2 * m, T3 * m, T2 * m, A]], k); sciana([S3 * m, S4 * m, T5 * m, T4 * m], A, k)
		for q in [[S0, S2], [S2, S3], [S3, S4]]: sciana([q[0] * m, q[1] * m, q[1] * m - Vector3(0, .3, 0), q[0] * m - Vector3(0, .3, 0)], A, Vector3(s, 0, 0))
		for q in [[S0, T1], [T1, T2], [T2, T3], [T3, T4], [S2, T2]]: pret(q[0] * m, q[1] * m, .024, B, 5)
	for q in [T1, T2, T3]: pret(q, q * L, .024, B, 5)
	pret(Vector3(0, .98, 2.02), Vector3(0, .36, 2.68), .014, B, 4)
	# kanciasta obudowa przekładni
	var P := [[-.15, 1.0, .4, .6, .4, 4], [-.3, 1.0, .5, .68, .45, 5], [-1.0, 1.0, .52, .68, .5, 5], [-1.5, .92, .44, .54, .46, 4], [-2.1, .78, .3, .3, .34, 3], [-2.6, .7, .1, .1, .12, 2]]
	bryla(P, func(_z, st): return A if st < 60 else B); naklejka(P, -.5, -.95, 4, 34, SZEW, .006); naklejka(P, -.53, -.92, 6, 32, C, .012); klocek(Vector3(0, 1.72, -1.05), Vector3(.34, .16, .5), B); for s in [1, -1]: klocek(Vector3(s * .3, 1.74, -.75), Vector3(.12, .24, .16), CZ)
	# silniki: okrągłe gondole z ciemnym wlotem i skrzynkowym wydechem
	var N := [[.34, .0, .27, .27, .27, 2], [.22, .0, .34, .34, .34, 2], [-.2, .0, .39, .39, .39, 2.1], [-1.1, .0, .39, .39, .39, 2.1], [-1.5, .0, .33, .33, .33, 2.2], [-1.7, .0, .28, .28, .28, 2.3]]
	for s in [1, -1]:
		var o := Vector3(s * .98, .88, 0); bryla(N, A, o); toczone([[.05, .19, C], [.05, .26, C], [-.05, .285, C]], o + Vector3(0, 0, .34), 18); toczone([[.06, .001, MET], [-.02, .1, MET], [.02, .11, "0f0f0d"], [.02, .2, "0f0f0d"]], o + Vector3(0, 0, .345), 16)
		for z in [-.05, -.9]: naklejka(N, z, z - .03, -90, 90, SZEW, .006, o)
		naklejka(N, -.2, -.8, -20, 30, SZEW, .006, o, [s]); naklejka(N, -.23, -.77, -18, 28, A, .012, o, [s]); klocek(Vector3(s * .62, .86, -.7), Vector3(.4, .5, 1.3), A)
		for i in 3: tf = Transform3D(Basis(Vector3.UP, -s * .42), o + Vector3(s * (.12 - i * .16), 0, -1.72 - i * .02)); klocek(Vector3(0, 0, -.08), Vector3(.15, .46, .5), B); klocek(Vector3(0, 0, -.34), Vector3(.1, .38, .02), "0f0f0d")
		tf = Transform3D.IDENTITY; toczone([[.5, .001, CZ], [.5, .09, MET], [.4, .1, B], [-1.5, .1, B], [-1.6, .06, CZ], [-1.6, .001, CZ]], Vector3(s * .98, .4, 0), 12) # rura wzdłuż burty
	# wysoki maszt z rozbudowaną głowicą i płaskim radarem
	maszt(Vector3(0, 2.19, -.423), 1.62, .12, B); pion([[2.98, .001, A], [2.97, .3, A], [2.93, .46, A], [2.86, .55, A], [2.77, .58, "444334"], [2.68, .55, B], [2.61, .46, B], [2.57, .3, B], [2.55, .15, MET], [2.5, .13, CZ], [2.44, .2, CZ], [2.4, .2, MET], [2.38, .12, MET], [2.2, .11, MET]], Vector3(0, 0, -.423), 28)
	# ogon: szeroki statecznik, długa antena, ruchoma płyta pozioma nisko
	pletwa([[.45, -4.72, 1.35, .15], [.9, -5.1, 1.1, .15], [1.6, -5.55, .88, .12], [2.24, -5.95, .7, .09], [2.34, -6.04, .55, .06]], func(i, j, _g): return SZEW if j == 6 else B if j > 6 or i == 3 else A); napis_bok([[-4, 1.15, .152, .1, .1, 2], [-7, 1.15, .152, .1, .1, 2]], "07", -5.72, 0, .26, "1c1c17"); poziomy([[0, .36, -5.35, .8, .08], [.8, .36, -5.36, .78, .07], [1.6, .36, -5.42, .62, .05]], func(_i, j, _g): return C if j < 2 else CZ if j == 6 else B)
	pret(Vector3(0, 2.3, -6.2), Vector3(0, 3.35, -6.25), .012, CZ, 4); kula(Vector3(0, 2.38, -6.35), .045, CZER, 6); pret(Vector3(.03, 1.64, -6.0), Vector3(.2, 1.645, -6.016), .1, CZ); rura([Vector3(.12, .72, -5.0), Vector3(.14, 1.2, -5.62), Vector3(.12, 1.62, -5.95)], .035, B, 6)
	# skrzydła: zasobniki lekkich rakiet i po cztery ciężkie rakiety na belce
	for s in [1, -1]:
		plat([[Vector3(s * .6, .1, .3), 1.05, .17, Vector3.UP], [Vector3(s * 2.62, .06, .12), .84, .11, Vector3.UP]], func(_i, j, _g): return C if j < 2 else B if j > 6 else A, 1.0); klocek(Vector3(s * 2.68, .06, -.3), Vector3(.12, .16, 1.0), B)
		klocek(Vector3(s * 1.5, -.08, -.2), Vector3(.1, .24, .8), B); zasobnik(Vector3(s * 1.5, -.37, -.12), .26, 1.5, B, "c4452f")
		klocek(Vector3(s * 2.25, -.08, -.2), Vector3(.1, .26, .7), B); klocek(Vector3(s * 2.25, -.32, -.2), Vector3(.52, .05, 1.0), CZ); klocek(Vector3(s * 2.25, -.36, -.2), Vector3(.05, .34, 1.0), CZ)
		for a in [-.19, .19]: for b in [-.19, -.53]: pocisk(Vector3(s * 2.25 + a, b, -.12), .1, 1.4, "2c2d27", "1b1c18"); toczone([[.62, .055, "7c8a8c"], [.5, .102, "7c8a8c"], [.44, .102, "c9c4ad"], [.41, .102, "c9c4ad"]], Vector3(s * 2.25 + a, b, -.05), 10)
		for i in 2: klocek(Vector3(s * .42, .62, -2.35 - i * .32), Vector3(.16, .22, .26), CZ) # wyrzutniki flar
	swiatla(2.76, .06, .22)
	# głowica czujników na nosie: dwa duże okrągłe zespoły i mniejsza kula nocna nad nimi
	pion([[.2, .16, B], [.16, .24, B], [-.2, .26, B], [-.28, .16, CZ], [-.28, .001, CZ]], Vector3(0, -.2, 3.1), 18)
	for s in [1, -1]: toczone([[.17, .001, "0f1a20" if s < 0 else "31627a"], [.17, .13, "0f1a20" if s < 0 else "31627a"], [.19, .15, CZ], [.16, .2, CZ], [-.16, .21, B], [-.22, .1, B], [-.22, .001, B]], Vector3(s * .24, -.2, 3.18), 18)
	kula(Vector3(0, .13, 3.12), .15, CZ, 14); toczone([[.155, .001, "4a87a0"], [.14, .07, "4a87a0"], [.1, .09, CZ]], Vector3(0, .13, 3.12), 10); pion([[.0, .13, B], [-.14, .18, B]], Vector3(0, .06, 3.08), 14)
	# podwozie na wahaczach
	for s in [1, -1]: rura([Vector3(s * .6, -.5, 1.62), Vector3(s * .84, -.66, 1.42), Vector3(s * .98, DOL + .3, .9)], .085, B); pret(Vector3(s * .72, -.3, .86), Vector3(s * .96, DOL + .36, .92), .06, MET); pret(Vector3(s * .72, -.3, .86), Vector3(s * .82, -.52, .88), .085, CZ); kolo(Vector3(s * 1.1, DOL + .29, .88), .29, .2, "55564c", "191917"); pret(Vector3(s * .94, DOL + .29, .88), Vector3(s * 1.1, DOL + .29, .88), .06, MET)
	rura([Vector3(0, .4, -5.1), Vector3(0, -.3, -5.55), Vector3(0, DOL + .19, -5.8)], .06, B); pret(Vector3(0, .42, -5.8), Vector3(0, -.42, -5.62), .04, MET); kolo(Vector3(0, DOL + .19, -5.82), .19, .14, "55564c", "191917")
	antena(Vector3(0, .84, -3.0), .3, B); antena(Vector3(0, -.66, -.9), -.22, CZ); for z in [.5, .2]: rura([Vector3(0, 1.56, z), Vector3(0, 1.74, z + .06), Vector3(0, 1.8, z + .2)], .02, CZ, 5)
	klocek(Vector3(0, -.66, 1.55), Vector3(.5, .14, .9), B); klocek(Vector3(.36, -.5, 1.75), Vector3(.12, .3, .3), CZ)
	zapisz("h_ah64")
	# głowica wirnika z tłumikami i czterema wąskimi łopatami
	piasta(.3, CZ); for i in 4: tf = Transform3D(Basis(Vector3.UP, TAU * i / 4), Vector3.ZERO); klocek(Vector3(-.42, -.0, 0), Vector3(.5, .15, .2), CZ); for e in [.15, -.15]: pret(Vector3(-.2, .06, e), Vector3(-.86, .05, e), .04, MET, 6)
	for i in 4: tf = Transform3D(Basis(Vector3.UP, TAU * i / 4), Vector3.ZERO); klocek(Vector3(-.74, .0, 0), Vector3(.16, .16, .36), CZ)
	tf = Transform3D.IDENTITY; lopaty(4, 4.28, .33, .16, .24, "8d8a72", .62); zapisz("h_ah64_r"); smiglo(4, .86, .16, [0.0, PI * .36, PI, PI * 1.36]); zapisz("h_ah64_t")
	# działko 30 mm w ramie
	pion([[.08, .2, CZ], [-.06, .2, CZ], [-.1, .12, CZ]], Vector3.ZERO, 12); klocek(Vector3(0, -.06, .12), Vector3(.22, .2, .7), "2a2a26"); klocek(Vector3(0, .05, -.05), Vector3(.16, .12, .5), MET); for s in [1, -1]: pret(Vector3(s * .13, -.02, -.1), Vector3(s * .05, -.06, .95), .028, CZ, 5)
	toczone([[1.66, .02, CZ], [1.66, .08, "2a2a26"], [1.46, .08, "2a2a26"], [1.43, .045, MET], [.7, .05, MET], [.68, .08, "2a2a26"], [.3, .09, "2a2a26"]], Vector3(0, -.06, 0), 12); zapisz("h_ah64_g")

# ---------- Comanche: kanciasty, z ostrą krawędzią na burcie, śmigło w obudowie, zakryta piasta ----------
func rah() -> void:
	const A := "848b91"; const B := "5c636a"; const C := "a6adb2"; const CZR := "e23a2c"
	var T := [[3.3, .06, -.17, -.09, -.02], [3.16, .2, -.32, -.08, .06], [2.75, .45, -.53, -.05, .2], [1.85, .74, -.75, .0, .5], [.9, .9, -.83, .05, .8], [.0, .96, -.84, .09, 1.0], [-.9, .95, -.76, .13, 1.06], [-1.6, .82, -.6, .18, 1.0], [-2.3, .64, -.38, .25, .9], [-3.4, .46, -.06, .35, .78], [-4.4, .36, .18, .45, .76]]
	bryla(T, func(_z, st): return B if st < 0 else A, Vector3.ZERO, .3)
	naklejka(T, 3.2, -4.3, -3, 3, C, .012) # jaśniejsza krawędź burty
	naklejka(T, .75, -.55, -38, -8, C, .008); naklejka(T, .7, -.5, -36, -10, B, .014); naklejka(T, 2.1, 1.3, 8, 30, C, .008); naklejka(T, 2.06, 1.34, 10, 28, A, .014); naklejka(T, -1.2, -1.9, 8, 40, C, .008); naklejka(T, -1.24, -1.86, 10, 38, A, .014)
	for i in 5: naklejka(T, -2.5 - i * .32, -2.72 - i * .32, -34, -10, "25282b", .014) # szczeliny chłodzące wydech w belce ogonowej
	# kabina
	var K := [[2.5, .1, .1, .2, .24], [2.3, .3, .12, .3, .42], [1.85, .46, .2, .46, .92], [1.4, .54, .24, .6, 1.2], [1.05, .57, .28, .7, 1.36], [.5, .58, .3, .8, 1.5], [.0, .56, .3, .86, 1.52], [-.4, .5, .3, .86, 1.44], [-.6, .4, .3, .8, 1.3]]
	bryla(K, A, Vector3.ZERO, .3); szyba(K, 2.3, 1.76, 6, 86.5); szyba(K, 1.66, .92, 5, 83); szyba(K, .82, -.16, 5, 80)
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
