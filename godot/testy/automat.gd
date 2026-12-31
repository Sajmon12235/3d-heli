extends SceneTree
# Automat gra bez grafiki: godot --headless --path godot -s testy/automat.gd -- misja śmigłowiec ile
func _init() -> void:
	var d := Dane.new(); var a := OS.get_cmdline_user_args(); var lista := [[0, "hawk"], [1, "cobra"], [2, "ah64"], [3, "rah"]] if a.is_empty() else [[int(a[0]), a[1]]]
	for m in lista: for i in (int(a[2]) if a.size() > 2 else 1): graj(d, m[0], m[1], i + 1)
	quit()
func graj(d: Dane, misja: int, id: String, ziarno: int) -> void:
	var pr := Profil.new(d, false); pr.stat.smiglowiec = id; pr.stat.widziane = ["light", id]; pr.ukonczone = maxi(misja, 0); var g := Zasady.new(d, pr, misja, ziarno); var n := 0; var dom := false; var wybory := 0; var t0 := Time.get_ticks_usec(); var baza := Vector2(d.ladowisko.x, d.ladowisko.z); var straty := []; var z0 := 3; var maks := 0; var obr := 0.0
	while n < 60 * 1500 and g.faza < Zasady.Faza.WYGRANA:
		n += 1; g.zdarzenia.clear(); if g.faza == Zasady.Faza.WYBOR: wybory += 1; pr.stat.smiglowiec = id; g.wybierz()
		if g.zycia < z0: z0 = g.zycia; straty.append("%d:%d" % [n / 60, g.z])
		if n == 60 * 90 and misja >= 0: # w połowie sprawdza zapis i odczyt
			if g.moze_zapisac(): var z = JSON.parse_string(JSON.stringify(g.zapis())); var h := Zasady.new(d, pr, misja, ziarno + 50, z); assert(h.wrogowie.size() == g.wrogowie.size() and h.punkty == g.punkty and h.rzeczy.size() == g.rzeczy.size()); g = h
		var tu := Vector2(g.x, g.z); var gotowe := misja >= 0 and g.nastepny() == null
		if misja >= 0 and (g.paliwo < 25 + tu.distance_to(baza) / 20 or g.hp < 30 or g.amunicja < 5): dom = true
		if g.stoi and g.pelny(): dom = false
		var cele := g.miejsca_celow(); var cel := baza; var bd := 1e9; for c in cele: var q := tu.distance_to(Vector2(c[0], c[1])); if q < bd: bd = q; cel = Vector2(c[0], c[1])
		if dom or gotowe: cel = baza
		var stop := 1.0; if not dom: for w in g.wrogowie: if Vector2(w.x, w.z).distance_to(cel) < .1: stop = 24 if w.k.behemot or w.k.kolos else 20 if w.k.id == "f35" else 18; if g.oslona(w): cel = Vector2(w.x, w.z + 14)
		if g.samolot and cel.distance_to(Vector2(g.samolot.x, g.samolot.z)) < .1: stop = 12
		if not dom and not gotowe:
			bd = 30.0
			for i in g.rzeczy: var q := tu.distance_to(Vector2(i.x, i.z)); if q < bd and (i.rodzaj != "man" or g.ludzie < g.s.miejsca) and (i.rodzaj != "fuel" or g.paliwo < g.s.bak * .8) and (i.rodzaj != "armor" or g.hp < 80): bd = q; cel = Vector2(i.x, i.z); stop = 1
		var v := cel - tu; var l := v.length(); v = Vector2.ZERO if l < stop else v / l * minf(1, l / 14); g.we = Vector2(v.x - v.y, -v.x - v.y) * .7071
		g.ogien = g.namiar != null and not (g.stoi and dom); if g.namiar and n % 40 == 0: g.lekka(); g.ciezka()
		if g.alarm: g.odpal_flary()
		var hh := g.hp; g.krok(1 / 60.0); if g.hp < hh: obr += hh - g.hp
		maks = maxi(maks, g.pociski.size()); if is_nan(g.x + g.y + g.z): print("NaN"); return
	var co := []; for c in g.cele: if g.zostalo(c) > 0: co.append(c.tekst)
	print("misja %d %-6s %-9s %4d s  pkt %5d  życia %d %s  uratowani %d  okręt %d  wybory %d  fala %d  obrażenia %d (%.1f/min)  samolot %s  pocisków %d  %.2f ms  zostało: %s" % [misja + 1, id, Zasady.Faza.keys()[g.faza], n / 60, g.punkty, g.zycia, straty, g.uratowani, g.okret, wybory, g.fala, obr, obr / n * 3600, str(int(g.samolot.hp)) if g.samolot else "-", maks, (Time.get_ticks_usec() - t0) / 1000.0 / n, ", ".join(co)])
