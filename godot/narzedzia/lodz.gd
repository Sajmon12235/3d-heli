extends "res://narzedzia/wrogowie.gd"
# Łódź podwodna z Air Force Down: grafika/f_lodz.res, f_lodz_t.res (radar na kiosku), f_torpeda.res. Dziób w +z, linia wody na y = 0.
# godot --headless --path godot -s narzedzia/lodz.gd
func _init() -> void:
	var B := "47525a"; var J := "5b676e"; var D := "1c2023"; var R := "8e3a2e"; var S := "a9b0b2"
	var T := [[10.2, -.25, .12, .12, .12, 2.0], [9.7, -.2, .85, .8, .85, 2.0], [8.6, -.1, 1.4, 1.3, 1.45, 2.1], [6.5, 0, 1.78, 1.6, 1.8, 2.2], [0, 0, 1.85, 1.65, 1.85, 2.2], [-4.5, 0, 1.75, 1.55, 1.75, 2.1], [-7.6, .1, 1.05, 1.0, 1.1, 2.0], [-9.6, .15, .32, .32, .32, 2.0]]
	bryla(T, func(_z, st): return R if st < -12 else D if st < -2 else B if st < 52 else J, Vector3.ZERO, .45, 16)
	bryla([[7.4, 1.5, .1, .1, .3, 3.0], [6.6, 1.5, .8, .24, .4, 3.0], [-5.0, 1.5, .8, .24, .4, 3.0], [-6.6, 1.35, .12, .1, .3, 3.0]], J, Vector3.ZERO, .8, 10) # płaski pokład
	for i in 6: for s in [-1, 1]: klocek(Vector3(s * .36, 1.75, -1.9 - i * .72), Vector3(.52, .06, .52), D); klocek(Vector3(s * .36, 1.79, -1.9 - i * .72), Vector3(.4, .04, .4), "5d666b") # klapy wyrzutni rakiet
	klocek(Vector3(0, 1.76, 5.6), Vector3(.5, .05, .7), D); for z in [4.2, 3.6]: klocek(Vector3(0, 1.76, z), Vector3(.9, .03, .08), S)
	bryla([[3.9, 2.9, .06, 1.2, 1.4, 5.0], [3.5, 2.9, .5, 1.25, 1.4, 5.0], [1.6, 2.9, .62, 1.25, 1.4, 5.0], [.2, 2.85, .3, 1.15, 1.4, 4.0], [-.5, 2.8, .05, 1.0, 1.4, 4.0]], func(_z, st): return J if st > 60 else B, Vector3.ZERO, .4, 14) # kiosk
	for s in [-1, 1]:
		klocek(Vector3(s * 1.25, 3.2, 2.5), Vector3(1.5, .1, .7), B); klocek(Vector3(s * 1.95, 3.2, 2.45), Vector3(.12, .16, .8), D); klocek(Vector3(s * .56, 3.75, 2.9), Vector3(.1, .24, .5), "9fc6cf")
		klocek(Vector3(s * 1.05, .15, -8.5), Vector3(1.7, .12, .9), B); for i in 2: klocek(Vector3(s * (.55 + i * .35), -.35 - i * .1, 9.1 - i * .35), Vector3(.24, .24, .5), D) # stery i wyrzutnie torped
		for i in 3: klocek(Vector3(s * (.63 - i * .02), 2.7, 2.2 - i * .28), Vector3(.03, .5, .07), S)
	pletwa([[1.9, -7.9, .9, .1], [.2, -7.6, 1.5, .18], [-1.6, -7.9, .9, .1]], B)
	for i in 5: var b := Basis(Vector3.BACK, i * TAU / 5); klocek(b * Vector3(0, .62, 0) + Vector3(0, .15, -9.75), Vector3(.34, 1.0, .08), "b58a3c", b * Basis(Vector3.UP, .6))
	kula(Vector3(0, .15, -9.8), .22, "b58a3c", 8)
	pret(Vector3(.2, 4.0, 1.4), Vector3(.2, 6.0, 1.4), .07, S, 6); klocek(Vector3(.2, 6.0, 1.46), Vector3(.16, .24, .3), D); pret(Vector3(-.2, 4.0, 1.1), Vector3(-.2, 5.4, 1.1), .05, S, 6); kula(Vector3(-.2, 5.45, 1.1), .14, "c8cdce", 8); pret(Vector3(0, 4.0, .6), Vector3(0, 6.6, .5), .025, D, 4)
	zapisz("f_lodz")
	pret(Vector3(0, -.45, 0), Vector3(0, .1, 0), .07, S, 6); klocek(Vector3(0, .2, 0), Vector3(1.1, .26, .14), "c8cdce"); klocek(Vector3(0, .2, .09), Vector3(.95, .16, .04), D); zapisz("f_lodz_t")
	toczone([[2.3, .001, "d0452f"], [2.2, .2, "d0452f"], [1.9, .36, "d0452f"], [1.4, .42, "e8c04a"], [1.2, .42, "8d979b"], [-1.6, .42, "8d979b"], [-2.1, .24, D], [-2.2, .001, D]], Vector3.ZERO, 12)
	for i in 4: var b := Basis(Vector3.BACK, PI / 4 + i * PI / 2); klocek(b * Vector3(.42, 0, -1.8), Vector3(.45, .05, .45), D, b)
	zapisz("f_torpeda"); quit()
