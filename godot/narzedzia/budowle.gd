extends "res://narzedzia/swiat.gd"
# Buduje nieruchome cele wroga: grafika/f_<id>.res i camp_open. Przód patrzy w +z, wymiary odpowiadają promieniom trafienia z dane/wspolne.txt.
# godot --headless --path godot -s narzedzia/budowle.gd [-- nazwy]
const MUR := "a9a48f"; const KHAKI := "6b7a4a"; const CIEM := "46523a"; const STAL := "7d8580"; const CZAR := "24282a"; const CZERW := "b0392a"; const ZOL := "dfa63c"
func plyta(w: float, d: float, h := .16) -> void: klocek(Vector3(0, h / 2, 0), Vector3(w, h, d), k("a39e8c", BETON)); klocek(Vector3(0, h * .3, 0), Vector3(w + .35, h * .6, d + .35), k("8b8674", BETON))
func skos(z0: float, z1: float, w0: float, w1: float, y0: float, y1: float, c: String, o := Vector3.ZERO, cofa := .0) -> void: # bryła o pochylonych ścianach: dół w0 na z0..z1, góra w1
	var a := [Vector3(-w0, y0, z0), Vector3(w0, y0, z0), Vector3(w0, y0, z1), Vector3(-w0, y0, z1)].map(func(v): return v + o); var b := [Vector3(-w1, y1, z0 - cofa), Vector3(w1, y1, z0 - cofa), Vector3(w1, y1, z1 + cofa), Vector3(-w1, y1, z1 + cofa)].map(func(v): return v + o); var t := []
	for i in 4: var j := (i + 1) % 4; t.append([a[i], b[i], b[j], c]); t.append([a[i], b[j], a[j], c])
	t.append([b[0], b[3], b[2], c]); t.append([b[0], b[2], b[1], c]); t.append([a[0], a[1], a[2], c]); t.append([a[0], a[2], a[3], c]); czesc(t)
func worek(o: Vector3, kat: float, s := 1.0) -> void: tf = Transform3D(Basis(Vector3.UP, kat), o); pion([[.26 * s, .001, "b9a878"], [.2 * s, .3 * s, "b9a878"], [.06 * s, .34 * s, "a8976a"], [0, .28 * s, "a8976a"]], Vector3.ZERO, 7, Vector3(1.5, .75, 1)); tf = Transform3D.IDENTITY
func worki(a: Vector3, b: Vector3, rz := 2) -> void: # murek z worków z piaskiem
	var n := maxi(1, roundi(a.distance_to(b) / .82)); var kat := atan2(-(b - a).z, (b - a).x)
	for r in rz: for i in n - r % 2: worek(a.lerp(b, (i + .5 + (r % 2) * .5) / n) + Vector3(0, r * .22, 0), kat + sin(i * 5.3 + r) * .1)
func siatka_plot(a: Vector3, b: Vector3, h := 1.9) -> void: # ogrodzenie: słupki, trzy druty, zasieki
	var n := maxi(1, roundi(a.distance_to(b) / 2)); for i in n + 1: var p := a.lerp(b, float(i) / n); pret(p, p + Vector3(0, h, 0), .06, "5a5f58", 5)
	for y in [.3, .75, 1.2, 1.65]: pret(a + Vector3(0, y, 0), b + Vector3(0, y, 0), .02, "8b9088", 3)
	var d := (b - a).normalized(); var m := int(a.distance_to(b) / .42); var bk := Vector3(-d.z, 0, d.x); for i in m: var p := a + d * (i + .5) * .42 + Vector3(0, h + .06, 0); pret(p - bk * .16 - d * .12 - Vector3(0, .13, 0), p + bk * .16 + d * .12 + Vector3(0, .13, 0), .02, "8b9088", 3); pret(p + bk * .16 - d * .12 - Vector3(0, .13, 0), p - bk * .16 + d * .12 + Vector3(0, .13, 0), .02, "8b9088", 3)
func beczka(o: Vector3, c := "a8452e") -> void: pion([[1.02, .001, c], [1.0, .32, c], [.98, .36, c], [.68, .35, c], [.66, .37, c], [.36, .37, c], [.34, .35, c], [0, .35, c]], o, 10)
func flaga(o: Vector3, h := 3.4) -> void:
	pret(o, o + Vector3(0, h, 0), .045, "8b9496", 6); for i in 4: klocek(o + Vector3(.2 + i * .34, h - .45, sin(i * 1.4) * .07), Vector3(.36, .8, .03), CZERW, Basis(Vector3.UP, cos(i * 1.4) * .22))
	klocek(o + Vector3(.6, h - .45, .06), Vector3(.3, .3, .05), "e6c65a")
func reflektor(o: Vector3, kat := 0.0) -> void: var b := Basis(Vector3.UP, kat) * Basis(Vector3.RIGHT, .5); toczone([[.2, .001, k("fff3c4", LAMPA)], [.2, .2, k("fff3c4", LAMPA)], [.22, .24, CZAR], [-.1, .17, CZAR], [-.18, .001, CZAR]], o, 10, Vector3.ONE, b)
func wieszak(x: float, z: float, h: float) -> void: pret(Vector3(x, 0, z), Vector3(x, h, z), .07, "5b4a38", 6)

func bunkier() -> void:
	var B := k(MUR, BETON); skos(3.9, -3.9, 4.2, 3.2, 0, 2.3, B, Vector3.ZERO, .55); klocek(Vector3(0, 2.38, -.1), Vector3(6.9, .3, 6.7), k("8d8874", BETON))
	for s in [1, -1]: klocek(Vector3(s * 1.95, 1.45, 3.45), Vector3(1.7, .42, .5), CZAR); klocek(Vector3(s * 1.95, 1.75, 3.5), Vector3(2.0, .16, .8), k("8d8874", BETON)); klocek(Vector3(s * 3.7, 1.4, .6), Vector3(.45, .4, 2.0), CZAR); klocek(Vector3(s * 3.75, 1.7, .6), Vector3(.7, .16, 2.3), k("8d8874", BETON)); pret(Vector3(s * 1.95, 1.42, 3.4), Vector3(s * 1.95, 1.42, 4.3), .06, CZAR, 6)
	klocek(Vector3(0, .95, 3.62), Vector3(1.5, 1.8, .3), k("5c6350", BLACHA)); klocek(Vector3(0, 1.95, 3.8), Vector3(1.9, .2, .9), k("8d8874", BETON)); for y in [.45, 1.4]: klocek(Vector3(0, y, 3.79), Vector3(1.4, .1, .06), CZAR)
	worki(Vector3(1.3, 0, 4.7), Vector3(4.6, 0, 3.4), 3); worki(Vector3(-1.3, 0, 4.7), Vector3(-4.6, 0, 3.4), 3); worki(Vector3(4.9, 0, 2.4), Vector3(4.9, 0, -2.4), 2)
	klocek(Vector3(-2.5, 2.75, -2.4), Vector3(1.0, .5, 1.0), k("8d8874", BETON)); flaga(Vector3(-2.7, 2.5, -2.6), 3.0); antenka(Vector3(2.7, 2.5, -2.6)); klocek(Vector3(2.4, 2.72, -1.2), Vector3(.9, .4, .7), KHAKI); komin(Vector3(2.8, 2.5, .8), .6, .13); reflektor(Vector3(2.9, 2.8, 2.6)); reflektor(Vector3(-2.9, 2.8, 2.6))
func namiot(o: Vector3) -> void: # namiot wojskowy z podwiniętym wejściem i odciągami
	tf = Transform3D(Basis.IDENTITY, o); var c := "7c8656"; var c2 := "656f46"; var P := [[-1.35, .05], [-1.2, .75], [0, 1.75], [1.2, .75], [1.35, .05]]; var t := []; var u := []
	for i in 4: var a := Vector3(P[i][0], P[i][1], 1.5); var b := Vector3(P[i + 1][0], P[i + 1][1], 1.5); var q := Vector3(0, 0, -3.0); (t if i in [1, 2] else u).append_array([[a, b, b + q, c if i in [1, 2] else c2], [a, b + q, a + q, c if i in [1, 2] else c2]])
	for q in t + u: latka([q], Vector3(q[0].x + q[1].x, 1.2 if q in t else .1, 0))
	for z in [1.5, -1.5]: latka([[Vector3(P[0][0], P[0][1], z), Vector3(P[1][0], P[1][1], z), Vector3(0, 1.75, z), c2], [Vector3(P[0][0], P[0][1], z), Vector3(0, 1.75, z), Vector3(P[4][0], P[4][1], z), c2], [Vector3(0, 1.75, z), Vector3(P[3][0], P[3][1], z), Vector3(P[4][0], P[4][1], z), c2]], Vector3(0, 0, z))
	latka([[Vector3(-.45, .05, 1.53), Vector3(0, 1.4, 1.53), Vector3(.45, .05, 1.53), "23271c"]], Vector3(0, 0, 1)); for s in [1, -1]: for z in [1.4, 0, -1.4]: pret(Vector3(s * 1.2, .75, z), Vector3(s * 1.85, 0, z), .015, "c9c0a0", 3)
	pret(Vector3(0, 1.76, 1.6), Vector3(0, 1.76, -1.6), .035, "5b4a38", 5); tf = Transform3D.IDENTITY
func jeniec(o: Vector3) -> void: for s in [1, -1]: klocek(o + Vector3(s * .1, .3, 0), Vector3(.15, .6, .18), "c25a28"); klocek(o + Vector3(s * .27, .95, .05), Vector3(.12, .5, .15), "d9682f")
func oboz(otwarty: bool) -> void:
	klocek(Vector3(0, .04, 0), Vector3(8.6, .08, 8.6), k("a58d62", DESKI) if false else k("a08a64", SKALA)); var R := 4.0; siatka_plot(Vector3(-R, 0, -R), Vector3(R, 0, -R)); siatka_plot(Vector3(-R, 0, R), Vector3(-R, 0, -R)); siatka_plot(Vector3(R, 0, -R), Vector3(R, 0, R)); siatka_plot(Vector3(-R, 0, R), Vector3(-2.3, 0, R)); siatka_plot(Vector3(2.3, 0, R), Vector3(R, 0, R))
	namiot(Vector3(-2.1, 0, -2.0)); namiot(Vector3(1.5, 0, -2.2)); pion([[.62, .001, "ff9a3c" if false else k("ffa040", LAMPA)], [.55, .34, "3b2a20"], [.6, .45, "6d5a48"], [0, .55, "6d5a48"]], Vector3(-2.6, 0, 1.6), 9); beczka(Vector3(-3.4, .05, .4), "5d6a48"); skrzynka(Vector3(-.4, .3, -3.3), Vector3(.9, .5, .6), KHAKI)
	if otwarty:
		klocek(Vector3(0, .12, R + 1.1), Vector3(4.6, .08, 1.9), k("8d8a7c", BLACHA)); klocek(Vector3(3, .6, 2), Vector3(1.7, .8, 1.7), k(CIEM, DESKI), Basis(Vector3.UP, .5) * Basis(Vector3.RIGHT, .5)); for i in 5: pret(Vector3(1.6 + i * .5, .15, 1.0 + (i % 3) * .5), Vector3(3.4 - i * .3, .3 + i * .1, 3.2 - i * .3), .07, "5b4a38", 5)
		for i in 5: klocek(Vector3(2 + i * .35, .12, 3.2 - (i % 2) * .5), Vector3(.5, .06, .16), k("7a624a", DESKI), Basis(Vector3.UP, i * 1.1))
		return
	for x in [2.2, 3.5]: for z in [1.1, 2.4]: wieszak(x, z, 3.1)
	for s in [1.1, 2.4]: pret(Vector3(2.2, .4, s), Vector3(3.5, 2.6, s), .04, "5b4a38", 4); pret(Vector3(3.5, .4, s), Vector3(2.2, 2.6, s), .04, "5b4a38", 4)
	klocek(Vector3(2.85, 3.05, 1.75), Vector3(1.8, .12, 1.8), k("7a624a", DESKI)); for s in [1, -1]: klocek(Vector3(2.85, 3.45, 1.75 + s * .85), Vector3(1.8, .7, .08), k(CIEM, DESKI)); klocek(Vector3(2.85 + s * .85, 3.45, 1.75), Vector3(.08, .7, 1.8), k(CIEM, DESKI)); for z in [1.0, 2.5]: pret(Vector3(2.85 + s * .82, 3.1, z), Vector3(2.85 + s * .82, 4.3, z), .05, "5b4a38", 5)
	skos(2.85, .65, 1.15, .1, 4.25, 4.75, k("6d7560", BLACHA), Vector3(2.85, 0, 0), .9); reflektor(Vector3(2.4, 4.0, 2.75)); zolnierz(Vector3(2.9, 3.1, 1.7)); pret(Vector3(2.9, 3.7, 2.0), Vector3(2.9, 3.75, 3.0), .035, CZAR, 5)
	for i in 9: pret(Vector3(3.62, .2 + i * .33, 1.5), Vector3(3.62, .2 + i * .33, 2.0), .03, "5b4a38", 4)
	for y in [.15, .95, 1.75]: pret(Vector3(-2.2, y, R), Vector3(2.2, y, R), .05, "5a5f58", 5)
	for i in 12: pret(Vector3(-2.2 + i * .4, .15, R), Vector3(-2.2 + i * .4, 1.75, R), .022, "8b9088", 3)
	klocek(Vector3(-1.2, 1.2, R + .06), Vector3(1.0, .5, .04), ZOL); klocek(Vector3(-1.2, 1.2, R + .09), Vector3(.7, .1, .03), CZAR)
	for q in [[-.6, .4], [.7, .9], [0, 1.9]]: var o := Vector3(q[0], .08, q[1]); jeniec(o); klocek(o + Vector3(0, .92, 0), Vector3(.44, .62, .28), "d9682f"); kulka(o + Vector3(0, 1.42, 0), .18, SKORA, 8); kulka(o + Vector3(0, 1.5, -.03), .17, "3b2a20", 7)
func paliwo() -> void: # dwa zbiorniki w obwałowaniu
	plyta(6, 5); for s in [1, -1]: worki(Vector3(-3, .16, s * 2.5), Vector3(3, .16, s * 2.5), 2)
	for x in [-1.45, 1.45]:
		var W := k("c9ccc2", BLACHA); pion([[3.05, .001, "d6d9d0"], [2.95, .7, "d6d9d0"], [2.7, 1.16, "d6d9d0"], [2.62, 1.2, W], [.16, 1.2, W]], Vector3(x, 0, -.1), 18); for y in [1.0, 1.95]: pion([[y + .22, 1.23, CZERW], [y + .1, 1.23, CZERW]], Vector3(x, 0, -.1), 18)
		klocek(Vector3(x, 1.4, 1.12), Vector3(.7, .7, .06), ZOL); klocek(Vector3(x, 1.4, 1.16), Vector3(.12, .4, .04), CZAR); komin(Vector3(x, 2.95, -.1), .25, .12); for i in 9: pret(Vector3(x + .85, .3 + i * .3, .82), Vector3(x + 1.1, .3 + i * .3, .6), .025, "6d7672", 4)
		pion([[3.15, .62, ZOL], [3.1, .62, ZOL]], Vector3(x, 0, -.1), 12)
	rura([Vector3(-1.45, .45, 1.1), Vector3(-1.45, .45, 1.9), Vector3(1.45, .45, 1.9), Vector3(1.45, .45, 1.1)], .13, STAL, 8); pion([[.95, .001, CZERW], [.93, .24, CZERW], [.88, .24, CZERW]], Vector3(0, 0, 1.9), 10); pret(Vector3(0, .5, 1.9), Vector3(0, .9, 1.9), .05, STAL, 5); klocek(Vector3(0, .6, -1.9), Vector3(1.2, .9, .8), k(KHAKI, BLACHA)); for i in 3: klocek(Vector3(0, .4 + i * .2, -1.48), Vector3(1, .06, .03), CZAR)
func sklad() -> void:
	plyta(7, 6); los.seed = 3
	for x in [-2, 0, 2]:
		klocek(Vector3(x, .3, -.4), Vector3(1.6, .22, 4.4), k("7a624a", DESKI)); for z in [-2, -.4, 1.2]: klocek(Vector3(x, 1.1, z - .4), Vector3(1.7, .08, .12), "5b4a38")
		for j in 3: for e in [-.4, .4]: var c := "8d9579" if j % 2 else "6f7a58"; toczone([[2.05, .001, CZERW], [1.75, .15, CZERW], [1.5, .22, CZERW], [1.4, .25, c], [-1.6, .25, c], [-1.7, .2, CZAR], [-1.72, .001, CZAR]], Vector3(x + e, .68 + j * .52, -.45), 9); klocek(Vector3(x + e, .68 + j * .52, -1.85), Vector3(.7, .03, .4), c); klocek(Vector3(x + e, .68 + j * .52, -1.85), Vector3(.03, .7, .4), c) if j == 2 else null
	for x in [-3.3, 0, 3.3]: for z in [-2.8, .9]: wieszak(x, z, 3.0 if z < 0 else 2.75)
	for i in 14: klocek(Vector3(-3.4 + i * .523, 3.0 + sin(i * .9) * .04, -.95), Vector3(.55, .07, 4.4), "7f8a5a" if i % 3 else "66714a", Basis(Vector3.RIGHT, .06) * Basis(Vector3.BACK, cos(i * .9) * .09))
	for q in [[2.6, 2.4, KHAKI], [1.2, 2.5, "a88a48"], [2.5, 2.35, KHAKI]]: skrzynka(Vector3(q[0], .5, q[1]), Vector3(1.2, .7, 1.0), k(q[2], DESKI))
	skrzynka(Vector3(1.9, 1.15, 2.4), Vector3(1.1, .6, .9), k("a88a48", DESKI)); beczka(Vector3(-2.9, .16, 2.4)); beczka(Vector3(-2.1, .16, 2.55)); beczka(Vector3(-2.5, .16, 1.8), "5d6a48"); klocek(Vector3(-.3, 1.0, 2.75), Vector3(1.4, .8, .06), ZOL); klocek(Vector3(-.3, 1.0, 2.79), Vector3(.2, .5, .04), CZAR); for s in [-.8, .2]: pret(Vector3(s, .1, 2.7), Vector3(s, 1.4, 2.7), .04, "5b4a38", 5)
func generator() -> void:
	plyta(5.4, 4.6); klocek(Vector3(-.5, 1.25, 0), Vector3(3.4, 2.1, 2.4), k("6f7b52", BLACHA)); klocek(Vector3(-.5, 2.36, 0), Vector3(3.7, .16, 2.7), "565f42"); for i in 6: klocek(Vector3(-1.5 + i * .4, 1.25, 1.23), Vector3(.26, 1.3, .06), CZAR)
	klocek(Vector3(.85, 1.2, 1.23), Vector3(.6, 1.5, .08), ZOL); klocek(Vector3(.85, 1.3, 1.29), Vector3(.12, .6, .03), CZAR); for x in [-1.5, -.6]: pion([[4.6, .001, CZAR], [4.6, .22, "8b908e"], [4.3, .22, CZERW], [4.0, .22, "8b908e"], [2.6, .2, "8b908e"], [2.5, .32, CZAR], [2.4, .32, CZAR]], Vector3(x, 0, -.6), 10)
	pion([[2.52, .001, CZAR], [2.5, .55, "8d9290"], [2.4, .6, "8d9290"]], Vector3(.4, 0, .1), 14)
	for z in [-1.2, .1, 1.3]: pion([[1.75, .001, "b5673f"], [1.7, .12, "b5673f"], [1.55, .18, "b5673f"], [1.5, .1, "d9d3c0"], [1.35, .2, "d9d3c0"], [1.2, .1, "d9d3c0"], [1.05, .2, "d9d3c0"], [.95, .3, STAL], [.16, .34, STAL]], Vector3(2.05, 0, z), 10)
	for z in [-1.2, .1]: pret(Vector3(2.05, 1.72, z), Vector3(2.05, 1.72, z + 1.35), .03, CZAR, 4)
	pret(Vector3(2.05, 1.7, .1), Vector3(1.1, 1.9, .1), .04, CZAR, 4); beczka(Vector3(-2.35, .16, 1.7)); beczka(Vector3(-2.3, .16, -1.6), "5d6a48"); siatka_plot(Vector3(2.6, .1, 2.2), Vector3(2.6, .1, -2.2), 1.5)
func kwatera() -> void: # barak dowództwa z antenami
	plyta(6.2, 4.6); var S := k("a7a284", TYNK); klocek(Vector3(0, 1.45, 0), Vector3(5.4, 2.6, 3.6), S); klocek(Vector3(0, .5, 0), Vector3(5.5, .7, 3.7), k("7f8264", CEGLA)); attyka(5.4, 3.6, 2.75, CIEM, "6a6b5c", .36, .24)
	for x in [-1.9, 1.9]: okno(Vector3(x, 1.6, 1.83), 1.1, .9, 0, "59614a", "8d8874")
	for s in [1, -1]: okno(Vector3(s * 2.73, 1.6, 0), 1.2, .9, s * PI / 2, "59614a", "8d8874")
	klocek(Vector3(0, 1.1, 1.86), Vector3(1.1, 1.9, .1), "4f5a3f"); klocek(Vector3(0, 2.2, 2.3), Vector3(1.8, .12, 1.1), CIEM); for x in [-.8, .8]: pret(Vector3(x, .1, 2.75), Vector3(x, 2.2, 2.75), .05, "5a5f58", 5)
	worki(Vector3(1.0, .1, 2.9), Vector3(3.2, .1, 2.6), 3); worki(Vector3(-1.0, .1, 2.9), Vector3(-3.2, .1, 2.6), 3); klocek(Vector3(-1.2, 3.35, -.5), Vector3(1.6, 1.0, 1.5), S); klocek(Vector3(-1.2, 3.9, -.5), Vector3(1.8, .12, 1.7), CIEM); talerz(Vector3(1.4, 2.8, .5)); talerz(Vector3(.4, 2.8, -.9)); antenka(Vector3(2.2, 2.8, -1.2)); pret(Vector3(-1.6, 3.95, -.9), Vector3(-1.6, 6.0, -.9), .04, "5a5f58", 5); flaga(Vector3(-2.4, 2.8, 1.4), 2.5); klima(Vector3(1.5, 2.8, -1.0), .7)
func wiezienie() -> void:
	plyta(8, 8, .14); var B := k("a5a090", BETON); for s in [1, -1]: klocek(Vector3(s * 3.7, 1.5, 0), Vector3(.4, 2.9, 7.6), B)
	klocek(Vector3(0, 1.5, -3.7), Vector3(7.6, 2.9, .4), B)
	for s in [1, -1]: klocek(Vector3(s * 2.45, 1.5, 3.7), Vector3(2.4, 2.9, .4), B)
	klocek(Vector3(0, 2.65, 3.7), Vector3(2.6, .6, .5), B); for i in 9: pret(Vector3(-1.1 + i * .275, .1, 3.7), Vector3(-1.1 + i * .275, 2.35, 3.7), .045, CZAR, 5)
	for y in [.5, 1.4]: klocek(Vector3(0, y, 3.7), Vector3(2.4, .08, .08), CZAR)
	for a in [[-3.8, 3.8, 3.8, 3.8], [3.8, 3.8, 3.8, -3.8], [3.8, -3.8, -3.8, -3.8], [-3.8, -3.8, -3.8, 3.8]]: var p := Vector3(a[0], 2.95, a[1]); var q := Vector3(a[2], 2.95, a[3]); klocek((p + q) / 2 * .974, Vector3(7.8, .14, .5) if a[1] == a[3] else Vector3(.5, .14, 7.8), k("8d8874", BETON)); drut(p * .974 + Vector3(0, .25, 0), q * .974 + Vector3(0, .25, 0))
	klocek(Vector3(-.6, 1.35, -1.4), Vector3(4.6, 2.5, 3.2), k("8f5a45", CEGLA)); tf = Transform3D(Basis.IDENTITY, Vector3(-.6, 0, -1.4)); attyka(4.6, 3.2, 2.6, "8d8874", "66645c", .3, .22); tf = Transform3D.IDENTITY
	for i in 3: okno(Vector3(-2.1 + i * 1.5, 1.6, .23), .7, .6, 0, "3b3f3c"); for e in 4: pret(Vector3(-2.35 + i * 1.5 + e * .17, 1.3, .3), Vector3(-2.35 + i * 1.5 + e * .17, 1.9, .3), .02, CZAR, 3)
	for q in [[3.1, 3.1], [-3.1, -3.1]]: # wieżyczki w narożach
		klocek(Vector3(q[0], 3.2, q[1]), Vector3(1.9, .2, 1.9), k("8d8874", BETON)); klocek(Vector3(q[0], 3.65, q[1]), Vector3(1.6, .7, 1.6), k(CIEM, BLACHA)); for x in [-.7, .7]: for z in [-.7, .7]: pret(Vector3(q[0] + x, 3.9, q[1] + z), Vector3(q[0] + x, 4.5, q[1] + z), .05, CZAR, 4)
		klocek(Vector3(q[0], 4.55, q[1]), Vector3(2.0, .14, 2.0), k("6d7560", BLACHA)); reflektor(Vector3(q[0] + .5, 4.2, q[1] + .85))
	klocek(Vector3(2.45, 1.9, 3.93), Vector3(1.4, .6, .05), ZOL); klocek(Vector3(2.45, 1.9, 3.97), Vector3(1.0, .12, .03), CZAR); klocek(Vector3(1.9, .3, 1.8), Vector3(1.4, .1, .5), k("7a624a", DESKI)); beczka(Vector3(2.9, .1, -2.6), "5d6a48")
func drut(a: Vector3, b: Vector3) -> void: # zwoje drutu kolczastego
	var d := (b - a).normalized(); var bk := Vector3(-d.z, 0, d.x); var n := int(a.distance_to(b) / .3); for i in n: var p := a + d * (i + .5) * .3; pret(p - bk * .2 - d * .12, p + Vector3(0, .24, 0), .016, "9aa099", 3); pret(p + Vector3(0, .24, 0), p + bk * .2 + d * .12, .016, "9aa099", 3); pret(p + bk * .2 + d * .12, p - Vector3(0, .2, 0), .016, "9aa099", 3)
func radar_podstawa() -> void:
	plyta(5, 5); klocek(Vector3(0, .95, -.1), Vector3(3.4, 1.6, 2.8), k("7b8560", BLACHA)); klocek(Vector3(0, 1.8, -.1), Vector3(3.7, .14, 3.1), CIEM); klocek(Vector3(-.8, .9, 1.33), Vector3(.8, 1.4, .06), "565f42"); okno(Vector3(.7, 1.2, 1.33), 1.0, .6, 0, "565f42"); for i in 4: klocek(Vector3(1.73, .7 + i * .2, .2), Vector3(.05, .08, 1.4), CZAR)
	pion([[3.5, .001, STAL], [3.45, .42, STAL], [3.2, .42, STAL], [3.1, .28, CZAR], [2.0, .4, STAL], [1.86, .7, STAL]], Vector3.ZERO, 10); for i in 4: var a := PI / 4 + i * PI / 2; pret(Vector3(cos(a) * 1.3, 1.85, sin(a) * 1.3), Vector3(cos(a) * .3, 3.0, sin(a) * .3), .06, "5a5f58", 5)
	klocek(Vector3(1.9, .45, 1.8), Vector3(.8, .7, .7), KHAKI); rura([Vector3(1.7, .3, -1), Vector3(2.3, .3, -1), Vector3(2.3, .2, 1.6)], .06, CZAR, 5); worki(Vector3(-2.4, .1, 2.4), Vector3(.6, .1, 2.5), 2); antenka(Vector3(-1.4, 1.85, -1.2)); siatka_plot(Vector3(-2.4, .1, 2.0), Vector3(-2.4, .1, -2.2), 1.4)
func radar_czasza() -> void: # obrotowa czasza z kratownicą i promiennikiem
	var R := 1.6; var n := 16
	for i in 4: # paraboliczne pierścienie
		var r0 := R * i / 4.0; var r1 := R * (i + 1) / 4.0; var t := []
		for j in n:
			var q := []; for e in [[r0, j], [r1, j], [r1, j + 1], [r0, j + 1]]: var a: float = TAU * e[1] / n; q.append(Vector3(cos(a) * e[0], 1.15 + sin(a) * e[0] * .85, e[0] * e[0] * .24 - .15))
			var c := "c3c8bd" if (i + j) % 2 else "b2b8ab"; t.append([q[0], q[1], q[2], c]); if i: t.append([q[0], q[2], q[3], c])
		latka(t, Vector3(0, 0, 1)); latka(t.map(func(w): return [w[0] - Vector3(0, 0, .05), w[1] - Vector3(0, 0, .05), w[2] - Vector3(0, 0, .05), "7d8a68"]), Vector3(0, 0, -1))
	for i in n: var a := TAU * i / n; var b := TAU * (i + 1) / n; pret(Vector3(cos(a) * R, 1.15 + sin(a) * R * .85, R * R * .24 - .15), Vector3(cos(b) * R, 1.15 + sin(b) * R * .85, R * R * .24 - .15), .05, "7d8a68", 4)
	for a in [.6, 2.55, 4.7]: pret(Vector3(cos(a) * 1.2, 1.15 + sin(a) * 1.0, .2), Vector3(0, 1.15, 1.35), .03, CZAR, 4)
	toczone([[.18, .001, CZERW], [.14, .13, CZERW], [-.16, .1, CZAR], [-.2, .001, CZAR]], Vector3(0, 1.15, 1.38), 8); klocek(Vector3(0, .7, -.3), Vector3(.5, 1.4, .3), STAL); klocek(Vector3(0, 1.15, -.36), Vector3(1.8, .14, .14), STAL); klocek(Vector3(0, 0, 0), Vector3(.9, .3, .8), "7d8a68"); klocek(Vector3(0, .5, -.7), Vector3(.7, .5, .5), KHAKI)
func baszta() -> void: # stanowisko z klapą w twierdzy
	var B := k(MUR, BETON); tf = Transform3D(Basis(Vector3.UP, PI / 8), Vector3.ZERO); pion([[1.38, 2.0, B], [1.38, 2.55, B], [1.2, 2.6, B], [1.1, 2.5, B], [0, 2.95, B]], Vector3.ZERO, 8); tf = Transform3D.IDENTITY; klocek(Vector3(0, 1.38, 0), Vector3(3.6, .05, 3), "17191a")
	for i in 8: var a := TAU * i / 8; klocek(Vector3(sin(a) * 2.42, .75, cos(a) * 2.42), Vector3(.5, 1.0, .3), k("8d8874", BETON), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -.2))
	for s in [1, -1]: for i in 5: klocek(Vector3(-1.6 + i * .8, 1.41, s * 1.62), Vector3(.4, .04, .22), ZOL if i % 2 == 0 else CZAR)
func twierdza() -> void:
	var B := k("a7a18b", BETON); var B2 := k("8b8670", BETON); klocek(Vector3(0, .25, 0), Vector3(17, .5, 14), B2); skos(5.7, -5.7, 7.3, 6.5, .4, 4.0, B, Vector3.ZERO, .5); klocek(Vector3(0, 4.05, 0), Vector3(13.6, .3, 10.9), B2)
	for s in [1, -1]: klocek(Vector3(0, 4.4, s * 5.2), Vector3(13.6, .5, .4), B); klocek(Vector3(s * 6.6, 4.4, 0), Vector3(.4, .5, 10.9), B); for i in 8: klocek(Vector3(-5.95 + i * 1.7, 4.8, s * 5.2), Vector3(.9, .4, .42), B)
	for s in [1, -1]: for i in 6: klocek(Vector3(s * 6.6, 4.8, -4.2 + i * 1.7), Vector3(.42, .4, .9), B)
	skos(3.4, -3.4, 4.5, 4.0, 4.1, 6.2, k("9a9580", BETON), Vector3.ZERO, .3); klocek(Vector3(0, 6.3, 0), Vector3(8.8, .35, 7.2), B2)
	for i in 5: okno(Vector3(-2.8 + i * 1.4, 5.35, 3.38), 1.2, .65, 0, "4a5048")
	for i in 3: okno(Vector3(4.42, 5.35, -1.5 + i * 1.5), 1.2, .65, PI / 2, "4a5048")
	for s in [1, -1]: # przypory, strzelnice i wieże narożne
		klocek(Vector3(s * 2.75, 1.9, 5.85), Vector3(.8, 3.6, 1.5), B, Basis(Vector3.RIGHT, -.1)); for x in [4.6]: klocek(Vector3(s * x, 2.5, 5.5), Vector3(2.0, .45, .5), CZAR); klocek(Vector3(s * x, 2.85, 5.6), Vector3(2.4, .2, .9), B2); pret(Vector3(s * x, 2.45, 5.5), Vector3(s * x, 2.45, 6.5), .08, CZAR, 6)
		for z in [2.2, -2.2]: klocek(Vector3(s * 6.95, 2.5, z), Vector3(.4, .45, 1.9), CZAR); klocek(Vector3(s * 7.05, 2.85, z), Vector3(.8, .2, 2.3), B2)
		for z in [5.0, -5.0]: tf = Transform3D(Basis(Vector3.UP, PI / 8), Vector3(s * 6.4, 0, z)); pion([[5.6, .001, B2], [5.5, 1.35, B2], [5.2, 1.35, B2], [5.1, 1.1, B], [.4, 1.5, B]], Vector3.ZERO, 8); tf = Transform3D.IDENTITY; reflektor(Vector3(s * 6.4, 5.8, z + .5), 0)
	klocek(Vector3(0, 1.75, 5.75), Vector3(4.4, 3.0, .5), k("5c5a50", BETON)); klocek(Vector3(0, 1.6, 6.03), Vector3(3.6, 2.5, .15), k("7d3527", BLACHA)); for i in 6: klocek(Vector3(-1.5 + i * .6, .55, 6.13), Vector3(.3, .4, .05), ZOL, Basis(Vector3.BACK, .5))
	klocek(Vector3(0, 1.6, 6.12), Vector3(.1, 2.5, .06), CZAR)
	klocek(Vector3(0, 3.35, 6.1), Vector3(4.8, .3, 1.2), B2); klocek(Vector3(0, .53, 6.6), Vector3(4.6, .08, 1.0), k("7f7b6a", BETON)); for y in [.8, 2.4]: klocek(Vector3(0, y, 6.13), Vector3(3.6, .12, .05), CZAR)
	pion([[8.35, .001, "d3d5c9"], [8.2, .6, "d3d5c9"], [7.8, 1.0, "d3d5c9"], [7.2, 1.2, "d3d5c9"], [6.9, 1.15, "d3d5c9"], [6.85, 1.0, STAL], [6.4, 1.0, STAL]], Vector3(-2.2, 0, -1.4), 14)
	pret(Vector3(2.6, 6.4, -1.8), Vector3(2.6, 10.8, -1.8), .1, STAL, 6); for i in 5: klocek(Vector3(2.85 + i * .4, 10.05, -1.8 + sin(i * 1.3) * .08), Vector3(.42, 1.2, .04), CZERW, Basis(Vector3.UP, cos(i * 1.3) * .2))
	klocek(Vector3(3.5, 10.05, -1.72), Vector3(.4, .4, .06), "e6c65a")
	talerz(Vector3(2.9, 6.45, .4)); talerz(Vector3(1.4, 6.45, -2.4)); klima(Vector3(.4, 6.45, 1.6), .9); klima(Vector3(-1.6, 6.45, 1.8), .9); antenka(Vector3(-3.6, 6.45, 2.4)); antenka(Vector3(3.8, 6.45, 2.6)); skrzynka(Vector3(5.2, 4.55, 1), Vector3(1.0, .7, 1.4), KHAKI); skrzynka(Vector3(-5.2, 4.55, -1), Vector3(1.0, .7, 1.4), KHAKI)
	worki(Vector3(2.8, .5, 7.2), Vector3(6.6, .5, 7.0), 3); worki(Vector3(-2.8, .5, 7.2), Vector3(-6.6, .5, 7.0), 3)
func garaz() -> void:
	hangar("7a8460", "5f6b45", "414a33"); klocek(Vector3(0, 5.75, 7.62), Vector3(7, .7, .08), CIEM); for i in 5: klocek(Vector3(-2.6 + i * 1.3, 5.75, 7.68), Vector3(.5, .5, .05), CZERW, Basis(Vector3.BACK, .78))
	for s in [1, -1]: klocek(Vector3(s * 7.6, 2.5, 7.95), Vector3(.7, 4.9, .4), k("6d7560", BLACHA))
	skrzynka(Vector3(11.3, .7, 5.2), Vector3(1.6, 1.1, 1.4), k("a88a48", DESKI)); skrzynka(Vector3(11.4, 1.75, 5.2), Vector3(1.1, .8, 1.1), k(KHAKI, DESKI)); worki(Vector3(8.4, 0, 9.0), Vector3(11.8, 0, 8.2), 3); flaga(Vector3(-8.6, 0, 8.6), 5.0)
func blokada() -> void: # betonowe zapory, wóz i jeże przeciwpancerne na pasie
	for x in [-2.7, 0, 2.7]:
		bok([[1.15, 0, 1.27], [1.15, .25, 1.27], [.55, .75, 1.27], [.35, 1.6, 1.27], [-.35, 1.6, 1.27], [-.55, .75, 1.27], [-1.15, .25, 1.27], [-1.15, 0, 1.27]], k("b3ae9c", BETON), Vector3(x, 0, 1.6)); for i in 4: klocek(Vector3(x - .95 + i * .63, 1.2, 2.06), Vector3(.33, .55, .04), CZERW if i % 2 == 0 else "ece6d6", Basis(Vector3.RIGHT, -.23))
		kulka(Vector3(x + 1.0, 1.75, 1.6), .13, k("ffb03a", LAMPA), 6); klocek(Vector3(x + 1.0, 1.63, 1.6), Vector3(.18, .1, .18), CZAR)
	bok([[1.1, .5, 1.2], [1.1, 1.0, 1.25], [.6, 1.7, 1.2], [-1.4, 1.7, 1.2], [-1.4, .5, 1.25]], "5a6144", Vector3(-1.4, 0, -1.3)); klocek(Vector3(1.3, 1.05, -1.3), Vector3(2.9, .9, 2.4), k("5a6144", BLACHA)); for i in 5: klocek(Vector3(.3 + i * .55, 1.95, -1.3), Vector3(.1, .9, 2.45), "4a5038")
	klocek(Vector3(1.4, 2.35, -1.3), Vector3(2.8, .12, 2.5), "6f7850"); klocek(Vector3(-1.4, 1.95, -1.4), Vector3(1.7, .5, 1.6), "2c363a")
	for x in [-1.9, .5, 2.0]: for z in [-2.4, -.2]: kolo(Vector3(x, .5, z), .5, .36, KHAKI)
	for s in [-4.1, 4.1]: for q in [Vector3(1, 1, .3), Vector3(-1, 1, .5), Vector3(.1, .7, -1.2)]: var d: Vector3 = q.normalized() * 1.25; klocek(Vector3(s, .95, .6), Vector3(.24, 2.6, .24), k("6d4a38", BLACHA), Basis(Quaternion(Vector3.UP, d.normalized())))
	worki(Vector3(-4.6, 0, -1.4), Vector3(-3.4, 0, -2.4), 3); worki(Vector3(4.6, 0, -1.4), Vector3(3.4, 0, -2.4), 3)
func pasy(o: Vector3, dl: float, wzdluz_x: bool, sz := .5) -> void: # żółto-czarna taśma ostrzegawcza
	var n := int(dl / .8); for i in n: var u := (i - (n - 1) / 2.0) * .8; klocek(o + (Vector3(u, 0, 0) if wzdluz_x else Vector3(0, 0, u)), Vector3(.8, .04, sz) if wzdluz_x else Vector3(sz, .04, .8), ZOL if i % 2 == 0 else CZAR)
func kogut(o: Vector3) -> void: pion([[.62, .001, k("ff5a3c", LAMPA)], [.5, .2, k("ff5a3c", LAMPA)], [.2, .24, k("ff5a3c", LAMPA)], [.2, .32, CZAR], [0, .34, CZAR]], o, 8)
func wlaz_ziemny() -> void: # rama włazu podziemnego hangaru
	var B := k("a39d88", BETON)
	for s in [1, -1]: klocek(Vector3(0, .3, s * 9.3), Vector3(24, .6, 1.8), B); klocek(Vector3(s * 10.7, .3, 0), Vector3(2.6, .6, 16.8), B); pasy(Vector3(0, .62, s * 8.7), 18.6, true, .45); pasy(Vector3(s * 9.7, .62, 0), 16, false, .45); klocek(Vector3(s * 11.7, .2, 0), Vector3(1.2, .4, 20.4), k("8b8674", BETON))
	for x in [-11.2, 11.2]: for z in [-9.3, 9.3]: pion([[1.4, .3, k(CZERW, BLACHA)], [.6, .4, k(CZERW, BLACHA)]], Vector3(x, 0, z), 10); kogut(Vector3(x, 1.4, z))
	klocek(Vector3(0, .06, 0), Vector3(18.8, .04, 16.8), "0b0e0f"); for i in 5: klocek(Vector3(0, .09, -7 + i * 3.5), Vector3(18.6, .02, .12), "2a3134")
	for s in [1, -1]: klocek(Vector3(s * 11.0, .85, 0), Vector3(1.4, .5, 5), k("6d7560", BLACHA)); rura([Vector3(s * 11.0, .8, 2.5), Vector3(s * 11.0, .8, 8.4)], .14, STAL, 8); skrzynka(Vector3(s * 11.2, .95, -5), Vector3(1, .7, 1.4), KHAKI)
func wrota_ziemne() -> void: # skrzydło: zawias przy x = 0
	klocek(Vector3(4.7, 0, 0), Vector3(9.4, .3, 16.6), k("7f887e", BLACHA)); for z in [-7.9, -5.3, -2.6, 0, 2.6, 5.3, 7.9]: klocek(Vector3(4.8, .2, z), Vector3(9.0, .12, .3), "596159")
	for x in [2.2, 6.6]: klocek(Vector3(x, .19, 0), Vector3(.3, .1, 16.4), "596159")
	klocek(Vector3(9.1, .2, 0), Vector3(.5, .06, 16.4), ZOL); for i in 10: klocek(Vector3(9.1, .22, -7.4 + i * 1.64), Vector3(.52, .06, .7), CZAR)
	klocek(Vector3(4.4, .27, 0), Vector3(2.6, .04, 2.6), k(CZERW, BLACHA)); klocek(Vector3(4.4, .3, 0), Vector3(1.6, .04, .4), "e8e2d2"); klocek(Vector3(4.4, .3, 0), Vector3(.4, .04, 1.6), "e8e2d2")
func jaskinia() -> void: # skała z betonowym portalem
	var K := ["7b7f78", "6e726b", "898c83", "656962", "93968b", "777b73"]; var nr := 0
	for q in [[0, -26, 20, 13], [-22, -12, 10.5, 10.5], [22, -12, 10.5, 11.5], [-31, -16, 9, 7], [31, -17, 9, 8], [-12, -22, 13, 12], [13, -23, 13, 12.5], [-17, -5.5, 5, 7], [17.5, -5, 5, 6.5]]:
		nr += 1; var r: float = q[2] / 1.25; tf = Transform3D(Basis(Vector3.UP, nr * 1.3).scaled(Vector3(r, r, r)), Vector3(q[0], 0, q[1])); stol(nr + 20, q[3] / r, SKALA, K)
	tf = Transform3D.IDENTITY; for i in 12: skalka(Vector3(-15.5 + (i % 6) * 1.3 if i < 6 else 13.5 + (i % 6) * 1.3, .2, 4 + sin(i * 2.7) * 3 - 1), Vector3.ONE * (.6 + (i % 3) * .35), K, i * 3.1, SKALA, 8, 4)
	var B := k("a8a391", BETON); klocek(Vector3(0, 9.6, -5), Vector3(23, 1.6, 12), B); for s in [1, -1]: klocek(Vector3(s * 10.6, 5, -5), Vector3(2.4, 10, 12), B); klocek(Vector3(s * 10.4, 5, .9), Vector3(2.6, 10, 2.6), k("98927e", BETON)); klocek(Vector3(s * 11.4, 2.5, 2.2), Vector3(1.6, 5, 2.4), B, Basis(Vector3.RIGHT, -.28)); kogut(Vector3(s * 10.4, 10.8, 1.2)); reflektor(Vector3(s * 6.5, 9.5, 2.0)); reflektor(Vector3(s * 3.2, 9.5, 2.0))
	klocek(Vector3(0, 9.9, .8), Vector3(23.6, 1.8, 2.2), k("98927e", BETON)); klocek(Vector3(0, 10.0, 1.93), Vector3(6.4, 1.1, .1), CZERW); for i in 5: klocek(Vector3(-2.2 + i * 1.1, 10, 2.0), Vector3(.66, .66, .05), "ece6d6")
	klocek(Vector3(0, 4.4, 1.0), Vector3(18.4, 8.8, .1), "0a0d0e")
	for s in [1, -1]: for i in 11: klocek(Vector3(s * 9.35, .4 + i * .8, 1.9), Vector3(.5, .8, .5), ZOL if i % 2 == 0 else CZAR)
	klocek(Vector3(0, .08, 7), Vector3(24, .12, 12), k("8d8b80", BETON)); for x in [-9.4, 9.4]: klocek(Vector3(x, .16, 7), Vector3(.3, .05, 11.6), ZOL)
	for i in 3: klocek(Vector3(0, .16, 3.6 + i * 3.4), Vector3(.4, .05, 2.0), ZOL)
	for s in [1, -1]: worki(Vector3(s * 11.8, .1, 6), Vector3(s * 11.8, .1, 11.5), 3); skrzynka(Vector3(s * 10.6, .7, 4.6), Vector3(1.4, 1.1, 1.4), k("a88a48", DESKI))
func wrota_skalne() -> void: # skrzydło przesuwne: krawędź przy x = 0
	klocek(Vector3(4.6, 4.4, 0), Vector3(9.2, 8.8, .4), k("7f887e", BLACHA)); for x in [.5, 3.2, 6, 8.7]: klocek(Vector3(x, 4.4, 0), Vector3(.4, 8.6, .62), "596159")
	for y in [.5, 4.4, 8.3]: klocek(Vector3(4.6, y, 0), Vector3(9.1, .35, .58), "596159")
	for s in [1, -1]: for i in 11: klocek(Vector3(.42 + i * .84, 1.7, s * .3), Vector3(.84, .5, .06), ZOL if i % 2 == 0 else CZAR)
	for s in [1, -1]: klocek(Vector3(6.2, 5.6, s * .3), Vector3(2.4, 2.0, .06), k(CZERW, BLACHA)); klocek(Vector3(6.2, 5.6, s * .34), Vector3(1.5, .4, .04), "ece6d6")
func klapa() -> void:
	klocek(Vector3(.9, 0, 0), Vector3(1.8, .12, 3), k("6d7560", BLACHA)); klocek(Vector3(1.68, .02, 0), Vector3(.16, .14, 3), ZOL)
	for z in [-1, 1]: klocek(Vector3(.85, .08, z), Vector3(1.5, .06, .16), CIEM)
func _init() -> void:
	szu.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; szu.frequency = .012; szu.seed = 3
	var M := {"f_bunker": bunkier, "f_camp": oboz.bind(false), "camp_open": oboz.bind(true), "f_depot": paliwo, "f_dump": sklad, "f_gen": generator, "f_lab": kwatera, "f_prison": wiezienie, "f_radar": radar_podstawa, "f_radar_t": radar_czasza, "f_fgun": baszta, "f_frak": baszta, "f_fort": twierdza, "f_gar": garaz, "f_barr": blokada, "wlaz1": wlaz_ziemny, "drzwi1": wrota_ziemne, "wlaz2": jaskinia, "drzwi2": wrota_skalne, "lid": klapa}
	var chce := OS.get_cmdline_user_args(); for n in M: if chce.is_empty() or n in chce: tf = Transform3D.IDENTITY; prog = .766; mniej = .7; M[n].call(); zapisz(n)
	quit()
