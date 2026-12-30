extends "res://narzedzia/wrogowie.gd"
# Comanche według zdjęć RAH-66: płaskie ściany stealth, ostra krawędź burty, otwarte komory uzbrojenia,
# śmigło w obudowie i usterzenie z uniesionymi końcami. godot --headless --path godot -s narzedzia/comanche.gd
const A := "62675f"; const B := "474c47"; const C := "7b8077"; const SZ := "3a3e3a"; const CZ := "1b1d1c"; const POM2 := "d9782a"
# przekrój: [z, y spodu, w spodu, y krawędzi, w krawędzi, y barku, w barku, y grzbietu, w grzbietu]
func fasety(R: Array, o := Vector3.ZERO, kol := [B, B, A, A, C]) -> void:
	var sek := R.map(func(r): return [r[0], [Vector2(r[2], r[1]), Vector2(r[4], r[3]), Vector2(r[6], r[5]), Vector2(r[8], r[7]), Vector2(-r[8], r[7]), Vector2(-r[6], r[5]), Vector2(-r[4], r[3]), Vector2(-r[2], r[1])]])
	loftz(sek, func(_i, j): return kol[[1, 2, 3, 4, 3, 2, 1, 0][j]], o)
const K := [[3.34, -.27, .05, -.17, .15, -.06, .11, -.01, .05], [3.02, -.45, .15, -.13, .35, .09, .25, .17, .12], [2.4, -.66, .29, -.07, .6, .3, .43, .4, .2], [1.5, -.79, .39, .01, .82, .5, .6, .6, .3], [.6, -.83, .45, .07, .95, .72, .66, .86, .32], [-.4, -.81, .46, .12, .98, .95, .6, 1.22, .3], [-1.2, -.72, .42, .17, .93, 1.0, .5, 1.26, .24], [-2.0, -.5, .34, .24, .77, .92, .4, 1.08, .17], [-3.0, -.2, .25, .34, .58, .82, .31, .92, .12], [-4.2, .07, .19, .46, .44, .78, .25, .86, .1], [-4.75, .17, .17, .51, .38, .8, .22, .88, .09]]
func pk3(z: float, sc: int, u: float, odst := .012) -> Vector3: # punkt na ścianie kadłuba: sc 0 dolna, 1 górna burta, 2 skos grzbietu; u od dołu do góry
	for i in K.size() - 1:
		if z >= K[i + 1][0]:
			var w: float = clampf((K[i][0] - z) / (K[i][0] - K[i + 1][0]), 0, 1); var r := range(9).map(func(q): return lerpf(K[i][q], K[i + 1][q], w)); var a := Vector2(r[2 + sc * 2], r[1 + sc * 2]); var b := Vector2(r[4 + sc * 2], r[3 + sc * 2]); var d := (b - a).normalized(); var p := a.lerp(b, u) + Vector2(d.y, -d.x) * odst; return Vector3(p.x, p.y, z)
	return Vector3.ZERO
func pole3(p: Array, sc: int, kolor: String, odst := .012, strony := [1, -1]) -> void: # wielokąt [z, u] na ścianie, po obu stronach
	for s in strony:
		var q := p.map(func(e): return pk3(e[0], sc, e[1], odst) * Vector3(s, 1, 1)); var t := []; for i in range(1, q.size() - 1): t.append([q[0], q[i], q[i + 1], kolor])
		latka(t, Vector3(s, -.6 if sc == 0 else .6, 0))
func klapa(p: Array, sc: int, kolor := A) -> void: # panel ze szczeliną dookoła
	var c := Vector2.ZERO; for e in p: c += Vector2(e[0], e[1]) / p.size()
	pole3(p, sc, SZ, .008); pole3(p.map(func(e): var v := Vector2(e[0], e[1]) - c; return [c.x + v.x - signf(v.x) * .025, c.y + v.y - signf(v.y) * .035]), sc, kolor, .014)
func napis3(t: String, o: Vector3, u: Vector3, v: Vector3, h: float, kolor: String) -> void: # u: kierunek pisania, v: w górę
	for i in t.length(): for j in LITERY[t[i]].size() - 1:
		var p: Array = LITERY[t[i]]; var f := func(q: Array) -> Vector3: return o + u * (i * 1.5 + q[0] - t.length() * .75 + .25) * h * .42 + v * (q[1] - 1) * h / 2
		var a: Vector3 = f.call(p[j]); var b: Vector3 = f.call(p[j + 1]); var d := (b - a).normalized() * h * .07; var n := d.cross(u.cross(v)).normalized() * h * .07; a -= d; b += d; sciana([a - n, a + n, b + n, b - n], kolor, u.cross(v))
func comanche() -> void:
	prog = .97; fasety(K)
	# panele i szczeliny na płaskich ścianach, ząbkowane krawędzie
	klapa([[2.35, .15], [2.2, .8], [1.55, .8], [1.4, .5], [1.55, .15]], 1); klapa([[2.2, .2], [2.1, .8], [1.3, .8], [1.15, .2]], 0, B); klapa([[-1.25, .1], [-1.35, .55], [-2.1, .55], [-2.25, .3], [-2.1, .1]], 1); klapa([[-.95, .2], [-1.05, .8], [-1.8, .8], [-1.95, .5], [-1.8, .2]], 0, B)
	for z in [-2.55, -3.7]: pole3([[z, 0], [z - .06, .5], [z, 1], [z - .035, 1], [z - .095, .5], [z - .035, 0]], 1, SZ, .01); pole3([[z, 0], [z, 1], [z - .035, 1], [z - .035, 0]], 0, SZ, .01); pole3([[z, 0], [z, 1], [z - .035, 1], [z - .035, 0]], 2, SZ, .01)
	pole3([[-2.35, .55], [-2.42, .92], [-4.2, .92], [-4.2, .6]], 0, CZ, .012); for i in 8: pole3([[-2.5 - i * .21, .55], [-2.5 - i * .21, .92], [-2.56 - i * .21, .92], [-2.56 - i * .21, .55]], 0, B, .02) # szczelina chłodzonego wydechu pod krawędzią
	for s in [1, -1]: var p0 := pk3(-3.55, 1, .45, .02) * Vector3(s, 1, 1); var p1 := pk3(-2.85, 1, .45, .02) * Vector3(s, 1, 1); napis3("SG-TECH", pk3(-3.2, 1, .45, .02) * Vector3(s, 1, 1), (p0 - p1).normalized() * s, Vector3(-s * .5, .86, 0).normalized(), .19, "23262a")
	# kabina: duże płaskie tafle, strzelec z przodu, pilot wyżej za nim
	var F0 := Vector3(.21, .4, 2.5); var F1 := Vector3(.3, 1.0, 1.72); var G := Vector3(.42, 1.3, .95); var H := Vector3(.36, 1.46, .1); var S1 := Vector3(.61, .55, 1.32); var S2 := Vector3(.68, .78, .25); var S3 := Vector3(.6, .96, -.4); var H2 := Vector3(.46, 1.48, -.4); var L := Vector3(-1, 1, 1)
	var plask := func(a: Vector3, b: Vector3, d: Vector3, q: Vector3) -> Vector3: var n := (b - a).cross(d - a); return Vector3(a.x - (n.y * (q.y - a.y) + n.z * (q.z - a.z)) / n.x, q.y, q.z) # dosuwa róg, żeby szyba była płaska
	F1 = plask.call(F0, S1, G, F1); H = plask.call(S1, S2, G, H)
	tafla([F0, F0 * L, F1 * L, F1], Vector3(0, .6, 1), .04, A); tafla([F1, F1 * L, G * L, G], Vector3.UP, .04, A); tafla([G, G * L, H * L, H], Vector3.UP, .04, A); sciana([H, H * L, H2 * L, H2], A, Vector3.UP); sciana([F0, F0 * L, F0 * L - Vector3(0, .3, 0), F0 - Vector3(0, .3, 0)], A, Vector3.BACK)
	for s in [1, -1]:
		var m := Vector3(s, 1, 1); var k := Vector3(s, .3, 0); tafla([F0 * m, S1 * m, G * m, F1 * m], k, .042, A); tafla([S1 * m, S2 * m, H * m, G * m], k, .042, A); sciana([S2 * m, S3 * m, H2 * m, H * m], A, k)
		for q in [[F0, S1], [S1, S2], [S2, S3]]: sciana([q[0] * m, q[1] * m, q[1] * m - Vector3(0, .3, 0), q[0] * m - Vector3(0, .3, 0)], A, Vector3(s, 0, 0))
		for q in [[F0, F1], [F1, G], [G, H], [S1, G]]: pret(q[0] * m, q[1] * m, .018, B, 5)
	# kanciasta obudowa przekładni i boczne wloty z ostrym daszkiem
	fasety([[.0, 1.0, .3, 1.15, .42, 1.42, .34, 1.48, .2], [-.3, 1.0, .4, 1.2, .56, 1.6, .4, 1.8, .24], [-.9, 1.0, .4, 1.2, .56, 1.6, .38, 1.8, .22], [-1.6, .95, .32, 1.1, .44, 1.38, .3, 1.5, .16], [-2.6, .8, .2, .92, .26, 1.02, .16, 1.08, .08]])
	for s in [1, -1]:
		var W := [[.12, .74, .08, .86, .16, 1.0, .12, 1.04, .06], [-.15, .66, .16, .86, .28, 1.1, .2, 1.17, .08], [-.95, .66, .16, .88, .3, 1.12, .2, 1.19, .08], [-1.7, .74, .06, .88, .12, 1.0, .08, 1.02, .04]]; fasety(W, Vector3(s * .62, 0, 0), [B, B, A, A, C])
		var q := [Vector3(s * .92, .78, -.12), Vector3(s * .92, .78, -.72), Vector3(s * .84, 1.08, -.72), Vector3(s * .84, 1.08, -.12)]; sciana([q[0] + Vector3(s * .0, .0, .0), q[1], q[2], q[3]], CZ, Vector3(s, .3, 0)); tf = Transform3D(Basis(Vector3.BACK, s * .18), Vector3(s * .86, 1.14, -.42)); klocek(Vector3.ZERO, Vector3(.32, .035, .86), C); tf = Transform3D.IDENTITY
		for i in 3: klocek(Vector3(s * .89, .93, -.27 - i * .15), Vector3(.05, .3, .02), B, Basis(Vector3.BACK, s * .26))
	# śmigło ogonowe w obudowie: płaska, pochylona tarcza zrośnięta z belką
	var c := Vector3(0, .648, -5.4); var t := []; var n := 36; var ob := func(i: int, s: float, k: int) -> Vector3:
		var a := TAU * i / n; var pz := maxf(0, cos(a)); var py := maxf(0, sin(a)); var r: float = [.69, .76, 1.0 + .3 * pz * pz + .1 * py * py][k]; var x: float = [.2, .23, .07 + .16 * pow(pz, 3)][k]; return c + Vector3(s * x, sin(a) * r, cos(a) * r)
	for i in n: for s in [1.0, -1.0]: for k in 2: var q := [ob.call(i, s, k), ob.call(i + 1, s, k), ob.call(i + 1, s, k + 1), ob.call(i, s, k + 1)]; latka([[q[0], q[1], q[2], C if k == 0 else A], [q[0], q[2], q[3], C if k == 0 else A]], Vector3(s, 0, 0))
	for i in n: var a := TAU * (i + .5) / n; var kr := Vector3(0, sin(a), cos(a)); sciana([ob.call(i, 1, 2), ob.call(i + 1, 1, 2), ob.call(i + 1, -1, 2), ob.call(i, -1, 2)], B, kr); sciana([ob.call(i, 1, 0), ob.call(i + 1, 1, 0), ob.call(i + 1, -1, 0), ob.call(i, -1, 0)], "2a2d2b", -kr)
	prog = .766; toczone([[.13, .001, C], [.12, .16, C], [.0, .2, B], [-.1, .16, B]], c + Vector3(-.02, 0, 0), 16, Vector3.ONE, Basis(Vector3.UP, PI / 2)); for i in 4: var a := TAU * i / 4 + .4; pret(c + Vector3(-.12, 0, 0), c + Vector3(-.12, sin(a) * .72, cos(a) * .72), .035, B, 6)
	# statecznik i usterzenie o uniesionych końcach
	pletwa([[1.5, -4.95, 1.05, .17], [1.95, -5.25, .86, .14], [2.4, -5.55, .7, .11]], func(_i, j, _g): return A if j < 6 else B); for s in [1, -1]: napis3("07", Vector3(s * .15, 1.93, -5.62), Vector3(0, 0, -s), Vector3.UP, .26, "23262a")
	for s in [1, -1]: plat([[Vector3(0, 2.42, -5.42), .86, .1, Vector3.UP], [Vector3(s * .72, 2.36, -5.62), .74, .08, Vector3(s * .05, 1, 0).normalized()], [Vector3(s * .76, 2.37, -5.63), .73, .08, Vector3(-s * .3, 1, 0).normalized()], [Vector3(s * 1.36, 2.72, -5.92), .5, .04, Vector3(-s * .5, 1, 0).normalized()]], func(k, j, _g): return C if j < 2 else SZ if j == 6 else B if k == 0 else A)
	# otwarte komory: ciemne wnętrze, klapa jak skrzydło, pod nią dwie ciężkie rakiety i mały zasobnik
	pole3([[.85, .3], [.78, .96], [-.68, .96], [-.75, .3]], 0, SZ, .012); pole3([[.79, .34], [.73, .93], [-.62, .93], [-.69, .34]], 0, "111312", .02)
	for s in [1, -1]:
		plat([[Vector3(s * .9, .1, .84), 1.52, .1, Vector3.UP], [Vector3(s * 1.74, .17, .7), 1.24, .06, Vector3.UP]], func(_i, j, g): return C if j < 2 else A if g else B, 1.0)
		for z in [.5, -.4]: pret(Vector3(s * .78, -.3, z), Vector3(s * 1.25, .08, z), .025, "80857f", 5)
		for x in [1.08, 1.36]: klocek(Vector3(s * x, .02, .0), Vector3(.06, .14, .6), CZ); pocisk(Vector3(s * x, -.13, .06), .1, 1.45, "2b2e2b", "c9c4ad"); toczone([[.42, .103, PIASEK], [.36, .103, PIASEK]], Vector3(s * x, -.13, .1), 10)
		klocek(Vector3(s * 1.64, .06, .0), Vector3(.05, .12, .5), CZ); zasobnik(Vector3(s * 1.64, -.1, .06), .145, 1.15, B, "c4452f"); for z in [.3, -.3]: pret(Vector3(s * .84, -.42, .55), Vector3(s * .84, -.42, -.5), .05, "3b3f3b", 6)
	swiatla(1.76, .18, -.05); kula(Vector3(0, 2.5, -6.1), .045, "ffffff", 6)
	# dziób: czujniki w dwóch kanciastych głowicach, u góry kopułka nocna
	prog = .97; bok([[3.52, -.12, .13], [3.44, .06, .15], [3.0, .16, .17], [2.96, -.14, .19], [3.3, -.22, .16]], B); prog = .766; for s in [1, -1]: sciana([Vector3(s * .02, -.1, 3.525), Vector3(s * .115, -.1, 3.525), Vector3(s * .125, .03, 3.462), Vector3(s * .02, .03, 3.462)], POM2 if s < 0 else "39708c", Vector3.BACK)
	pion([[.31, .001, CZ], [.29, .07, CZ], [.2, .12, B], [.12, .13, B]], Vector3(0, .0, 3.12), 12); klocek(Vector3(0, .22, 3.23), Vector3(.12, .08, .03), "39708c"); rura([Vector3(.16, .2, 2.75), Vector3(.18, .3, 3.0)], .015, CZ, 4)
	pion([[.1, .27, B], [-.06, .24, B], [-.1, .16, CZ]], Vector3(0, -.63, 2.52), 8); maszt(Vector3(0, 2.297, -.54), 1.74, .11, B); antena(Vector3(0, .88, -2.9), .2, B); antena(Vector3(0, -.8, -.9), -.15, CZ); zapisz("h_rah")
	# chowane podwozie w osobnej siatce
	for s in [1, -1]: klocek(Vector3(s * .5, -.86, 1.0), Vector3(.04, .28, .62), B, Basis(Vector3.BACK, s * .35)); pret(Vector3(s * .42, -.7, 1.05), Vector3(s * .7, -.93, .95), .065, "80857f"); kolo(Vector3(s * .79, DOL + .21, .95), .21, .15, "6b6f69", "191a19")
	pret(Vector3(0, .02, -3.5), Vector3(0, -.92, -3.72), .055, "80857f"); kolo(Vector3(0, DOL + .16, -3.76), .16, .12, "6b6f69", "191a19"); zapisz("h_rah_p")
	# pięć szerokich łopat, niska, osłonięta piasta
	pion([[.2, .001, A], [.18, .2, A], [.1, .36, A], [.0, .48, SZ], [-.05, .49, B], [-.12, .42, B], [-.17, .2, B]], Vector3.ZERO, 24); lopaty(5, 4.05, .38, .16, .3, "9a9c86", .46); zapisz("h_rah_r"); smiglo(8, .67, .15); zapisz("h_rah_t")
	prog = .97; bok([[.3, -.16, .1], [.34, .02, .12], [-.2, .08, .17], [-.26, -.1, .15], [-.05, -.2, .12]], B); prog = .766; for s in [1, -1]: toczone([[1.42, .015, "0e0f0d"], [1.42, .045, CZ], [1.25, .045, CZ], [1.22, .028, "3d413e"], [.6, .032, "3d413e"], [.58, .05, CZ], [.2, .055, CZ]], Vector3(s * .06, -.05, 0), 8)
	klocek(Vector3(0, -.05, .95), Vector3(.2, .05, .08), CZ); zapisz("h_rah_g")
func _init() -> void: if get_script().resource_path.ends_with("comanche.gd"): comanche(); quit()
