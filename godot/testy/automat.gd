extends SceneTree
# Automat gra misję bez grafiki: godot --headless --path godot -s testy/automat.gd [-- śmigłowiec]
func _init() -> void:
	var d := Dane.new(); var a := OS.get_cmdline_user_args(); print("śmigłowce %d, wrogowie %d, drogi %d" % [d.smiglowce.size(), d.wrogowie.size(), d.odcinki.size()])
	for s in d.smiglowce: if a.is_empty() or a.has(s.id): for i in 3: graj(d, s.id, i + 1)
	quit()
func graj(d: Dane, id: String, ziarno: int) -> void:
	var g := Zasady.new(d, id, ziarno); var n := 0; var dom := false; var wybory := 0; var t0 := Time.get_ticks_usec()
	while n < 60 * 1300 and g.faza != Zasady.Faza.WYGRANA and g.faza != Zasady.Faza.PRZEGRANA:
		n += 1; g.zdarzenia.clear(); if g.faza == Zasady.Faza.WYBOR: wybory += 1; g.wybierz(id)
		var baza := Vector2(d.ladowisko.x, d.ladowisko.z); var tu := Vector2(g.x, g.z); var gotowe := g.nastepny() == null
		if g.paliwo < 25 + tu.distance_to(baza) / 20 or g.hp < 30 or g.amunicja < 5: dom = true
		if g.stoi and g.paliwo > g.s.bak - 1 and g.hp > 99: dom = false
		var cel := baza if dom or gotowe else g.kierunek(); var stop := 1.5 if dom or gotowe or cel == baza else 1.0
		if not dom and not gotowe:
			for w in g.wrogowie: if Vector2(w.x, w.z) == cel: stop = 18
			var bd := 30.0
			for i in g.rzeczy:
				var q := tu.distance_to(Vector2(i.x, i.z)); if q < bd and (i.rodzaj != "man" or g.ludzie < g.s.miejsca) and (i.rodzaj != "fuel" or g.paliwo < g.s.bak * .8) and (i.rodzaj != "armor" or g.hp < 80): bd = q; cel = Vector2(i.x, i.z); stop = 1
		var v := cel - tu; var l := v.length(); v = Vector2.ZERO if l < stop else v / l * minf(1, l / 14); g.we = Vector2(v.x - v.y, -v.x - v.y) * .7071
		g.ogien = g.namiar != null and not g.stoi; if g.namiar and n % 40 == 0: g.lekka(); g.ciezka()
		if g.alarm: g.odpal_flary()
		g.krok(1 / 60.0); assert(not is_nan(g.x + g.y + g.z))
	var co := []; for c in g.cele: if g.zostalo(c) > 0: co.append(c.tekst)
	print("%-6s %-9s %4d s  punkty %5d  życia %d  uratowani %2d  okręt %3d  lądowania %d  %.2f ms/klatkę  zostało: %s" % [id, Zasady.Faza.keys()[g.faza], n / 60, g.punkty, g.zycia, g.uratowani, g.okret, wybory, (Time.get_ticks_usec() - t0) / 1000.0 / n, ", ".join(co)])
