extends "res://narzedzia/smiglowce.gd"
# Buduje jednostki wroga: grafika/f_<id>.res (kadłub) i f_<id>_t.res (wieża lub wirnik), a także części bossów: rotor4, subgun, subpod.
# godot --headless --path godot -s narzedzia/wrogowie.gd
# Przód patrzy w +z, koła i gąsienice stoją na y = 0. Osie wież są w dane/wspolne.txt (kind), a wymiary odpowiadają promieniom trafienia.
const ZI := "4b6034"; const ZC := "35462a"; const ZJ := "71834f"; const GU := "1e201c"; const ME := "5b6058"; const CZE := "2a2d28"; const LAM := "fff1c0"; const CR := "c23a2a"; const ZO := "dfa63c"; const SKORA := "d6a37a"

# ---------- klocki pojazdów ----------
func bok(p: Array, kolor, o := Vector3.ZERO) -> void: # bryła z profilu bocznego: [z, y, pół szerokości], kolejno po obwodzie
	var pl := PackedVector2Array(); for q in p: pl.append(Vector2(q[0], q[1]))
	var t := []; var tri := Geometry2D.triangulate_polygon(pl); var v := func(i: int, s: int) -> Vector3: return Vector3(s * p[i][2], p[i][1], p[i][0]) + o
	var k := func(i: int) -> String: return kolor.call(i) if kolor is Callable else kolor
	var pole2 := 0.0; for i in p.size(): var j := (i + 1) % p.size(); pole2 += pl[i].cross(pl[j])
	for i in range(0, tri.size(), 3):
		var a := tri[i]; var b := tri[i + 1]; var c := tri[i + 2]; var zn := (pl[b] - pl[a]).cross(pl[c] - pl[a]) * pole2 > 0
		t.append([v.call(a, 1), v.call(b if zn else c, 1), v.call(c if zn else b, 1), k.call(-1)]); t.append([v.call(a, -1), v.call(c if zn else b, -1), v.call(b if zn else c, -1), k.call(-1)])
	for i in p.size(): var j := (i + 1) % p.size(); t.append([v.call(i, 1), v.call(i, -1), v.call(j, -1), k.call(i)]); t.append([v.call(i, 1), v.call(j, -1), v.call(j, 1), k.call(i)])
	czesc(t)
func loftz(sek: Array, kolor, o := Vector3.ZERO) -> void: # przekroje [z, [Vector2...]] tej samej długości
	var t := []; var n: int = sek[0][1].size(); var v := func(i: int, j: int) -> Vector3: var q: Vector2 = sek[i][1][j % n]; return Vector3(q.x, q.y, sek[i][0]) + o
	for i in sek.size() - 1: for j in n: var k: String = kolor.call(i, j) if kolor is Callable else kolor; t.append([v.call(i, j), v.call(i, j + 1), v.call(i + 1, j + 1), k]); t.append([v.call(i, j), v.call(i + 1, j + 1), v.call(i + 1, j), k])
	for e in [0, sek.size() - 1]:
		var s := Vector3.ZERO; for j in n: s += v.call(e, j) / n
		for j in n: t.append([s, v.call(e, j + 1), v.call(e, j), kolor.call(e, 0) if kolor is Callable else kolor] if e == 0 else [s, v.call(e, j), v.call(e, j + 1), kolor.call(e - 1, 0) if kolor is Callable else kolor])
	czesc(t)
func kolko(o: Vector3, r: float, w: float, s: int, felga := ZC) -> void: toczone([[w * .3, .001, ME], [w * .34, r * .22, ME], [w * .26, r * .26, felga], [w * .3, r * .52, felga], [w * .5, r * .6, GU], [w * .5, r * .86, GU], [w * .3, r, GU], [-w * .3, r, GU], [-w * .5, r * .84, GU], [-w * .5, .001, GU]], o, 14, Vector3.ONE, Basis(Vector3.UP, s * PI / 2))
func gasienica(x: float, w: float, kola: Array, nosne: Array, rn: float, s: int, felga := ZC, krok := .24) -> void: # kola: [z, y, r] wyznaczają obwód, nosne: z kół jezdnych
	var pk2 := PackedVector2Array(); for q in kola: for i in 10: var a := TAU * i / 10; pk2.append(Vector2(q[0] + cos(a) * q[2], q[1] + sin(a) * q[2]))
	var h := Geometry2D.convex_hull(pk2); h.remove_at(h.size() - 1); var p := []; for q in h: p.append([q.x, q.y, w / 2])
	bok(p, "23251f", Vector3(x, 0, 0)); var dl := 0.0
	for i in h.size(): # ogniwa
		var a := h[i]; var b := h[(i + 1) % h.size()]; var L := a.distance_to(b); var u := (b - a) / L; var n := Vector2(u.y, -u.x)
		while dl < L: var c := a + u * dl; klocek(Vector3(x, c.y + n.y * .015, c.x + n.x * .015), Vector3(w + .03, .05, krok * .62), "35382f", Basis(Vector3.RIGHT, -atan2(u.y, u.x))); dl += krok
		dl -= L
	for z in nosne: toczone([[.04, .001, ME], [.05, rn * .3, ME], [.02, rn * .36, felga], [.03, rn * .8, felga], [.05, rn * .84, GU], [.05, rn, GU], [-.05, rn, GU]], Vector3(x + s * w / 2, rn + .06, z), 12, Vector3.ONE, Basis(Vector3.UP, s * PI / 2))
	for q in [kola[0], kola[1]]: toczone([[.06, .001, ME], [.06, q[2] * .3, ME], [.02, q[2] * .4, felga], [.02, q[2] * .85, felga], [-.05, q[2] * .85, felga]], Vector3(x + s * w / 2, q[1], q[0]), 10, Vector3.ONE, Basis(Vector3.UP, s * PI / 2))
func lampa(o: Vector3, r := .09) -> void: toczone([[.05, .001, LAM], [.05, r * .8, LAM], [.05, r, CZE], [-.06, r * .8, CZE], [-.06, .001, CZE]], o, 10)
func skrzynka(o: Vector3, w: Vector3, k := ZC) -> void: klocek(o, w, k); klocek(o + Vector3(0, w.y * .36, 0), Vector3(w.x + .02, .03, w.z + .02), CZE)
func zolnierz(o: Vector3, k := "5a6540", s := 1.0) -> void: # tors w hełmie, ręce wyciągnięte do broni
	pion([[.42 * s, .001, k], [.4 * s, .12 * s, k], [.3 * s, .17 * s, k], [0, .15 * s, k]], o, 8); kula(o + Vector3(0, .53 * s, .02), .105 * s, SKORA, 8); pion([[.68 * s, .001, ZC], [.66 * s, .08 * s, ZC], [.58 * s, .135 * s, ZC], [.53 * s, .15 * s, ZC]], o, 10); for e in [1, -1]: rura([o + Vector3(e * .17, .34, 0) * s, o + Vector3(e * .2, .16, .16) * s, o + Vector3(e * .08, .2, .36) * s], .045 * s, k, 5)
func gw(o: Vector3, r := .16) -> void: # czerwona gwiazda na burtę x > 0 i x < 0
	for s in [1, -1]:
		var t := []
		for i in 5:
			var a := TAU * i / 5 + PI / 2; var c := Vector3(s * o.x, o.y, o.z); var P := func(b: float, q: float) -> Vector3: return c + Vector3(0, sin(b), cos(b) * s) * q
			t.append([c, P.call(a, r), P.call(a + .628, r * .42), CR]); t.append([c, P.call(a - .628, r * .42), P.call(a, r), CR])
		latka(t, Vector3(s, 0, 0))
func rury(kol: int, wie: int, dx: float, dy: float, r: float, dl: float, k: String, czub := "") -> void: # pakiet prowadnic wzdłuż z, środek w zerze
	for i in kol: for j in wie:
		var o := Vector3((i - (kol - 1) / 2.0) * dx, (j - (wie - 1) / 2.0) * dy, 0); toczone([[dl / 2 - .1, .001, czub if czub else "0e0f0d"], [dl / 2 - .1 if czub == "" else dl / 2, r * .7 if czub == "" else r * .3, czub if czub else "0e0f0d"], [dl / 2, r * .8, CZE], [dl / 2, r, k], [-dl / 2, r, k], [-dl / 2, .001, CZE]], o, 8)

# ---------- samochody ----------
func szoferka(z: float, w := .93, wys := 2.2) -> void: # kabina nad silnikiem, z to przednia ściana
	bok([[z, .72, w], [z + .04, 1.22, w], [z - .24, wys - .1, w * .9], [z - .4, wys, w * .86], [z - 1.35, wys, w * .86], [z - 1.45, 1.22, w], [z - 1.45, .72, w]], ZI)
	var a := z + .055; var b := z - .215; tafla([Vector3(.78 * w, 1.3, a - .02), Vector3(-.78 * w, 1.3, a - .02), Vector3(-.76 * w, wys - .14, b), Vector3(.76 * w, wys - .14, b)], Vector3(0, .3, 1), .035, ZC); klocek(Vector3(0, 1.7, z - .06), Vector3(.045, .82, .05), ZC, Basis(Vector3.RIGHT, -.33))
	for s in [1, -1]:
		tafla([Vector3(s * (w + .012), 1.3, z - .18), Vector3(s * (w + .012), 1.3, z - .95), Vector3(s * (w * .905 + .012), wys - .2, z - .95), Vector3(s * (w * .905 + .012), wys - .2, z - .42)], Vector3(s, .1, 0), .035, ZC)
		klocek(Vector3(s * (w + .01), .98, z - .56), Vector3(.03, .44, .8), ZC); klocek(Vector3(s * (w + .02), .98, z - .56), Vector3(.03, .4, .75), ZI); klocek(Vector3(s * (w + .05), 1.14, z - .82), Vector3(.03, .04, .12), CZE)
		lampa(Vector3(s * .7 * w, .92, z + .04), .1); klocek(Vector3(s * (w + .16), 1.62, z - .1), Vector3(.05, .34, .16), CZE); pret(Vector3(s * w, 1.4, z - .06), Vector3(s * (w + .16), 1.62, z - .1), .02, CZE, 4); klocek(Vector3(s * w * .95, .5, z - .72), Vector3(.2, .06, .5), CZE)
	klocek(Vector3(0, .58, z + .06), Vector3(w * 2.05, .24, .16), CZE); for i in 5: klocek(Vector3(0, .8 + i * .075, z + .035), Vector3(.9 * w, .035, .05), CZE)
	klocek(Vector3(0, wys + .05, z - .8), Vector3(.5, .08, .5), ZC)
func podwozie_c(z: float, osie: Array, r := .45, x := .8) -> void:
	for s in [1, -1]: klocek(Vector3(s * .36, .62, z), Vector3(.12, .2, 5.2), CZE); for q in osie: kolko(Vector3(s * x, r, q), r, .32, s)
	for q in osie: pret(Vector3(-x, r, q), Vector3(x, r, q), .07, ME, 6)
	for s in [1, -1]: toczone([[.4, .001, ZC], [.4, .2, ZC], [-.4, .2, ZC], [-.4, .001, ZC]], Vector3(s * .72, .62, z + .55), 10)
func truck() -> void:
	szoferka(2.42); podwozie_c(-.35, [1.7, -1.0, -2.05]); klocek(Vector3(0, .92, -1.2), Vector3(1.9, .12, 3.35), CZE)
	for s in [1, -1]: for i in 3: klocek(Vector3(s * .95, 1.08 + i * .16, -1.2), Vector3(.05, .13, 3.35), "6d5a3a"); # burty z desek
	for z in [.45, -2.86]: klocek(Vector3(0, 1.24, z), Vector3(1.9, .44, .06), "6d5a3a")
	for s in [1, -1]: for i in 5: klocek(Vector3(s * .985, 1.22, .4 - i * .8), Vector3(.04, .5, .07), CZE)
	var sek := []
	for i in 13: # plandeka napięta na pałąkach
		var h := .0 if i % 2 == 0 else -.045; var l := []; for j in 9: var a := PI * j / 8; l.append(Vector2(cos(a) * (.93 + h * .4) * (1.0 if absf(cos(a)) > .5 else 1.0), 1.5 + pow(sin(a), .7) * (.88 + h)))
		sek.append([.44 - i * .275, l])
	loftz(sek, func(i, _j): return ZJ if i % 4 < 2 else "687a48"); for s in [1, -1]: for i in 6: pret(Vector3(s * .95, 1.52, .3 - i * .6), Vector3(s * .97, 1.3, .3 - i * .6), .012, "d8cfae", 4)
	klocek(Vector3(0, 1.8, -2.88), Vector3(1.1, .75, .03), CZE); kolko(Vector3(0, 1.28, .72), .36, .22, 1); pret(Vector3(.8, .7, .74), Vector3(.8, 2.25, .74), .06, ME, 6); gw(Vector3(.955, .98, 1.86), .14); zapisz("f_truck")
func tanker() -> void:
	szoferka(2.5); podwozie_c(-.35, [1.8, -1.1, -2.15])
	toczone([[.56, .001, ZJ], [.52, .45, ZJ], [.4, .75, ZJ], [.28, .86, ZJ], [-.6, .87, ZC], [-.75, .87, ZJ], [-2.1, .87, ZC], [-2.25, .87, ZJ], [-2.98, .86, ZJ], [-3.1, .72, ZJ], [-3.2, .4, ZJ], [-3.22, .001, ZJ]], Vector3(0, 1.66, 0), 20, Vector3(1.06, .92, 1))
	for z in [.1, -1.4, -2.8]: klocek(Vector3(0, .92, z), Vector3(1.3, .3, .16), CZE)
	klocek(Vector3(0, 2.49, -1.4), Vector3(.5, .05, 2.9), ME); for z in [-.3, -1.4, -2.5]: pion([[.2, .001, CZE], [.18, .2, CZE], [.05, .22, ZC], [0, .22, ZC]], Vector3(0, 2.47, z), 12)
	for s in [1, -1]: klocek(Vector3(s * .92, 1.66, -1.4), Vector3(.03, .34, 1.1), CR); klocek(Vector3(s * .94, 1.66, -1.4), Vector3(.02, .12, .9), "f1ead2"); klocek(Vector3(s * .8, .72, -.1), Vector3(.3, .4, .7), ZC); pret(Vector3(s * .28, 2.5, 0), Vector3(s * .28, 2.68, 0), .02, ME, 4); pret(Vector3(s * .28, 2.68, 0), Vector3(s * .28, 2.68, -2.8), .02, ME, 4); pret(Vector3(s * .28, 2.68, -2.8), Vector3(s * .28, 2.5, -2.8), .02, ME, 4)
	for i in 5: pret(Vector3(-.2, .9 + i * .33, -3.26), Vector3(.2, .9 + i * .33, -3.26), .022, ME, 4)
	for s in [1, -1]: pret(Vector3(s * .2, .8, -3.26), Vector3(s * .2, 2.45, -3.2), .022, ME, 4)
	klocek(Vector3(.6, .8, -3.05), Vector3(.4, .4, .3), ZO); zapisz("f_tanker")
func jeep() -> void:
	# otwarty łazik: maska, błotniki, składana szyba, dwa fotele, koło zapasowe z tyłu
	bok([[1.66, .5, .62], [1.7, .98, .62], [.62, 1.1, .66], [.55, .5, .66]], ZI); bok([[.62, .42, .78], [.62, 1.1, .78], [.3, 1.1, .8], [.2, .72, .8], [-.55, .72, .8], [-.7, 1.08, .8], [-1.62, 1.08, .8], [-1.66, .5, .78]], ZI)
	klocek(Vector3(0, .74, -.2), Vector3(1.3, .05, 1.0), CZE); klocek(Vector3(0, 1.1, -1.15), Vector3(1.3, .04, .8), CZE)
	for s in [1, -1]:
		bok([[1.66, .8, .16], [1.5, .98, .16], [.7, .98, .16], [.5, .7, .16], [.62, .7, .16], [.76, .9, .16], [1.42, .9, .16], [1.55, .74, .16]], ZC, Vector3(s * .77, 0, 0)); bok([[-.55, .8, .1], [-.7, .98, .1], [-1.45, .98, .1], [-1.6, .8, .1], [-1.4, .9, .1], [-.75, .9, .1]], ZC, Vector3(s * .84, 0, 0))
		for z in [1.08, -1.08]: kolko(Vector3(s * .74, .41, z), .41, .28, s, ZI)
		lampa(Vector3(s * .44, .84, 1.7), .1); klocek(Vector3(s * .36, .98, -.12), Vector3(.42, .14, .42), "3c3426"); klocek(Vector3(s * .36, 1.2, -.34), Vector3(.42, .44, .1), "3c3426", Basis(Vector3.RIGHT, -.15)); klocek(Vector3(s * .7, .52, 1.76), Vector3(.12, .1, .1), ZO)
		pret(Vector3(s * .66, 1.08, .5), Vector3(s * .62, 1.66, .3), .03, CZE, 5)
	tafla([Vector3(.62, 1.14, .5), Vector3(-.62, 1.14, .5), Vector3(-.58, 1.62, .32), Vector3(.58, 1.62, .32)], Vector3(0, .3, 1), .035, CZE); tafla([Vector3(.62, 1.14, .47), Vector3(-.62, 1.14, .47), Vector3(-.58, 1.62, .29), Vector3(.58, 1.62, .29)], Vector3(0, -.3, -1), .035, CZE)
	for i in 6: klocek(Vector3(-.3 + i * .12, .78, 1.7), Vector3(.05, .3, .03), CZE)
	klocek(Vector3(0, .5, 1.74), Vector3(1.5, .14, .12), CZE); klocek(Vector3(0, .5, -1.7), Vector3(1.4, .12, .1), CZE); klocek(Vector3(0, 1.07, 1.1), Vector3(.7, .04, .7), ZC); zolnierz(Vector3(.36, .98, -.1), "5a6540", .95); toczone([[.02, .17, CZE], [.02, .2, CZE], [-.02, .2, CZE], [-.02, .17, CZE]], Vector3(.36, 1.2, .3), 12)
	toczone([[.1, .001, ME], [.08, .16, ZI], [.1, .2, GU], [.1, .32, GU], [-.1, .32, GU], [-.1, .001, GU]], Vector3(-.25, .95, -1.76), 14, Vector3.ONE, Basis(Vector3.UP, PI)); skrzynka(Vector3(.45, .9, -1.76), Vector3(.3, .42, .16), ZC); pret(Vector3(-.74, 1.05, -1.5), Vector3(-.78, 2.1, -1.62), .012, CZE, 4); zapisz("f_jeep")
	# karabin na obrotnicy ze strzelcem za tarczą
	pion([[.3, .05, ME], [-.32, .09, ME]], Vector3.ZERO, 8); klocek(Vector3(0, .36, .05), Vector3(.16, .18, .6), CZE); pret(Vector3(0, .38, .3), Vector3(0, .62, 1.5), .035, CZE, 6); pret(Vector3(0, .4, .4), Vector3(0, .54, .95), .06, ME, 8); klocek(Vector3(.17, .32, .1), Vector3(.18, .2, .3), ZC)
	for s in [1, -1]: klocek(Vector3(s * .26, .42, .42), Vector3(.36, .58, .03), ZI, Basis(Vector3.UP, s * .3) * Basis(Vector3.RIGHT, -.2))
	zolnierz(Vector3(0, -.12, -.42)); zapisz("f_jeep_t")

# ---------- podwozia gąsienicowe ----------
func kadlub_g(w: float, dl: float, wys: float, przod: float, k := ZI, fart := true) -> void: # w: pół rozstawu gąsienic, dl: pół długości
	var zz := []; var n := 6; for i in n: zz.append(lerpf(dl - .72, -dl + .72, float(i) / (n - 1)))
	for s in [1, -1]: gasienica(s * w, .56, [[dl - .34, .56, .28], [-dl + .34, .56, .3], [zz[0], .34, .33], [zz[-1], .34, .33]], zz, .29, s)
	bok([[dl - .12, .62, w - .3], [dl - .02, .8, w - .3], [przod, wys, w - .25], [-dl + .15, wys, w - .25], [-dl + .02, wys - .2, w - .28], [-dl + .2, .42, w - .3], [dl - .5, .38, w - .3]], k)
	for s in [1, -1]:
		bok([[dl + .02, .86, .33], [dl - .1, .95, .33], [-dl + .1, .98, .33], [-dl - .02, .86, .33], [-dl + .05, .9, .33], [dl - .15, .88, .33]], k, Vector3(s * (w + .02), 0, 0))
		if fart: for i in 6: klocek(Vector3(s * (w + .33), .74, dl - .62 - i * (dl * 2 - 1.2) / 5.5), Vector3(.05, .38, (dl * 2 - 1.2) / 5.5 - .05), ZC if i % 2 else k)
		lampa(Vector3(s * (w - .42), .98, dl - .26), .08); klocek(Vector3(s * (w - .42), .98, dl - .26), Vector3(.24, .22, .05), CZE)
func tank_kadlub(k := ZI) -> void:
	kadlub_g(1.12, 2.35, 1.2, 1.35, k)
	for i in 3: for j in 5: klocek(Vector3((j - 2) * .3, .9 + i * .115, 2.12 - i * .29), Vector3(.27, .09, .27), ZI if (i + j) % 2 else ZC, Basis(Vector3.RIGHT, .4)) # kostki pancerza na przedzie
	pion([[.06, .001, ZC], [.05, .26, ZC], [0, .28, ZC]], Vector3(0, 1.2, 1.12), 14); for x in [-.12, .0, .12]: klocek(Vector3(x, 1.24, 1.42), Vector3(.1, .1, .06), "2c5566")
	for i in 5: klocek(Vector3(0, 1.22, -1.05 - i * .2), Vector3(1.4, .05, .11), CZE)
	for s in [1, -1]:
		skrzynka(Vector3(s * 1.2, 1.06, .7), Vector3(.42, .2, .9), k); skrzynka(Vector3(s * 1.2, 1.06, -.5), Vector3(.42, .2, 1.1), ZC); toczone([[.42, .001, ZC], [.42, .24, ZC], [.1, .24, ZC], [.08, .25, CZE], [.04, .24, ZC], [-.42, .24, ZC], [-.42, .001, ZC]], Vector3(s * .52, 1.1, -2.42), 12, Vector3.ONE, Basis(Vector3.UP, PI / 2)); klocek(Vector3(s * .7, .62, -2.36), Vector3(.12, .1, .06), CR)
		rura([Vector3(s * .82, 1.24, 1.0), Vector3(s * .86, 1.24, -.2), Vector3(s * .82, 1.24, -1.6)], .03, ME, 5)
	klocek(Vector3(1.42, .92, -1.4), Vector3(.12, .16, .5), ME)
func lufa(o: Vector3, dl: float, r: float, kat: float, k := ZC) -> void: # armata z osłoną, przedmuchiwaczem i hamulcem
	tf = tf * Transform3D(Basis(Vector3.RIGHT, -kat), o); toczone([[dl, r * .6, "0e0f0d"], [dl, r * 1.12, CZE], [dl - .16, r * 1.12, CZE], [dl - .18, r * .92, k], [dl * .66, r * .95, k], [dl * .65, r * 1.55, k], [dl * .5, r * 1.55, k], [dl * .49, r * 1.05, k], [dl * .3, r * 1.1, k], [dl * .29, r * 1.18, CZE], [dl * .27, r * 1.1, k], [.0, r * 1.25, k]], Vector3.ZERO, 12); tf = tf * Transform3D(Basis(Vector3.RIGHT, -kat), o).affine_inverse()
func wieza_t(k := ZJ, dwie := false) -> void: # niska, zaokrąglona wieża z kostkami pancerza
	pion([[.66, .001, k], [.64, .5, k], [.56, .8, k], [.4, .97, k], [.16, 1.0, k], [.0, .92, ZC]], Vector3(0, 0, -.15), 22, Vector3(.98, 1.18, 1)) # skala y przed obrotem to głębokość
	for s in [1, -1]:
		for i in 4: var a := .32 + i * .3; klocek(Vector3(s * sin(a) * 1.0, .3 + i * .02, -.15 + cos(a) * 1.16), Vector3(.34, .34, .16), ZI if i % 2 else ZC, Basis(Vector3.UP, s * a) * Basis(Vector3.RIGHT, -.35))
		for i in 4: tf = Transform3D(Basis(Vector3.UP, s * (.7 + i * .13)) * Basis(Vector3.RIGHT, -.45), Vector3(s * (.86 - i * .015), .42, .1 - i * .17)); toczone([[.3, .04, "0e0f0d"], [.3, .062, CZE], [0, .062, CZE]], Vector3.ZERO, 8)
		tf = Transform3D.IDENTITY
	skrzynka(Vector3(0, .32, -1.32), Vector3(1.3, .4, .34), ZC); toczone([[.62, .001, ZC], [.62, .1, ZC], [-.62, .1, ZC], [-.62, .001, ZC]], Vector3(0, .62, -1.3), 10, Vector3.ONE, Basis(Vector3.UP, PI / 2)) # kosz i rura do brodzenia
	klocek(Vector3(0, .4, .98), Vector3(.62 if not dwie else 1.0, .4, .4), ZC); for x in ([-.26, .26] if dwie else [0]): lufa(Vector3(x, .42, .95), 2.75, .11, .11)
	# kopuła dowódcy z karabinem, właz ładowniczego, celownik, reflektor, antena
	pion([[.26, .001, ZC], [.24, .2, ZC], [.18, .25, ZC], [.0, .28, ZC]], Vector3(.36, .6, -.3), 14); for i in 5: var a := i * TAU / 5; klocek(Vector3(.36 + sin(a) * .23, .74, -.3 + cos(a) * .23), Vector3(.1, .08, .05), "2c5566", Basis(Vector3.UP, a))
	pion([[.1, .001, ZC], [.09, .2, ZC], [.0, .22, ZC]], Vector3(-.36, .62, -.3), 12); klocek(Vector3(.36, .98, .0), Vector3(.1, .12, .5), CZE); pret(Vector3(.36, 1.0, .2), Vector3(.36, 1.12, .95), .026, CZE, 5); klocek(Vector3(.5, .96, .0), Vector3(.12, .14, .22), ZI)
	klocek(Vector3(-.36, .72, .42), Vector3(.24, .2, .26), ZC); klocek(Vector3(-.36, .73, .56), Vector3(.17, .12, .02), "2c5566"); toczone([[.09, .001, "8c3527"], [.09, .12, "8c3527"], [.09, .15, CZE], [-.09, .13, CZE], [-.09, .001, CZE]], Vector3(.42, .55, .86), 12); pret(Vector3(-.62, .5, -.9), Vector3(-.68, 1.8, -1.05), .013, CZE, 4)
func tank() -> void:
	tank_kadlub(); zapisz("f_tank"); wieza_t(); zapisz("f_tank_t"); wieza_t(); zapisz("f_bunker_t")
	# ciężki czołg: ciemniejszy, dwie armaty, ekrany kratowe i wyrzutnie na wieży
	tank_kadlub(ZC); for s in [1, -1]:
		for i in 5: klocek(Vector3(s * 1.5, .98, 1.5 - i * .75), Vector3(.1, .34, .66), ZI if i % 2 else ZJ)
		for i in 4: if s > 0: pret(Vector3(1.0, .66 + i * .16, -2.72), Vector3(-1.0, .66 + i * .16, -2.72), .02, CZE, 4)
		klocek(Vector3(s * .5, 1.1, 1.75), Vector3(.12, .3, .04), CR, Basis(Vector3.RIGHT, -.9))
	zapisz("f_boss"); wieza_t("5c6e42", true)
	for s in [1, -1]:
		klocek(Vector3(s * 1.05, .62, -.2), Vector3(.16, .16, .3), CZE); tf = Transform3D(Basis(Vector3.RIGHT, -.2), Vector3(s * 1.2, .74, -.15)); klocek(Vector3.ZERO, Vector3(.34, .36, 1.0), ZI); for i in 4: toczone([[.53, .001, CR], [.51, .06, CR], [.505, .07, CZE]], Vector3((i % 2 - .5) * .16, (i / 2 - .5) * .16, 0), 8)
		tf = Transform3D.IDENTITY; klocek(Vector3(s * .55, .67, -.7), Vector3(.1, .02, .5), CR)
	zapisz("f_boss_t")
func sam() -> void:
	kadlub_g(1.02, 2.2, 1.24, 1.7); klocek(Vector3(0, 1.3, 1.25), Vector3(1.5, .16, .6), ZC); tafla([Vector3(.62, .98, 1.965), Vector3(-.62, .98, 1.965), Vector3(-.6, 1.22, 1.735), Vector3(.6, 1.22, 1.735)], Vector3(0, .5, 1), .035, ZC)
	for i in 4: klocek(Vector3(0, 1.26, -1.3 - i * .2), Vector3(1.2, .05, .1), CZE)
	for s in [1, -1]: skrzynka(Vector3(s * 1.1, 1.08, .2), Vector3(.4, .24, 1.4), ZC); klocek(Vector3(s * .6, .7, -2.2), Vector3(.12, .1, .06), CR)
	zapisz("f_sam")
	# obrotnica z czterema rakietami i radarem
	pion([[.3, .66, ZJ], [.24, .74, ZJ], [.0, .78, ZC]], Vector3.ZERO, 18); bok([[.55, .28, .4], [.35, .85, .34], [-.6, .95, .34], [-.8, .28, .4]], ZI)
	for s in [1, -1]:
		pret(Vector3(s * .36, .7, -.3), Vector3(s * .62, .7, -.3), .09, ME); for y in [0.0, .44]:
			tf = Transform3D(Basis(Vector3.RIGHT, -.5), Vector3(s * .58, .74 + y, -.05)); klocek(Vector3(0, -.17, -.1), Vector3(.1, .08, 1.9), CZE); toczone([[1.32, .001, CR], [1.2, .05, CR], [.98, .12, CR], [.94, .14, "e4e2d6"], [.3, .14, "e4e2d6"], [.27, .145, CZE], [.22, .14, "cfcdbf"], [-1.0, .14, "cfcdbf"], [-1.02, .001, CZE]], Vector3.ZERO, 12)
			for i in 4: tf = Transform3D(Basis(Vector3.RIGHT, -.5), Vector3(s * .58, .74 + y, -.05)) * Transform3D(Basis(Vector3.BACK, PI / 4 + i * PI / 2), Vector3.ZERO); klocek(Vector3(.21, 0, -.82), Vector3(.16, .015, .28), "8b8d82"); klocek(Vector3(.19, 0, .1), Vector3(.12, .015, .3), "8b8d82")
			tf = Transform3D.IDENTITY
	pret(Vector3(0, .9, -.6), Vector3(0, 1.5, -.72), .06, ME); tf = Transform3D(Basis(Vector3.RIGHT, -.15), Vector3(0, 1.72, -.7)); klocek(Vector3.ZERO, Vector3(.95, .5, .1), ZC); klocek(Vector3(0, 0, .06), Vector3(.88, .43, .03), "a9b08c"); for i in 5: klocek(Vector3(-.34 + i * .17, 0, .08), Vector3(.02, .43, .02), ZC)
	tf = Transform3D.IDENTITY; toczone([[.1, .001, "2c3a30"], [.06, .15, "2c3a30"], [.0, .2, ZJ], [-.1, .15, ZC]], Vector3(0, .68, .55), 14); zapisz("f_sam_t")
func zsu() -> void:
	kadlub_g(1.06, 2.3, 1.16, 1.5); for i in 4: klocek(Vector3(0, 1.18, -1.4 - i * .2), Vector3(1.3, .05, .1), CZE)
	for s in [1, -1]: skrzynka(Vector3(s * 1.15, 1.04, .1), Vector3(.4, .2, 1.3), ZC); klocek(Vector3(s * .6, .66, -2.3), Vector3(.12, .1, .06), CR); klocek(Vector3(s * .4, 1.0, 1.8), Vector3(.3, .06, .3), ZC, Basis(Vector3.RIGHT, .45))
	pion([[.06, .001, ZC], [.05, .22, ZC], [0, .24, ZC]], Vector3(-.4, 1.16, 1.15), 12); zapisz("f_zsu")
	loftz([[1.05, [Vector2(.7, .0), Vector2(.72, .45), Vector2(.5, .62), Vector2(-.5, .62), Vector2(-.72, .45), Vector2(-.7, .0)]], [.5, [Vector2(1.1, .0), Vector2(1.12, .55), Vector2(.85, .84), Vector2(-.85, .84), Vector2(-1.12, .55), Vector2(-1.1, .0)]], [-.95, [Vector2(1.12, .0), Vector2(1.14, .55), Vector2(.85, .86), Vector2(-.85, .86), Vector2(-1.14, .55), Vector2(-1.12, .0)]], [-1.2, [Vector2(.95, .0), Vector2(.98, .5), Vector2(.75, .76), Vector2(-.75, .76), Vector2(-.98, .5), Vector2(-.95, .0)]]], ZJ)
	klocek(Vector3(0, .55, .85), Vector3(.95, .5, .5), ZC, Basis(Vector3.RIGHT, -.45))
	for x in [-.34, -.13, .13, .34]: tf = Transform3D(Basis(Vector3.RIGHT, -.45), Vector3(x, .62, .8)); toczone([[1.62, .025, "0e0f0d"], [1.62, .062, CZE], [1.42, .055, CZE], [1.4, .036, CZE], [.75, .04, CZE], [.73, .062, ME], [.0, .066, ME]], Vector3.ZERO, 8)
	tf = Transform3D.IDENTITY
	for s in [1, -1]: skrzynka(Vector3(s * 1.05, .3, .15), Vector3(.24, .4, .8), ZI)
	pion([[.1, .001, ZC], [.09, .22, ZC], [0, .24, ZC]], Vector3(.42, .84, .0), 12); klocek(Vector3(-.4, .92, .1), Vector3(.26, .18, .3), ZC); klocek(Vector3(-.4, .93, .26), Vector3(.2, .11, .02), "2c5566"); pret(Vector3(0, .8, -.9), Vector3(0, 1.34, -.95), .07, ME)
	tf = Transform3D(Basis(Vector3.RIGHT, -.3), Vector3(0, 1.55, -.9)); toczone([[.2, .001, ME], [.2, .03, ME], [.02, .04, "a9b08c"], [.05, .3, "a9b08c"], [.14, .52, "a9b08c"], [.14, .56, ZC], [.0, .3, ZC], [-.08, .1, ZC], [-.08, .001, ZC]], Vector3.ZERO, 18); tf = Transform3D.IDENTITY; zapisz("f_zsu_t")
func grad() -> void:
	szoferka(2.88, .98, 2.3); podwozie_c(-.2, [1.9, -.75, -1.9], .47, .92); klocek(Vector3(0, .92, -1.0), Vector3(1.96, .14, 3.7), ZC)
	for s in [1, -1]: bok([[-.05, .9, .17], [-.15, 1.02, .17], [-2.5, 1.02, .17], [-2.6, .9, .17]], ZC, Vector3(s * .95, .05, 0)); skrzynka(Vector3(s * .86, .66, .5), Vector3(.3, .4, .7), ZI); klocek(Vector3(s * .8, .4, -2.7), Vector3(.12, .7, .12), ME); klocek(Vector3(s * .8, .06, -2.7), Vector3(.34, .06, .34), CZE); klocek(Vector3(s * .6, .8, -2.86), Vector3(.12, .1, .05), CR)
	toczone([[.1, .001, ME], [.08, .2, ZI], [.1, .24, GU], [.1, .38, GU], [-.1, .38, GU], [-.1, .001, GU]], Vector3(0, 1.4, 1.1), 14); zapisz("f_grad")
	pion([[.14, .55, ZC], [.06, .68, ZC], [-.08, .72, CZE]], Vector3.ZERO, 16); for s in [1, -1]: bok([[.4, .1, .06], [.3, .75, .06], [-.35, .75, .06], [-.6, .1, .06]], ZI, Vector3(s * .5, 0, 0))
	tf = Transform3D(Basis(Vector3.RIGHT, -.5), Vector3(0, 1.08, .1)); klocek(Vector3(0, -.36, -.1), Vector3(1.6, .1, 2.0), ZC); rury(8, 4, .235, .2, .098, 3.0, ZJ, "")
	for z in [-1.0, .15, 1.2]: for q in [[0, .43, 1.98, .06], [0, -.43, 1.98, .06]]: klocek(Vector3(q[0], q[1], z), Vector3(q[2], q[3], .12), ZC); 
	for z in [-1.0, .15, 1.2]: for s in [1, -1]: klocek(Vector3(s * .98, 0, z), Vector3(.06, .9, .12), ZC)
	tf = Transform3D.IDENTITY; zapisz("f_grad_t")
func tos() -> void:
	kadlub_g(1.22, 2.65, 1.24, 1.75); for i in 3: for j in 6: klocek(Vector3((j - 2.5) * .3, .92 + i * .11, 2.42 - i * .3), Vector3(.27, .09, .27), ZI if (i + j) % 2 else ZC, Basis(Vector3.RIGHT, .4))
	for i in 4: klocek(Vector3(0, 1.26, -1.8 - i * .2), Vector3(1.5, .05, .1), CZE)
	for s in [1, -1]: skrzynka(Vector3(s * 1.32, 1.08, .2), Vector3(.42, .22, 1.7), ZC); klocek(Vector3(s * .9, .5, -2.72), Vector3(.16, .8, .16), ME); klocek(Vector3(s * .9, .1, -2.75), Vector3(.4, .08, .3), CZE); klocek(Vector3(s * .5, .8, -2.66), Vector3(.12, .1, .05), CR)
	pion([[.06, .001, ZC], [.05, .24, ZC], [0, .26, ZC]], Vector3(0, 1.24, 1.4), 12); zapisz("f_tos")
	pion([[.2, .8, ZC], [.1, .95, ZC], [-.06, 1.0, CZE]], Vector3.ZERO, 18); for s in [1, -1]: bok([[.55, .15, .08], [.35, .95, .08], [-.4, .95, .08], [-.75, .15, .08]], ZI, Vector3(s * .7, 0, 0)); pret(Vector3(s * .45, .3, .75), Vector3(s * .45, 1.05, 1.0), .07, ME)
	tf = Transform3D(Basis(Vector3.RIGHT, -.42), Vector3(0, 1.3, .05)); klocek(Vector3(0, 0, -.12), Vector3(2.5, 1.2, 2.7), ZJ); klocek(Vector3(0, .63, -.1), Vector3(2.3, .08, 2.4), ZI)
	for z in [-1.2, -.2, .8]: klocek(Vector3(0, 0, z), Vector3(2.6, 1.3, .1), ZC)
	klocek(Vector3(0, 0, 1.24), Vector3(2.6, 1.3, .1), ZC); for i in 8: for j in 3: toczone([[.1, .001, CR if (i + j) % 3 == 0 else "0e0f0d"], [.06, .09, CR if (i + j) % 3 == 0 else "0e0f0d"], [.12, .1, CZE], [.12, .135, ZJ], [-.05, .135, ZJ]], Vector3((i - 3.5) * .305, (j - 1) * .38, 1.24), 9)
	tf = Transform3D.IDENTITY; klocek(Vector3(-1.0, .6, .5), Vector3(.24, .3, .4), ZC); klocek(Vector3(-1.0, .6, .71), Vector3(.17, .17, .02), "2c5566"); zapisz("f_tos_t")
func shore() -> void:
	# czteroosiowy ciągnik z dwiema wąskimi kabinami i silnikiem pośrodku
	for s in [1, -1]:
		bok([[2.86, .7, .36], [2.9, 1.3, .36], [2.6, 2.05, .33], [1.6, 2.1, .33], [1.5, .7, .36]], ZI, Vector3(s * .66, 0, 0)); tafla([Vector3(s * .66 + .3, 1.36, 2.895), Vector3(s * .66 - .3, 1.36, 2.895), Vector3(s * .66 - .27, 1.98, 2.645), Vector3(s * .66 + .27, 1.98, 2.645)], Vector3(0, .3, 1), .035, ZC); tafla([Vector3(s * 1.035, 1.36, 2.7), Vector3(s * 1.035, 1.36, 1.8), Vector3(s * 1.01, 1.95, 1.8), Vector3(s * 1.01, 1.95, 2.5)], Vector3(s, 0, 0), .04, ZC); lampa(Vector3(s * .72, .98, 2.92), .11)
		for z in [2.05, .85, -1.0, -2.2]: kolko(Vector3(s * .95, .47, z), .47, .36, s)
		bok([[1.4, .95, .2], [1.3, 1.05, .2], [-2.7, 1.05, .2], [-2.8, .95, .2]], ZC, Vector3(s * .98, .0, 0)); klocek(Vector3(s * 1.4, .55, -2.6), Vector3(.6, .14, .16), ME); klocek(Vector3(s * 1.55, .3, -2.6), Vector3(.14, .6, .14), ME); klocek(Vector3(s * 1.52, .05, -2.6), Vector3(.18, .1, .5), CZE); toczone([[.45, .001, ZC], [.45, .22, ZC], [-.45, .22, ZC], [-.45, .001, ZC]], Vector3(s * .9, .6, -.1), 10)
	klocek(Vector3(0, .8, .0), Vector3(1.2, .3, 5.6), CZE); bok([[2.6, .7, .3], [2.55, 1.4, .3], [1.5, 1.5, .3], [1.5, .7, .3]], ZC); for i in 5: klocek(Vector3(0, .85 + i * .1, 2.6), Vector3(.5, .04, .04), CZE)
	klocek(Vector3(0, 1.1, -.9), Vector3(1.9, .24, 3.7), ZI); klocek(Vector3(0, .58, 2.9), Vector3(2.0, .22, .14), CZE); gw(Vector3(1.035, 1.05, 2.2), .15); skrzynka(Vector3(.55, 1.36, .6), Vector3(.6, .3, .8), ZC); zapisz("f_shore")
	pion([[.2, .6, ZC], [-.1, .7, ZC]], Vector3.ZERO, 14); for s in [1, -1]: pret(Vector3(s * .35, .1, .7), Vector3(s * .35, .95, 1.1), .08, ME)
	tf = Transform3D(Basis(Vector3.RIGHT, -.55), Vector3(0, .98, .3)); klocek(Vector3(0, -.62, -.1), Vector3(1.3, .12, 3.0), CZE)
	for s in [1, -1]: for y in [-.29, .29]:
		var o := Vector3(s * .33, y, .05); toczone([[1.76, .001, CR], [1.76, .2, CR], [1.74, .25, CZE], [1.7, .3, ZJ], [.6, .3, ZJ], [.6, .325, ZC], [.5, .325, ZC], [.5, .3, ZJ], [-.8, .3, ZJ], [-.8, .325, ZC], [-.9, .325, ZC], [-.9, .3, ZJ], [-1.7, .3, ZJ], [-1.74, .24, CZE], [-1.74, .001, CZE]], o, 14)
	tf = Transform3D.IDENTITY; zapisz("f_shore_t")
func aa() -> void:
	for id in ["aa", "flak"]:
		for w in 2: for i in 9 - w: # worki z piaskiem w dwóch warstwach, przerwa z tyłu
			var a := -2.45 + (i + w * .5) * 4.9 / 8; var o := Vector3(sin(a) * 1.72, .2 + w * .3, cos(a) * 1.72); toczone([[.42, .001, "b59a68"], [.38, .12, "b59a68"], [.24, .18, "c4a976" if (i + w) % 2 else "b89d6b"], [-.24, .18, "c4a976" if (i + w) % 2 else "b89d6b"], [-.38, .12, "b59a68"], [-.42, .001, "b59a68"]], o, 8, Vector3(1.25, .95, 1), Basis(Vector3.UP, a + PI / 2))
		pion([[.03, .001, "8e7a52"], [.03, 1.5, "8e7a52"]], Vector3.ZERO, 16); for i in 3: var a := i * TAU / 3 + .5; pret(Vector3(0, .2, 0), Vector3(sin(a) * 1.05, .08, cos(a) * 1.05), .06, ZC, 6); pion([[.1, .16, CZE], [.03, .18, CZE]], Vector3(sin(a) * 1.05, 0, cos(a) * 1.05), 8)
		pion([[.55, .24, ZC], [.2, .34, ZC], [.1, .4, ZC]], Vector3.ZERO, 12); skrzynka(Vector3(-.95, .2, -.7), Vector3(.5, .3, .34), "5a6540"); skrzynka(Vector3(.9, .2, -.85), Vector3(.5, .3, .34), "5a6540"); zapisz("f_" + id)
		# podwójnie sprzężone działko z celowniczym
		pion([[.16, .3, ZI], [.0, .36, ZI]], Vector3.ZERO, 12); for s in [1, -1]: bok([[.3, .1, .05], [.22, .72, .05], [-.12, .72, .05], [-.35, .1, .05]], ZI, Vector3(s * .22, 0, 0)); skrzynka(Vector3(s * .52, .58, .02), Vector3(.28, .34, .5), ZC)
		for s in [1, -1]: tf = Transform3D(Basis(Vector3.RIGHT, -.55), Vector3(s * .2, .66, -.05)); klocek(Vector3(0, 0, .05), Vector3(.18, .2, .8), CZE); toczone([[2.2, .03, "0e0f0d"], [2.2, .075, CZE], [1.92, .06, CZE], [1.9, .038, CZE], [1.05, .045, CZE], [1.0, .07, ME], [.4, .075, ME]], Vector3.ZERO, 8)
		tf = Transform3D.IDENTITY; for s in [1, -1]: klocek(Vector3(s * .5, .62, .42), Vector3(.42, .62, .04), ZJ, Basis(Vector3.UP, s * .25) * Basis(Vector3.RIGHT, -.25))
		klocek(Vector3(0, .22, -.5), Vector3(.36, .06, .34), CZE); zolnierz(Vector3(0, .26, -.5)); toczone([[.02, .1, CZE], [.02, .12, CZE], [-.02, .12, CZE], [-.02, .1, CZE]], Vector3(0, .98, .2), 10); zapisz("f_%s_t" % id)

# ---------- śmigłowiec szturmowy ----------
func hind_kadlub() -> void:
	const A := "556a3a"; const B := "3b4c2a"; const C := "7f9158"
	var T := [[3.75, -.42, .1, .1, .1, 2], [3.6, -.42, .28, .22, .24, 2.4], [3.1, -.38, .48, .36, .42, 2.6], [2.3, -.28, .58, .5, .6, 3], [1.4, -.12, .68, .7, .8, 3.2], [.3, .0, .76, .82, .94, 3.4], [-1.2, .02, .76, .84, .92, 3.4], [-2.0, .12, .62, .72, .72, 3], [-2.8, .28, .42, .5, .46, 2.5], [-4.2, .4, .28, .32, .3, 2.2], [-6.0, .52, .18, .2, .18, 2], [-6.4, .55, .07, .08, .08, 2]]
	bryla(T, func(z, st): return C if st < -50 else B if fposmod(z * 1.3 + st * .02, 2.2) < .8 else A, Vector3.ZERO, .2) # łaty kamuflażu
	# dwie kopuły kabin jedna za drugą
	for q in [[2.62, .1, .44, .52], [1.36, .52, .5, .56]]:
		var o := Vector3(0, q[1], q[0]); pion([[.02, q[2] + .05, B], [-.16, q[2] + .09, B]], o, 18, Vector3(1, 1.2, 1)); var p := []; for i in 7: var a := PI / 2 * i / 6; p.append([sin(PI / 2 - a) * q[3], maxf(cos(PI / 2 - a) * q[2], .001), "szklo"]); 
		pion(p, o, 18, Vector3(1, 1.2, 1)); klocek(o + Vector3(0, q[3] * .5, q[2] * .55), Vector3(.035, q[3] * .95, .04), B, Basis(Vector3.RIGHT, -.55))
	var S := [[1.1, .95, .3, .18, .3, 2.6], [.8, 1.0, .52, .36, .4, 3], [-.4, 1.02, .56, .48, .4, 3], [-1.6, .98, .5, .42, .4, 3], [-2.4, .8, .3, .22, .3, 2.4], [-2.8, .72, .1, .08, .1, 2]]
	bryla(S, B, Vector3.ZERO, .25); for s in [1, -1]: toczone([[.12, .001, ME], [.02, .12, ME], [.02, .2, "0e0f0d"], [.06, .24, C], [-.3, .27, B]], Vector3(s * .3, 1.12, 1.0), 14); toczone([[.2, .16, B], [-.1, .2, ME], [-.12, .14, "0e0f0d"]], Vector3(s * .62, 1.05, -1.7), 12, Vector3.ONE, Basis(Vector3.UP, s * 1.9 + PI))
	maszt(Vector3(0, 1.95, -.3), 1.45, .12, B)
	pletwa([[.5, -5.2, 1.1, .12], [1.0, -5.6, .9, .11], [2.3, -6.35, .6, .07], [2.42, -6.5, .4, .04]], func(i, j, _g): return B if j > 6 or i == 2 else A); poziomy([[.1, .56, -5.0, .62, .06], [1.3, .6, -5.1, .5, .04]], func(_i, j, _g): return A if j < 6 else B)
	tf = Transform3D(Basis(Vector3.RIGHT, .6), Vector3(.24, 1.8, -6.35)); for e in [0, PI / 2]: klocek(Vector3.ZERO, Vector3(.04, 1.7, .16), CZE, Basis(Vector3.RIGHT, e))
	tf = Transform3D.IDENTITY; toczone([[.1, .08, ME], [-.12, .09, ME]], Vector3(.18, 1.8, -6.35), 8, Vector3.ONE, Basis(Vector3.UP, PI / 2)); gw(Vector3(.79, .0, -.9), .24)
	for i in 3: naklejka(T, .75 - i * .62, .42 - i * .62, 4, 24, CZE, .012)
	for s in [1, -1]: # skrzydełka opadające ku końcom, zasobniki i pociski
		plat([[Vector3(s * .6, .3, .1), 1.1, .15, Vector3.UP], [Vector3(s * 2.36, -.12, -.12), .75, .09, Vector3.UP]], func(_i, j, _g): return C if j < 2 else A if j < 6 else B, 1.0)
		for q in [[1.3, -.28], [1.95, -.42]]: klocek(Vector3(s * q[0], q[1] + .3, -.45), Vector3(.07, .24, .5), CZE); toczone([[.7, .001, CZE], [.7, .22, CZE], [.68, .25, C], [-.4, .25, B], [-.75, .14, CZE], [-.75, .001, CZE]], Vector3(s * q[0], q[1], -.35), 14); for i in 6: var a := TAU * i / 6; toczone([[.06, .001, CR], [0, .045, CR]], Vector3(s * q[0] + cos(a) * .14, q[1] + sin(a) * .14, .35), 6)
		klocek(Vector3(s * 2.36, -.3, -.45), Vector3(.06, .4, .7), B); pocisk(Vector3(s * 2.36, -.52, -.35), .07, 1.2, "8b8d82", CR)
		pret(Vector3(s * .62, -.7, -.7), Vector3(s * .82, -1.1, -.8), .06, ME, 6); kolko(Vector3(s * .88, -1.1, -.8), .26, .16, s, B)
	pret(Vector3(0, -.7, 2.4), Vector3(0, -1.1, 2.5), .05, ME, 6); for s in [1, -1]: kolko(Vector3(s * .12, -1.15, 2.5), .2, .12, s, B)
	pion([[.1, .2, CZE], [-.1, .18, CZE], [-.16, .1, CZE]], Vector3(0, -.76, 3.15), 12); for i in 4: var a := i * PI / 2; pret(Vector3(cos(a) * .035, -.8 + sin(a) * .035, 3.3), Vector3(cos(a) * .035, -.82 + sin(a) * .035, 4.12), .02, CZE, 4)
	pret(Vector3(.3, -.2, 3.3), Vector3(.3, -.16, 4.0), .018, CZE, 4); swiatla(2.4, -.1, -.3)
func hind() -> void:
	hind_kadlub(); zapisz("f_hind"); piasta(.26, CZE); lopaty(5, 4.1, .34, .24, .08, "d8b04a", .5); zapisz("f_hind_t")
	# lądowisko z hangarem, beczkami i zaparkowanym śmigłowcem
	klocek(Vector3(0, .08, 0), Vector3(9, .16, 9), "6d7466"); for i in 3: for j in 3: if (i + j) % 2: klocek(Vector3((i - 1) * 3, .165, (j - 1) * 3), Vector3(2.96, .02, 2.96), "757c6d")
	var t := []; var P := func(w: float, r: float) -> Vector3: return Vector3(1.6 + cos(w) * r, .2, 1.4 + sin(w) * r)
	for i in 28: var a := TAU * i / 28; var b := TAU * (i + 1) / 28; t.append([P.call(a, 2.6), P.call(a, 2.95), P.call(b, 2.95), "e6dfb8"]); t.append([P.call(a, 2.6), P.call(b, 2.95), P.call(b, 2.6), "e6dfb8"])
	latka(t, Vector3.UP); for q in [[.9, .35, 2.2], [2.3, .35, 2.2], [1.6, 1.2, .35]]: klocek(Vector3(q[0], .19, 1.4), Vector3(q[1], .02, q[2]), "e6dfb8")
	var sek := []
	for i in 9:
		var l := []; for j in 11: var a := PI * j / 10; var h := .04 if i % 2 else .0; l.append(Vector2(-1.9 + cos(a) * (2.15 - h), .1 + pow(sin(a), .8) * (2.4 - h)))
		sek.append([-1.4 - i * .35, l])
	loftz(sek, func(i, j): return ZI if (i + j) % 3 else ZC); klocek(Vector3(-1.9, .95, -1.37), Vector3(2.7, 1.7, .06), "14150f"); for s in [1, -1]: klocek(Vector3(-1.9 + s * 1.42, .95, -1.33), Vector3(.18, 1.8, .12), ZJ)
	klocek(Vector3(-1.9, 1.85, -1.33), Vector3(3.0, .16, .12), ZJ); for q in [[3.4, -3.3, CR], [2.6, -3.6, CR], [3.5, -2.4, ZO], [3.0, -2.9, "5a6540"]]: pion([[.95, .001, q[2]], [.95, .34, q[2]], [.68, .34, q[2]], [.66, .37, q[2]], [.62, .34, q[2]], [.34, .34, q[2]], [.32, .37, q[2]], [.28, .34, q[2]], [0, .34, q[2]]], Vector3(q[0], .16, q[1]), 12)
	var b := tr.size(); var bs := szklo.size(); mniej = .6; hind_kadlub(); for i in 5: klocek(Vector3(sin(i * TAU / 5) * 2.1, 2.0, -.3 + cos(i * TAU / 5) * 2.1), Vector3(.32, .05, 3.7), CZE, Basis(Vector3.UP, i * TAU / 5))
	mniej = 1.0; var M := Transform3D(Basis(Vector3.UP, .6).scaled(Vector3.ONE * .62), Vector3(1.6, 1.02, 1.2)); var N := Basis(Vector3.UP, .6); for q in tr.slice(b) + szklo.slice(bs): for j in 3: q[j] = M * q[j]; q[3][j] = N * q[3][j]
	zapisz("f_hbase")

# ---------- działa twierdzy i bossowie ----------
func forteca() -> void:
	pion([[.55, .8, ZC], [.4, .95, ZC], [-.2, 1.1, ZC]], Vector3(0, 0, 0), 20); loftz([[.95, [Vector2(.75, .5), Vector2(.7, 1.15), Vector2(.45, 1.35), Vector2(-.45, 1.35), Vector2(-.7, 1.15), Vector2(-.75, .5)]], [-.7, [Vector2(.95, .5), Vector2(.92, 1.25), Vector2(.65, 1.55), Vector2(-.65, 1.55), Vector2(-.92, 1.25), Vector2(-.95, .5)]], [-1.05, [Vector2(.8, .5), Vector2(.75, 1.1), Vector2(.5, 1.35), Vector2(-.5, 1.35), Vector2(-.75, 1.1), Vector2(-.8, .5)]]], ZJ)
	for s in [1, -1]:
		tf = Transform3D(Basis(Vector3.RIGHT, -.5), Vector3(s * .45, 1.1, .45)); klocek(Vector3(0, 0, .0), Vector3(.34, .34, .8), ZC); toczone([[2.05, .05, "0e0f0d"], [2.05, .14, CZE], [1.75, .14, CZE], [1.72, .085, CZE], [.95, .095, CZE], [.92, .13, ME], [.3, .14, ME]], Vector3.ZERO, 10); tf = Transform3D.IDENTITY; skrzynka(Vector3(s * 1.0, .85, -.2), Vector3(.24, .5, .8), ZI)
	tafla([Vector3(.32, 1.42, .33), Vector3(-.32, 1.42, .33), Vector3(-.3, 1.75, .1), Vector3(.3, 1.75, .1)], Vector3(0, .4, 1), .035, ZC); klocek(Vector3(0, 1.6, -.2), Vector3(.7, .34, .55), ZC); pret(Vector3(.5, 1.4, -.8), Vector3(.5, 2.05, -.85), .015, CZE, 4); zapisz("f_fgun_t")
	pion([[.5, .75, ZC], [.35, .88, ZC], [-.2, 1.0, ZC]], Vector3.ZERO, 20); for s in [1, -1]: bok([[.5, .4, .09], [.3, 1.55, .09], [-.3, 1.55, .09], [-.6, .4, .09]], ZI, Vector3(s * .5, 0, 0))
	tf = Transform3D(Basis(Vector3.RIGHT, -.6), Vector3(0, 1.6, 0)); wyrzutnia(4, 2, 2.4, 1.15, 2.1); tf = Transform3D.IDENTITY; zapisz("f_frak_t")
func wyrzutnia(kol: int, wie: int, w: float, h: float, l: float, a := ZJ, b := ZC) -> void: # skrzynia z okrągłymi wylotami, z przodem w +z
	klocek(Vector3.ZERO, Vector3(w, h, l), a); klocek(Vector3(0, h / 2 + .02, 0), Vector3(w * .92, .06, l * .85), b); for z in [-.42, .08, .5]: klocek(Vector3(0, 0, z * l), Vector3(w + .1, h + .1, .1), b)
	var r := minf(w / kol, h / wie) * .36; for i in kol: for j in wie: toczone([[.16, .001, CR], [.05, r * .7, CR], [.05, r * .75, "0e0f0d"], [.12, r * .85, CZE], [.12, r * 1.15, a], [-.04, r * 1.15, a]], Vector3((i + .5) * w / kol - w / 2, (j + .5) * h / wie - h / 2, l / 2), 9)
const KA := "5d6871"; const KB := "3d464f"; const KC := "9aa4aa"
func mega() -> void:
	var T := [[7.3, -.7, .2, .2, .2, 2.4], [7.0, -.66, .6, .42, .42, 2.8], [6.2, -.45, 1.15, .85, .95, 3.2], [5.0, -.15, 1.6, 1.3, 1.4, 3.6], [3.4, .0, 1.85, 1.5, 1.7, 4], [-3.6, .0, 1.85, 1.6, 1.7, 4], [-5.2, .2, 1.45, 1.3, 1.4, 3.6], [-6.6, .4, .9, .85, .9, 3], [-7.7, .55, .35, .4, .4, 2.6]]
	bryla(T, func(z, st): return KB if st < -40 else KA if fposmod(z, 2.4) > .1 else KB, Vector3.ZERO, .4)
	for q in [[6.35, 5.2, 30, 86], [5.0, 3.8, 34, 60]]: szyba(T, q[0], q[1], q[2], q[3]) # okna mostka
	for z in [2.6, .8, -1.0, -2.8]: naklejka(T, z, z - 1.4, -28, 26, KC, .015); naklejka(T, z - .08, z - 1.32, -25, 23, KA, .03)
	for s in [1, -1]: naklejka(T, 1.9, -2.6, 30, 33, CR, .03)
	var S := [[3.2, 1.6, .5, .3, .3, 3], [2.8, 1.65, .95, .6, .4, 3.6], [-3.0, 1.65, .95, .7, .4, 3.6], [-4.0, 1.5, .5, .35, .4, 3]]
	bryla(S, KB, Vector3.ZERO, .5); for i in 6: klocek(Vector3(0, 2.36, 1.8 - i * .75), Vector3(1.2, .06, .4), "1a1e21"); klocek(Vector3(0, 2.38, 1.8 - i * .75), Vector3(1.05, .05, .1), "ff7a3c")
	for s in [1, -1]: toczone([[.3, .001, "ff8a48"], [.3, .3, "ff8a48"], [.0, .38, "1a1e21"], [-.1, .42, KC], [.6, .46, KB]], Vector3(s * .55, 1.75, -4.1), 14, Vector3.ONE, Basis(Vector3.UP, PI)); pletwa([[1.0, -5.9, 1.9, .2], [2.4, -6.7, 1.3, .14], [3.6, -7.2, .8, .06]], func(i, j, _g): return CR if i == 1 and j < 6 else KB, s * .5, s * .35)
	plat([[Vector3(-2.3, 1.25, -6.4), 1.1, .14, Vector3.UP], [Vector3(2.3, 1.25, -6.4), 1.1, .14, Vector3.UP]], func(_i, _j, _g): return KB, 1.0)
	# cztery ramiona i osłonięte wirniki
	for s in [1, -1]: for z in [4.8, -4.4]:
		var o := Vector3(s * 6.6, 1.0, z); plat([[Vector3(s * 1.4, .55, z * .72 + .95), 1.9, .5, Vector3.UP], [Vector3(s * 4.1, .85, z * .95 + .65), 1.3, .34, Vector3.UP]], func(_i, j, _g): return KC if j < 2 else KA if j < 6 else KB, 1.0)
		pion([[.52, 2.62, KC], [.56, 2.78, KA], [.42, 2.98, KA], [-.05, 3.03, KB], [-.32, 2.9, KB], [-.36, 2.72, KB], [-.3, 2.62, "23282c"], [.52, 2.62, "23282c"]], o, 36); for i in 12: var a := TAU * i / 12; klocek(o + Vector3(cos(a) * 3.02, .1, sin(a) * 3.02), Vector3(.06, .34, .5), CR if i % 3 == 0 else KC, Basis(Vector3.UP, -a))
		for i in 3: pret(o + Vector3(cos(i * PI / 3), 0, sin(i * PI / 3)) * 2.65 + Vector3(0, -.24, 0), o - Vector3(cos(i * PI / 3), 0, sin(i * PI / 3)) * 2.65 + Vector3(0, -.24, 0), .1, KB, 6)
		pion([[.05, .3, ME], [-.05, .5, KB], [-.6, .55, KB], [-.85, .3, KB], [-.95, .001, KB]], o, 14); kula(o + Vector3(s * 3.05, .1, 0), .12, "ff5040", 8)
	# uzbrojenie: wyrzutnie na pylonach, ciężkie pociski pod kadłubem, podwójne działka
	for s in [1, -1]:
		plat([[Vector3(s * 1.5, -.5, 1.1), 1.9, .3, Vector3.UP], [Vector3(s * 3.9, -.62, .9), 1.5, .2, Vector3.UP]], func(_i, j, _g): return KC if j < 2 else KA, 1.0)
		tf = Transform3D(Basis.IDENTITY, Vector3(s * 3.3, -1.25, .3)); wyrzutnia(4, 3, 1.7, 1.15, 2.6, KA, KB); tf = Transform3D.IDENTITY; for x in [-.32, .32]: pocisk(Vector3(s * 2.1 + x, -1.98, -1.6), .17, 2.9, "d9d3bf", CR)
		pion([[.5, .5, KB], [.1, .62, KB], [-.3, .55, KB], [-.4, .3, KB]], Vector3(s * 1.2, -1.75, 3.4), 14); for x in [-.16, .16]: toczone([[2.4, .04, "0e0f0d"], [2.4, .11, CZE], [2.05, .11, CZE], [2.0, .065, CZE], [1.0, .075, CZE], [.95, .11, ME], [.3, .12, ME]], Vector3(s * 1.2 + x, -1.95, 3.4), 10)
	toczone([[.2, .001, "ff6a4a"], [.16, .22, "ff6a4a"], [.1, .32, "1a1e21"], [-.2, .36, KB]], Vector3(0, -1.05, 6.55), 16); zapisz("f_mega")
	pion([[.18, .001, ME], [.16, .2, ME], [.05, .34, KB], [-.12, .34, KB], [-.15, .001, KB]], Vector3.ZERO, 14); for i in 6: tf = Transform3D(Basis(Vector3.UP, TAU * i / 6), Vector3.ZERO); plat([[Vector3(-.3, 0, .2), .4, .09, Vector3(0, 1, .25).normalized()], [Vector3(-1.2, .02, .26), .5, .07, Vector3(0, 1, .18).normalized()], [Vector3(-2.15, .02, .24), .44, .05, Vector3(0, 1, .1).normalized()], [Vector3(-2.5, .02, .2), .36, .03, Vector3.UP]], func(k, _j, _g): return "d8b04a" if k == 2 else "24282a", 1.0)
	tf = Transform3D.IDENTITY; zapisz("rotor4")
const TA := "69735f"; const TB := "464e42"; const TC := "929b84"
func titan() -> void:
	for z in [3.9, -3.9]: for s in [1, -1]: # cztery moduły gąsienic
		var kk := [[z + 2.45, 1.25, .62], [z - 2.45, 1.25, .62], [z + 1.7, .62, .6], [z - 1.7, .62, .6]]; gasienica(s * 4.1, 2.2, kk, [z + 1.7, z + .57, z - .57, z - 1.7], .56, s, TB, .42)
		bok([[z + 3.15, 2.0, 1.22], [z + 2.5, 2.7, 1.22], [z - 2.5, 2.7, 1.22], [z - 3.15, 2.0, 1.22], [z - 2.6, 1.95, 1.22], [z + 2.6, 1.95, 1.22]], TB, Vector3(s * 4.1, 0, 0))
		for i in 4: klocek(Vector3(s * 5.4, 1.75, z + 1.75 - i * 1.17), Vector3(.14, 1.0, 1.05), TA if i % 2 else TC); klocek(Vector3(s * 5.48, 1.75, z + 1.75 - i * 1.17), Vector3(.05, .5, .26), CR)
		for i in 5: klocek(Vector3(s * 4.1, 2.72, z + 1.5 - i * .75), Vector3(2.0, .05, .08), TC)
		if z > 0: lampa(Vector3(s * 4.6, 2.32, z + 3.0), .14)
	bok([[7.1, 1.3, 2.4], [7.15, 1.9, 2.4], [5.7, 3.05, 2.75], [-6.0, 3.15, 2.75], [-6.9, 2.7, 2.5], [-7.0, 1.4, 2.5], [-6.0, .95, 2.6], [5.8, .95, 2.6]], TA)
	klocek(Vector3(0, 3.18, -.4), Vector3(5.3, .2, 9.2), TC); klocek(Vector3(0, 3.3, 3.6), Vector3(3.6, .06, .8), TB)
	for x in [-2, -1, 0, 1, 2]: klocek(Vector3(x * .95, 3.3, -5.2), Vector3(.62, .16, 2.3), "1c211b"); for i in 5: klocek(Vector3(x * .95, 3.4, -4.3 - i * .45), Vector3(.56, .05, .1), TB)
	for i in 3: for j in 7: klocek(Vector3((j - 3) * .66, 2.12 + i * .3, 6.95 - i * .4), Vector3(.6, .16, .4), TA if (i + j) % 2 else TB, Basis(Vector3.RIGHT, .65)) # płyty na przedzie
	klocek(Vector3(0, 1.6, 7.2), Vector3(4.4, .5, .16), CR); for i in 7: klocek(Vector3(-1.95 + i * .65, 1.6, 7.29), Vector3(.24, .5, .03), "1c211b", Basis(Vector3.BACK, .5))
	for s in [1, -1]:
		lampa(Vector3(s * 1.9, 2.0, 7.2), .22); lampa(Vector3(s * 1.35, 2.0, 7.2), .16); toczone([[.95, .2, "0e0f0d"], [1.0, .3, CZE], [.9, .34, CZE], [-.9, .32, TB]], Vector3(s * 1.8, 3.8, -6.3), 14, Vector3.ONE, Basis(Vector3.RIGHT, -PI / 2)); klocek(Vector3(s * 1.8, 3.4, -6.3), Vector3(.9, .4, .9), TB)
		for i in 6: pret(Vector3(s * 2.72, 3.3, 4 - i * 1.6), Vector3(s * 2.72, 3.75, 4 - i * 1.6), .03, ME, 4)
		pret(Vector3(s * 2.72, 3.75, 4), Vector3(s * 2.72, 3.75, -4), .03, ME, 4); skrzynka(Vector3(s * 2.2, 3.5, -3.2), Vector3(.7, .5, 1.2), TB); napis_t("77", Vector3(s * 2.8, 2.1, 0), .9, s)
	zapisz("f_titan")
	# wieża z działem laserowym: pierścienie chłodzące, soczewka i rdzeń
	pion([[.55, 2.3, TB], [.4, 2.6, TB], [.1, 2.7, TC], [-.15, 2.7, TB]], Vector3.ZERO, 28)
	loftz([[2.45, [Vector2(1.15, .5), Vector2(1.1, 1.25), Vector2(.75, 1.6), Vector2(-.75, 1.6), Vector2(-1.1, 1.25), Vector2(-1.15, .5)]], [1.3, [Vector2(2.0, .5), Vector2(1.95, 1.5), Vector2(1.45, 2.1), Vector2(-1.45, 2.1), Vector2(-1.95, 1.5), Vector2(-2.0, .5)]], [-1.5, [Vector2(2.05, .5), Vector2(2.0, 1.55), Vector2(1.45, 2.2), Vector2(-1.45, 2.2), Vector2(-2.0, 1.55), Vector2(-2.05, .5)]], [-2.5, [Vector2(1.4, .5), Vector2(1.35, 1.35), Vector2(1.0, 1.8), Vector2(-1.0, 1.8), Vector2(-1.35, 1.35), Vector2(-1.4, .5)]]], TA)
	for s in [1, -1]: for i in 3: klocek(Vector3(s * 2.02, 1.0, 1.0 - i * .95), Vector3(.12, .8, .85), TC if i % 2 else TB, Basis(Vector3.BACK, s * .05)); klocek(Vector3(s * 2.1, 1.0, 1.0 - i * .95), Vector3(.05, .12, .5), "ff6a4a")
	tf = Transform3D(Basis(Vector3.RIGHT, -.38), Vector3(0, 1.7, .6)); toczone([[4.98, .001, "ffd0b0"], [4.98, .3, "ff6a4a"], [4.96, .56, "ff6a4a"], [4.9, .62, "1c211b"], [5.0, .74, "1c211b"], [4.9, .84, TB], [4.1, .84, TB], [4.0, .66, TB], [.8, .74, TB], [.6, .9, TA], [-.2, .95, TA]], Vector3.ZERO, 22)
	for z in [1.3, 2.0, 2.7, 3.4]: toczone([[.17, .68, CR], [.17, .92, CR], [.1, .99, "e2543c"], [-.1, .99, "e2543c"], [-.17, .92, CR], [-.17, .68, CR]], Vector3(0, 0, z), 20)
	for s in [1, -1]: klocek(Vector3(s * 1.04, .05, 2.2), Vector3(.26, .3, 3.9), TC); rura([Vector3(s * .72, .72, .2), Vector3(s * .78, .74, 2.0), Vector3(s * .6, .62, 3.95)], .08, CZE, 6)
	tf = Transform3D.IDENTITY; klocek(Vector3(0, 2.25, -.95), Vector3(1.6, .3, 1.8), TB); for i in 4: klocek(Vector3(0, 2.42 + i * .12, -.95), Vector3(1.3 - i * .08, .06, 1.5 - i * .08), "ff6a4a" if i % 2 == 0 else "1c211b"); klocek(Vector3(0, 2.95, -.95), Vector3(1.2, .12, 1.4), TB)
	pion([[.34, .001, TB], [.32, .36, TB], [.0, .42, TB]], Vector3(1.0, 2.12, .5), 14); klocek(Vector3(-1.05, 2.4, .5), Vector3(.5, .4, .5), TB); klocek(Vector3(-1.05, 2.42, .77), Vector3(.36, .24, .03), "2c5566"); pret(Vector3(1.2, 2.1, -1.5), Vector3(1.25, 4.4, -1.7), .025, CZE, 5); pret(Vector3(-1.3, 2.1, -1.6), Vector3(-1.35, 3.6, -1.75), .025, CZE, 5); zapisz("f_titan_t")
	pion([[.32, .72, TB], [.1, .84, TB], [-.15, .88, TB]], Vector3.ZERO, 18); loftz([[.75, [Vector2(.42, .3), Vector2(.4, .8), Vector2(-.4, .8), Vector2(-.42, .3)]], [.2, [Vector2(.66, .3), Vector2(.6, 1.05), Vector2(-.6, 1.05), Vector2(-.66, .3)]], [-.7, [Vector2(.62, .3), Vector2(.55, 1.0), Vector2(-.55, 1.0), Vector2(-.62, .3)]]], TA)
	for s in [1, -1]: tf = Transform3D(Basis(Vector3.RIGHT, -.55), Vector3(s * .28, .75, .25)); toczone([[2.05, .05, "0e0f0d"], [2.05, .14, CZE], [1.75, .14, CZE], [1.7, .08, CZE], [.9, .09, CZE], [.88, .13, ME], [.1, .14, ME]], Vector3.ZERO, 10); tf = Transform3D.IDENTITY; klocek(Vector3(s * .7, .62, -.1), Vector3(.18, .5, .7), TB)
	zapisz("subgun"); pion([[.32, .72, TB], [.1, .84, TB], [-.15, .88, TB]], Vector3.ZERO, 18); for s in [1, -1]: bok([[.4, .3, .08], [.25, 1.1, .08], [-.3, 1.1, .08], [-.5, .3, .08]], TA, Vector3(s * .6, 0, 0))
	tf = Transform3D(Basis(Vector3.RIGHT, -.5), Vector3(0, 1.12, 0)); wyrzutnia(4, 3, 1.85, 1.2, 2.2, TA, TB); tf = Transform3D.IDENTITY; zapisz("subpod")
func napis_t(t: String, o: Vector3, h: float, s: int) -> void: # numer na burcie
	for i in t.length(): for j in LITERY[t[i]].size() - 1:
		var p: Array = LITERY[t[i]]; var f := func(q: Array) -> Vector3: return o + Vector3(0, (q[1] - 1) * h / 2, -s * (i * 1.5 + q[0] - t.length() * .75 + .25) * h * .42)
		var a: Vector3 = f.call(p[j]); var b: Vector3 = f.call(p[j + 1]); var u := (b - a).normalized() * h * .07; var n := Vector3(0, -u.z, u.y); a -= u; b += u; sciana([a - n, a + n, b + n, b - n], "e6e0cc", Vector3(s, 0, 0))
func _init() -> void:
	if not get_script().resource_path.ends_with("wrogowie.gd"): return
	mniej = .85; truck(); tanker(); jeep(); tank(); sam(); zsu(); grad(); tos(); shore(); aa(); hind(); mniej = 1.0; forteca(); mega(); titan(); quit()
