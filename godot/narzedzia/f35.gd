extends "res://narzedzia/wrogowie.gd"
# Finał Air Force Down: grafika/f_f35.res (samolot pionowego startu w zawisie) i f_lapacz.res (wieżyczka z liną). Dziób w +z.
# godot --headless --path godot -s narzedzia/f35.gd
func _init() -> void:
	var B := "7d868c"; var J := "8f989e"; var C := "5f686e"; var D := "1b1f22"; var R := "b3372b"
	var T := [[7.6, -.05, .03, .03, .03, 2.0], [7.1, -.03, .26, .2, .2, 2.0], [6.0, .02, .58, .42, .42, 2.1], [4.6, .08, .86, .62, .6, 2.3], [3.2, .12, 1.15, .72, .78, 2.8], [1.4, .12, 1.62, .78, .86, 3.2], [-1.5, .12, 1.7, .8, .86, 3.2], [-4.0, .1, 1.45, .7, .72, 2.8], [-5.8, .08, .98, .6, .6, 2.3], [-6.6, .06, .74, .56, .56, 2.0]]
	bryla(T, func(z, st): return D if z > 7.0 else C if st < -30 else B if st < 45 else J, Vector3.ZERO, .4, 16)
	# kabina: ciemne wnętrze i przyciemniane szkło
	bryla([[5.5, .45, .05, .05, .2, 2.0], [4.7, .5, .42, .42, .2, 2.0], [3.6, .55, .52, .56, .2, 2.0], [2.4, .6, .4, .36, .2, 2.0], [1.7, .7, .1, .12, .2, 2.0]], "15191c", Vector3.ZERO, .4, 10)
	bryla([[5.6, .45, .06, .06, .1, 2.0], [4.7, .5, .47, .47, .1, 2.0], [3.6, .55, .57, .61, .1, 2.0], [2.6, .6, .46, .44, .1, 2.0]], "szklo", Vector3.ZERO, .4, 12)
	klocek(Vector3(0, .98, 2.62), Vector3(.98, .07, .14), C)
	for s in [-1, 1]: # wloty, pas grzbietowy i komory uzbrojenia
		klocek(Vector3(s * 1.32, .02, 2.75), Vector3(.62, .95, .06), D, Basis(Vector3.UP, s * .3)); klocek(Vector3(s * 1.36, .52, 2.5), Vector3(.74, .07, .8), J, Basis(Vector3.UP, s * .3))
		klocek(Vector3(s * .75, -.78, -.4), Vector3(.05, .5, 2.6), C, Basis(Vector3.BACK, s * .5)); klocek(Vector3(s * 1.52, -.74, -.4), Vector3(.05, .45, 2.6), C, Basis(Vector3.BACK, -s * .5))
		toczone([[1.5, .001, D], [1.2, .1, "d8dcdd"], [-1.2, .1, "d8dcdd"], [-1.3, .001, D]], Vector3(s * 1.12, -.92, -.4), 8)
		# rakiety pod skrzydłami
		klocek(Vector3(s * 3.3, -.28, -1.2), Vector3(.1, .34, 1.1), C); toczone([[1.4, .001, R], [1.15, .13, "dfe3e4"], [-1.4, .13, "dfe3e4"], [-1.45, .001, D]], Vector3(s * 3.3, -.52, -1.0), 10); for i in 4: var b := Basis(Vector3.BACK, PI / 4 + i * PI / 2); klocek(b * Vector3(.2, 0, 0) + Vector3(s * 3.3, -.52, -2.15), Vector3(.28, .03, .3), C, b)
		klocek(Vector3(s * 5.35, .02, -2.0), Vector3(.12, .12, 2.2), D); klocek(Vector3(s * 4.0, .13, -2.4), Vector3(.8, .02, .5), R) # szyny na końcach skrzydeł i znak
	poziomy([[1.4, .1, 2.0, 5.6, .24], [3.2, .06, .55, 3.5, .17], [5.35, .02, -1.15, 1.5, .07]], func(_i, j, g): return C if not g else D if j == 0 else B if j < 6 else C)
	poziomy([[1.0, .05, -4.4, 2.9, .15], [3.3, .02, -6.2, 1.3, .06]], func(_i, j, g): return C if not g else B if j < 6 else C)
	poziomy([[.95, .3, 3.9, 2.4, .1], [1.62, .22, 2.6, 1.6, .06]], J)
	for s in [-1, 1]: pletwa([[.5, -3.2, 2.6, .16], [1.7, -4.3, 1.9, .12], [2.75, -5.2, 1.3, .06]], func(i, j, _g): return R if i == 1 and j < 6 else B if j < 6 else C, s * 1.25, s * .42)
	# zawis: otwarta klapa wentylatora za kabiną, wentylator i dysza skierowana w dół
	pion([[.98, .72, D], [.96, .7, D], [.9, .001, D]], Vector3(0, 0, .75), 18); for i in 9: klocek(Basis(Vector3.UP, i * TAU / 9) * Vector3(.36, 0, 0) + Vector3(0, .985, .75), Vector3(.62, .02, .1), "9aa3a8", Basis(Vector3.UP, i * TAU / 9))
	klocek(Vector3(0, 1.62, -.22), Vector3(1.6, 1.45, .08), J, Basis(Vector3.RIGHT, -.35)); klocek(Vector3(0, 1.6, -.15), Vector3(1.35, 1.2, .06), D, Basis(Vector3.RIGHT, -.35))
	pion([[-.72, .7, C], [-1.02, .66, C], [-1.02, .56, "ffb45a"], [-.95, .001, "ffd9a0"]], Vector3(0, 0, .75), 16)
	toczone([[0, .74, C], [-.5, .72, "4b5257"], [-.75, .66, "4b5257"]], Vector3(0, .06, -6.4), 16)
	toczone([[.5, .68, "4b5257"], [-.35, .66, "3a4044"], [-1.0, .52, "3a4044"], [-1.0, .42, "ff9a3c"], [-.8, .001, "ffe0a8"]], Vector3(0, -.45, -7.0), 16, Vector3.ONE, Basis(Vector3.RIGHT, -1.25))
	# działko w zasobniku pod kadłubem
	bryla([[2.4, -.98, .05, .05, .05, 2.0], [1.7, -.98, .22, .22, .24, 2.0], [-.6, -.95, .24, .22, .24, 2.0], [-1.6, -.9, .05, .05, .05, 2.0]], C, Vector3.ZERO, .5, 8); pret(Vector3(0, -.98, 2.0), Vector3(0, -.98, 3.3), .07, D, 6)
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
