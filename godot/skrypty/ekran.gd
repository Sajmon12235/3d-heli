class_name Ekran
extends Control
# Lobby, panel gry, mapa, zapisy, opcje i dotyk. Układ liczony przy wysokości 360 (jak w Heli Attack), potem skalowany do telefonu.
class Guzik:
	var id: String
	var c := Vector2.ZERO
	var r: float
	var palec := -1
	var tap := false # stuknięcie krótsze niż jedna klatka też się liczy

var g: Widok; var akt: Aktualizacja
var S := 1.0; var W := 780.0; var x0 := 0.0; var x1 := 780.0; const H := 360.0
var pady: Array[Guzik] = []; var ogien: Guzik; var lekkie: Guzik; var ciezkie: Guzik; var flary: Guzik; var atak: Guzik
var drazek := -1; var srodek := Vector2.ZERO; var wych := Vector2.ZERO; var pola: Array = [] # przyciski: [prostokąt, funkcja]
var okno := ""; var karta := "gra"; var sel := 0; var na_co := "wczytaj"; var pytam := -1; var pewny := false; var celuje := -1
var tytul: Font = load("res://czcionki/SairaStencilOne.ttf"); var tekst := FontVariation.new(); var zapas: Array[Font] = []; var ob := {}; var przewijak: ScrollContainer; var tresc: RichTextLabel; var plotno: Control
const CIEMNY := Color(.17, .11, .1); const JASNY := Color(.25, .18, .17); const CZERWONY := Color(.91, .25, .16); const ZLOTY := Color(.94, .69, .24); const KREM := Color(1, .953, .863); const MORSKI := Color(.31, .82, .77); const LIMONKA := Color(.65, .85, .39); const ROZ := Color(1, .42, .32)
const Jezyk := preload("res://skrypty/jezyk.gd")
const KARTY := {"gra": "Gra", "grafika": "Grafika", "dzwiek": "Dźwięk", "jezyk": "Język", "pomoc": "Jak grać", "akt": "Aktualizacja"}
const TN := [["Tak", 1], ["Nie", 0]]

static func guzik(n: String, r: float) -> Guzik: var b := Guzik.new(); b.id = n; b.r = r; return b
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; tekst.base_font = load("res://czcionki/SairaSemiCondensed-Bold.ttf")
	for n in ["cyrylica", "chinski"]: var q := FontVariation.new(); q.base_font = load("res://czcionki/%s.ttf" % n); zapas.append(q)
	tekst.base_font.fallbacks = zapas; tytul.fallbacks = [load("res://czcionki/cyrylica_tytul.ttf"), load("res://czcionki/chinski_tytul.ttf")] as Array[Font]
	for n in ["logo", "tytul", "plyta", "plyta_nowa", "czerwony", "glowny", "panel", "kafel", "drazek", "galka", "p_ogien", "p_lekkie", "p_ciezkie", "p_flary", "p_atak", "i_go", "i_mNew", "i_mMis", "i_mLoad", "i_mSave", "i_mWave", "i_mOpt", "i_mHelp", "i_mUpd", "i_mLobby", "i_mapa", "i_dzwiek", "i_pauza", "i_ogien", "i_lekkie", "i_ciezkie"]: ob[n] = load("res://ekran/%s.%s" % [n, "webp" if n == "logo" else "png"])
	ogien = guzik("p_ogien", 38); lekkie = guzik("p_lekkie", 29); ciezkie = guzik("p_ciezkie", 27); flary = guzik("p_flary", 29); atak = guzik("p_atak", 26); pady = [ogien, lekkie, ciezkie, flary, atak]
	akt = Aktualizacja.new(); add_child(akt); plotno = Control.new(); plotno.clip_contents = true; plotno.mouse_filter = Control.MOUSE_FILTER_IGNORE; plotno.visible = false; plotno.draw.connect(rysuj_mape); add_child(plotno)
	przewijak = ScrollContainer.new(); przewijak.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; przewijak.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; przewijak.visible = false; add_child(przewijak); tresc = RichTextLabel.new(); tresc.bbcode_enabled = true; tresc.fit_content = true; tresc.scroll_active = false; tresc.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tresc.mouse_filter = Control.MOUSE_FILTER_PASS; przewijak.add_child(tresc)

func uklad() -> void:
	var v := get_viewport_rect().size; S = v.y / H; tekst.spacing_bottom = -roundi(4.5 * S);
	for q: FontVariation in zapas: q.spacing_bottom = tekst.spacing_bottom # ten sam odstęp wierszy w cyrylicy i chińskim
	W = v.x / S; x0 = 0; x1 = W
	if OS.has_feature("mobile"): var a := DisplayServer.get_display_safe_area(); var o := Vector2(DisplayServer.window_get_size()); if a.size.x > 0 and o.x > 0: x0 = maxf(0, a.position.x) / o.x * W; x1 = W - maxf(0, o.x - a.end.x) / o.x * W
	if OS.has_feature("mobile"): wyciecia = DisplayServer.get_display_cutouts()
	var P := {ogien: Vector2(54, 50), lekkie: Vector2(131, 42), ciezkie: Vector2(111, 109), flary: Vector2(46, 126), atak: Vector2(174, 92)}
	for b in P: b.c = Vector2(x1 - P[b].x if g.pr.opcje.lewy else x0 + P[b].x, H - P[b].y)

# lewy brzeg na wysokościach od–do: sama krawędź ekranu, chyba że właśnie tam jest wycięcie na aparat
var wyciecia: Array = []
func lewa(od: float, do_: float) -> float:
	var x := 0.0; for r in wyciecia: if r.position.y / S < do_ and r.end.y / S > od and r.end.x / S < W / 4: x = maxf(x, r.end.x / S)
	return x

# ---------- dotyk ----------
func w_grze() -> bool: return okno == "" and g.g != null and g.stan == Widok.Stan.GRA and g.g.faza == Zasady.Faza.GRA
func po_stronie(p: Vector2) -> bool: return p.x < W * .45 if g.pr.opcje.lewy else p.x > W * .55
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position / S
		if not e.pressed:
			for b in pady: if b.palec == e.index: b.palec = -1
			if drazek == e.index: drazek = -1; wych = Vector2.ZERO
			if celuje == e.index: celuje = -1
			return
		if g.stan == Widok.Stan.LOGO: if g.logo_t > .6: g.logo_t = 99
		if g.stan == Widok.Stan.LOGO: return
		if g.stan == Widok.Stan.MENU and g.wejscie < 6.2: g.pomin_wejscie(); return
		for i in range(pola.size() - 1, -1, -1): if pola[i][0].has_point(p): g.dzwieki.graj("ping", .08); var f: Callable = pola[i][1]; get_viewport().set_input_as_handled(); f.call(); return
		if g.stan == Widok.Stan.ATAK and okno == "": celuje = e.index; g.wskaz(e.position); return
		if not w_grze(): return
		for b in pady: if (b != ciezkie or g.g.s.ciezkie > 0) and (b != atak or g.g.kampania) and b.c.distance_to(p) < b.r + 5: b.palec = e.index; b.tap = true; if b == atak: g.atak(); b.palec = -1
		for b in pady: if b.palec == e.index: return
		if w_grze() and po_stronie(p) and p.y > 60 and drazek < 0: drazek = e.index; srodek = Vector2(clampf(p.x, 66, W - 66), clampf(p.y, 66, H - 66)); wych = Vector2.ZERO
	elif e is InputEventScreenDrag:
		if e.index == drazek: wych = ((e.position / S - srodek) / 50).limit_length(1)
		if e.index == celuje and g.stan == Widok.Stan.ATAK: g.wskaz(e.position)
func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo: return
	match e.physical_keycode:
		KEY_ESCAPE, KEY_P: g.wstecz()
		KEY_M: if w_grze(): mapa(0)
		KEY_R: if w_grze(): g.atak()
		KEY_V: widok()
func sterowanie(z: Zasady) -> void:
	var v := Vector2(wych.x, -wych.y) if wych.length() > .12 else Vector2.ZERO
	var k := func(a: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) else 0.0
	v += Vector2(k.call(KEY_D) - k.call(KEY_A) + k.call(KEY_RIGHT) - k.call(KEY_LEFT), k.call(KEY_W) - k.call(KEY_S) + k.call(KEY_UP) - k.call(KEY_DOWN))
	z.we = v; z.ogien = ogien.palec >= 0 or ogien.tap or k.call(KEY_CTRL) > 0; if lekkie.palec >= 0 or lekkie.tap or k.call(KEY_SPACE) > 0: z.lekka()
	if ciezkie.palec >= 0 or ciezkie.tap or k.call(KEY_Q) > 0: z.ciezka()
	if flary.palec >= 0 or flary.tap or k.call(KEY_F) > 0: z.odpal_flary()
	for b in pady: b.tap = false
func pusc() -> void: drazek = -1; wych = Vector2.ZERO; for b in pady: b.palec = -1; b.tap = false
func widok() -> void: g.pr.opcje.widok = g.pr.opcje.widok % 3 + 1; g.pr.zapisz()

# ---------- okna ----------
func zamknij() -> void: okno = ""; pewny = false; pytam = -1; przewijak.visible = false; plotno.visible = false; pusc()
func otworz(n: String) -> void: zamknij(); okno = n
func pisz_tresc(t: String) -> void: tresc.text = t; przewijak.set_deferred("scroll_vertical", 0)
func opcje(k: String) -> void:
	otworz("opcje"); karta = k; if k == "akt": akt.sprawdz(5)
	if k == "pomoc":
		var t := ""; var p := g.d.pomoc; for i in range(0, p.size() - 1, 2): t += "[cell][color=#4fd0c4][b]%s[/b][/color][/cell][cell]%s[/cell]" % [tr(p[i]).replace("\u200b", ""), tr(p[i + 1])]
		pisz_tresc("[table=2]" + t + "[/table]")
func mapa(n: int) -> void:
	if w_grze(): g.stan = Widok.Stan.MAPA; g.g.bank()
	otworz("mapa"); sel = g.g.misja if g.stan == Widok.Stan.MAPA else mini(n, g.pr.ostatnia()); opis_misji()
func opis_misji() -> void:
	var zywa := g.stan == Widok.Stan.MAPA; var m := g.d.plansze[sel]; var t := "" if zywa else tr(m.opis) + "\n"; var i := 1; var L := []
	if zywa: for c in g.g.cele: L.append([c.tekst, c.ile, c.ile - g.g.zostalo(c)])
	else: for c in m.cele: L.append([c[2], int(c[1]) if c[0] == "save" else m.wrogowie.filter(func(w): return w[3] == c[1]).size() if c[0] == "tag" else Zasady.ile_ataku(c[1]) if c[0] == "def" else 4 if c[0] == "trap" and c[1] == "lina" else 1, 0])
	for c in L: t += "[color=#%s]%d[/color]  [color=#%s]%s  %d/%d[/color]\n" % ["4fd0c4", i, "fff3dc80" if c[2] >= c[1] else "fff3dc", tr(c[0]), c[2], c[1]]; i += 1
	t += "[color=#4fd0c4]%d[/color]  %s\n" % [i, tr("Wróć na okręt")]; if zywa: t += tr("Życia: %d. Na pokładzie: %d/%d. %s") % [g.g.zycia, g.g.ludzie, g.g.s.miejsca, tr("Radary działają, więc wróg strzela z większej odległości.") if g.g.radar else ""]
	pisz_tresc(t); if not zywa: g.pokaz_swiat(sel)
func zamknij_mape() -> void:
	var zywa := g.stan == Widok.Stan.MAPA; zamknij(); if zywa: g.stan = Widok.Stan.GRA
	elif g.g == null: g.pokaz_swiat(0)
func karty() -> Array: return KARTY.keys().filter(func(k): return k != "akt" or not g.sklep.aktywny)
func pelna(nr: int) -> void: # okno zakupu; po zakupie prowadzi do misji, którą gracz chciał zagrać
	otworz("sklep"); po_zakupie = clampi(nr, 0, 3)
var po_zakupie := 1
func po_zakupach() -> void: # w trakcie misji zostajemy w niej, a nowe śmigłowce od razu są do wyboru
	zamknij(); if g.g == null: mapa(po_zakupie)
	elif g.g.faza == Zasady.Faza.WYBOR: g.g.lecial = true; g.g.pytaj()
func zapisy(co: String) -> void: otworz("zapisy"); na_co = co
func aktualizuj() -> void: otworz("akt"); pisz_tresc(tr("Co się zmieni:") + "\n" + akt.zmiany() + "\n[color=#cfc9b4]%s[/color]" % (tr("Ta wersja wymaga pobrania nowej aplikacji.") if akt.stan == "powloka" else tr("Masz wersję %s. Punkty, śmigłowce i zapisy zostaną.") % akt.nazwa))
func wstecz() -> bool: # przycisk Wstecz: true, gdy zamknął okno
	if okno == "": return false
	if okno == "akt" and akt.stan in ["pobieram", "gotowa"]: return true
	if okno == "mapa": zamknij_mape()
	else: zamknij()
	return true

func glowny() -> void:
	var pr := g.pr
	match g.stan:
		Widok.Stan.PAUZA: g.stan = Widok.Stan.GRA; zamknij()
		Widok.Stan.KONIEC:
			var m := g.g.misja; var ok := g.g.faza == Zasady.Faza.WYGRANA
			if m < 0: g.zacznij(-1)
			elif ok: g.menu(); mapa(mini(m + 1, 3))
			else: g.zacznij(m)
		_: if pr.sloty[pr.slot] == null: zapisy("nowa")
		elif pr.bieg(pr.slot): g.wczytaj(pr.slot)
		else: mapa(mini(pr.ukonczone, 3))
func wybor_zapisu(i: int) -> void:
	var pr := g.pr; if na_co == "wczytaj" and pr.sloty[i] == null: return
	if na_co != "wczytaj" and pr.sloty[i] and pytam != i and not (na_co == "zapisz" and i == pr.slot): pytam = i; return
	var co := na_co; zamknij()
	if co == "nowa": g.nowa_gra(i)
	elif co == "wczytaj": g.wczytaj(i)
	else: g.zapisz_misje(i)
func do_lobby() -> void:
	if g.stan == Widok.Stan.PAUZA and g.g.kampania and g.pr.opcje.zapis != "auto" and not pewny: pewny = true; return
	if g.stan == Widok.Stan.PAUZA: g.auto_zapis()
	g.menu()
func ustaw(k: String, v) -> void:
	g.pr.opcje[k] = v; if k == "jezyk": Jezyk.ustaw(v)
	if k == "grafika": g.pr.opcje.cienie = 0 if v == "low" else 1
	if k == "dev": g.pr.bez_dev()
	g.pr.zapisz(); g.grafika(); g.dzwieki.ustaw(g.pr.opcje); if k == "wibracje": g.wibruj(40)
	if k in ["ogolna", "strzaly"]: g.dzwieki.graj("gun", .2)

# ---------- rysowanie: podstawy ----------
func R(x: float, y: float, w: float, h: float) -> Rect2: return Rect2(x * S, y * S, w * S, h * S)
func pole(x: float, y: float, w: float, h: float, c: Color) -> void: draw_rect(R(x, y, w, h), c)
func kolo(c: Vector2, r: float, k: Color) -> void: draw_circle(c * S, r * S, k, true, -1, true)
func obrecz(c: Vector2, r: float, k: Color, gr := 2.5) -> void: draw_arc(c * S, (r - gr / 2) * S, 0, TAU, 48, k, gr * S, true)
func obraz(n: String, x: float, y: float, w: float, h: float, c := Color.WHITE) -> void: draw_texture_rect(ob[n], R(x, y, w, h), false, c)
func plyta(n: String, x: float, y: float, w: float, h: float, c := Color.WHITE) -> void: # płyta z nitami w dziewięciu częściach: rogi bez zniekształceń, środek rozciągnięty
	var t: Texture2D = ob[n]; var o := t.get_size(); var bok := (28.0 if n == "glowny" else 22.0) * 3; var py := 66.0; x -= 4; y -= 4; w += 8; h += 8; var kh := minf(1.05, h * 3 / o.y); var m := minf(bok / 3 * kh, w / 3); var my := minf(py / 3 * kh, h * .4)
	for i in 3: for k in 3: draw_texture_rect_region(t, R([x, x + m, x + w - m][i], [y, y + my, y + h - my][k], [m, w - 2 * m, m][i], [my, h - 2 * my, my][k]), Rect2([0, bok, o.x - bok][i], [0, py, o.y - py][k], [bok, o.x - 2 * bok, bok][i], [py, o.y - 2 * py, py][k]), c)
func czc(naglowek: bool) -> Font: return tytul if naglowek else tekst
func pisz(x: float, y: float, w: float, t: String, r: float, c := KREM, wyr := 0, naglowek := false, cien := true) -> void: # wyr: 0 do lewej, 1 środek, 2 do prawej
	t = tr(t)
	var f := czc(naglowek); var px := maxi(8, roundi(r * S)); var p := Vector2(x * S, y * S + f.get_ascent(px)); var a: HorizontalAlignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][wyr]
	if cien: draw_multiline_string(f, p + Vector2(.6, 1.1) * S, t, a, w * S, px, -1, Color(.1, .06, .05, .8 * c.a))
	draw_multiline_string(f, p, t, a, w * S, px, -1, c)
func ostrzez(y: float, t: String, r: float, naglowek: bool) -> void: # czerwony napis bez tła; ciemny obrys trzyma go czytelnym na piasku i dachach
	t = tr(t); r = zmiesc(t, r, W - 380 if y > H / 2 else W - 40, naglowek)
	var f := czc(naglowek); var px := roundi(r * S); var p := Vector2(0, y * S + f.get_ascent(px)); draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_CENTER, W * S, px, roundi((2.6 if naglowek else 1.8) * S), Color(.09, .03, .02, .85)); draw_string(f, p, t, HORIZONTAL_ALIGNMENT_CENTER, W * S, px, Color(1, .27, .18))
func srodkiem(x: float, y: float, w: float, h: float, t: String, r: float, c := KREM, naglowek := false, cien := true) -> void: t = tr(t); r = zmiesc(t, r, w - 4, naglowek); var f := czc(naglowek); var px := maxi(8, roundi(r * S)); pisz(x, y + (h - (f.get_ascent(px) + f.get_descent(px)) / S) / 2, w, t, r, c, 1, naglowek, cien)
func zmiesc(t: String, r: float, w: float, naglowek: bool, linie := 1) -> float: # największy rozmiar, przy którym napis mieści się w szerokości i liczbie wierszy
	if linie == 1:
		var q := szer(t, r, naglowek); return maxf(8, floorf(r * w / q * 2) / 2) if q > w else r
	var f := czc(naglowek); while r > 9 and f.get_multiline_string_size(tr(t), HORIZONTAL_ALIGNMENT_LEFT, w * S, maxi(8, roundi(r * S))).y > (f.get_height(maxi(8, roundi(r * S)))) * (linie + .5): r -= .5
	return r
func szer(t: String, r: float, naglowek: bool) -> float: return czc(naglowek).get_string_size(tr(t), HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(8, roundi(r * S))).x / S
func dotyk(x: float, y: float, w: float, h: float, co: Callable) -> void: pola.append([Rect2(x, y, w, h), co])
func guz(x: float, y: float, w: float, h: float, t: String, ik: String, co: Callable, r := 14.0, p := "plyta", ikr := 17.0) -> void:
	dotyk(x, y - 2, w, h + 4, co); var c := Color.WHITE; if p == "plyta_nowa": c = Color.WHITE.lerp(Color(1.7, 1.5, 1.5, .55), .5 - .5 * cos(Time.get_ticks_msec() / 1000.0 * TAU))
	plyta(p, x, y, w, h, c); var iw := ikr + 7 if ik else 0.0; r = zmiesc(t, r, w - iw - 16, true); var tw := szer(t, r, true); var sx := x + (w - tw - iw) / 2; if ik: obraz(ik, sx, y + (h - ikr) / 2, ikr, ikr, ZLOTY if p == "plyta" else Color.WHITE)
	srodkiem(sx + iw - 20, y, tw + 40, h, t, r, KREM, true)
func okienko(w: float, h: float) -> Vector2: # ciemna plansza ze ściętym rogiem
	pole(0, 0, W, H, Color(.17, .11, .1, .55)); var x := (W - w) / 2; var y := (H - h) / 2; var k := 18.0; draw_colored_polygon(PackedVector2Array([Vector2(x, y) * S, Vector2(x + w, y) * S, Vector2(x + w, y + h - k) * S, Vector2(x + w - k, y + h) * S, Vector2(x, y + h) * S]), CIEMNY); pola.clear(); return Vector2(x, y)
func segment(x: float, y: float, h: float, l: Array, wart, co: Callable) -> float: # przełącznik; x to prawa krawędź
	var sz := []; var suma := 0.0; for o in l: var q := szer(o[0], 15, false) + 24; sz.append(q); suma += q + 2
	x -= suma; var x9 := x; for i in l.size(): var on: bool = str(l[i][1]) == str(wart); pole(x, y, sz[i], h, KREM if on else JASNY); srodkiem(x, y, sz[i], h, l[i][0], 15, CIEMNY if on else KREM, false, false); dotyk(x, y - 2, sz[i] + 2, h + 4, co.bind(l[i][1])); x += sz[i] + 2
	return x9
func przewijane(x: float, y: float, w: float, h: float, r := 15.0) -> void:
	przewijak.visible = true; przewijak.position = Vector2(x, y) * S; przewijak.size = Vector2(w, h) * S; var px := roundi(r * S); if tresc.get_theme_font_size("normal_font_size") == px: return
	for n in ["normal_font", "bold_font"]: tresc.add_theme_font_override(n, tekst)
	for n in ["normal_font_size", "bold_font_size"]: tresc.add_theme_font_size_override(n, px)
	tresc.add_theme_color_override("default_color", KREM); tresc.add_theme_constant_override("table_h_separation", roundi(14 * S)); tresc.add_theme_constant_override("table_v_separation", roundi(5 * S))

func _draw() -> void:
	uklad(); pola.clear(); if okno in ["", "zapisy"] or okno == "opcje" and karta != "pomoc": przewijak.visible = false
	plotno.visible = okno == "mapa"; var z := g.g
	if g.stan == Widok.Stan.LOGO: logo(); return
	if z == null: menu()
	else:
		if g.stan == Widok.Stan.ATAK: ekran_ataku(z)
		elif g.stan == Widok.Stan.GRA and z.faza == Zasady.Faza.WYBOR: pusc(); wybor(z)
		elif g.stan == Widok.Stan.GRA: gra(z)
		elif g.stan != Widok.Stan.MAPA: pusc(); przerwa(z)
	match okno:
		"opcje": rysuj_opcje()
		"zapisy": rysuj_zapisy()
		"mapa": rysuj_odprawe()
		"akt": rysuj_akt()
		"sklep": rysuj_sklep()
	if g.dymek_t > 0: var w := szer(g.dymek, 15, false) + 28; var a := clampf(g.dymek_t * 3, 0, 1); pole((W - w) / 2, H - 46, w, 30, Color(.17, .11, .1, .92 * a)); srodkiem((W - w) / 2, H - 46, w, 30, g.dymek, 15, Color(KREM, a))
	if g.pr.opcje.klatki: pisz(W / 2 - 60, H - 20, 120, tr("%d kl./s") % g.fps, 12, KREM, 1)

func logo() -> void:
	var t := g.logo_t; pole(0, 0, W, H, Color.BLACK); var a := clampf(t / .5, 0, 1) * clampf((3.0 - t) / .5, 0, 1); var h := 300.0; var w := h * 16 / 9; obraz("logo", (W - w) / 2, (H - h) / 2, w, h, Color(1, 1, 1, a)); var b := clampf((t - 3.1) / .3, 0, 1) * clampf((4.6 - t) / .35, 0, 1); srodkiem(0, 0, W, H, "presents", 30, Color(KREM, b), true)

# ---------- lobby i przerwy ----------
func menu() -> void:
	var t := g.wejscie - .5; var pr := g.pr; if t < 3.7: return
	var u := clampf((t - 3.7) / .45, 0, 1); var k := 1 + .5 * pow(1 - u, 3); var X := x0; draw_set_transform(Vector2(X + 250, 40) * S * (1 - k), 0, Vector2(k, k)); obraz("tytul", X, 0, 540, 97, Color(1, 1, 1, u)); draw_set_transform(Vector2.ZERO)
	if t < 4.4: return
	var e := 1 - pow(1 - clampf((t - 4.4) / .6, 0, 1), 3); var x := lewa(96, 322) + 10 - 460 * (1 - e); const w := 374.0; # przy samym brzegu, omija tylko wycięcie na aparat
	var slot = pr.sloty[pr.slot]; var any := pr.sloty.any(func(q): return q != null); var bieg = pr.bieg(pr.slot)
	if slot: pisz(x, 102, w, tr("Zapis %d: %s pkt") % [pr.slot + 1, Profil.nf(pr.stat.pkt)], 14)
	plyta("plyta", x, 124, w, 46, Color(.55, .58, .5)); for i in 3: var q := x + 12 + i * 126; pisz(q, 126, 120, ["Rekord fal", "Misje", "Zniszczone"][i], zmiesc(["Rekord fal", "Misje", "Zniszczone"][i], 13, 114, false)); pisz(q, 142, 120, [Profil.nf(pr.rekord), "%d/4" % pr.ukonczone, Profil.nf(pr.stat.zniszczone)][i], 21, ZLOTY, 0, true)
	guz(x, 178, w, 47, "Nowa gra" if slot == null else "Kontynuuj misję" if bieg else "Kampania", "i_go", glowny, 22, "glowny", 28)
	var l := []; if any: l.append(["Nowa gra", "i_mNew", zapisy.bind("nowa")])
	if bieg: l.append(["Misje", "i_mMis", mapa.bind(int(bieg.misja))])
	if any: l.append(["Wczytaj", "i_mLoad", zapisy.bind("wczytaj")])
	l.append(["Fale", "i_mWave", g.zacznij.bind(-1)]); rzad(x, 232, w, 39, l); var n := akt.jest()
	if g.sklep.aktywny: rzad(x, 278, w, 39, [["Opcje", "i_mOpt", opcje.bind("gra")], ["Jak grać", "i_mHelp", opcje.bind("pomoc")]] + ([] if g.sklep.kupiona else [["Pełna wersja", "i_mNew", pelna.bind(mini(pr.ukonczone, 3)), "plyta_nowa"]]))
	else: rzad(x, 278, w, 39, [["Opcje", "i_mOpt", opcje.bind("gra")], ["Jak grać", "i_mHelp", opcje.bind("pomoc")], [tr("Nowa wersja %s") % str(akt.dane.get("nazwa", "")) if n else "Aktualizacja", "i_mUpd", aktualizuj if n else opcje.bind("akt"), "plyta_nowa" if n else "plyta"]])
func rzad(x: float, y: float, w: float, h: float, l: Array) -> void:
	var q := (w - 9.0 * (l.size() - 1)) / l.size(); for i in l.size(): var t: String = l[i][0]; guz(x + i * (q + 9), y, q, h, t, l[i][1] if q > 105 or szer(t, 13, true) < q - 34 else "", l[i][2], 14 if szer(t, 14, true) < q - 30 else 11.5, l[i][3] if l[i].size() > 3 else "plyta")
func przerwa(z: Zasady) -> void: # pauza, wygrana, porażka
	pole(0, 0, W, H, Color(0, 0, 0, .32)); var x := x0 + 40; const w := 430.0; var k := g.stan == Widok.Stan.KONIEC; var ok := z.faza == Zasady.Faza.WYGRANA; var nz := z.pl.nazwa; var t := "Pauza"; var i := tr("%s: %s pkt w tej misji, razem %s.") % [nz, Profil.nf(z.punkty), Profil.nf(z.suma())] if z.kampania else tr("Fala %d, wynik %s.") % [z.fala, Profil.nf(z.punkty)]; var b := "Leć dalej"
	if k and ok:
		t = "Misja wykonana"; b = "Następna misja" if z.misja < 3 else "Zagraj jeszcze raz"; i = tr("%s: %s punktów, razem masz %s.") % [nz, Profil.nf(z.punkty), Profil.nf(z.suma())]
		for s in g.d.smiglowce: if s.misja == z.misja + 1: i += "\n" + tr("Nowy śmigłowiec: %s.") % s.nazwa if s.id in g.pr.zdobyte() else "\n" + tr("%s: w pełnej wersji gry.") % s.nazwa if g.pr.platny(s) else "\n" + tr("%s: od %s pkt, masz %s.") % [s.nazwa, Profil.nf(s.cena), Profil.nf(g.pr.stat.pkt)]
	elif k:
		t = "Samolot zniszczony" if z.powod == "samolot" else "Zestrzelony"; b = "Powtórz misję" if z.kampania else "Zagraj jeszcze raz"
		i = "%s: %s." % [nz, tr({"samolot": "samolot został zniszczony", "okret": ["okręt zatonął, bo wyrzutnie na plaży strzelały za długo", "śmigłowce wroga zatopiły lotniskowiec", "rakiety balistyczne zatopiły lotniskowiec", "łodzie podwodne zatopiły lotniskowiec"][maxi(0, z.misja)]}.get(z.powod, "straciłeś wszystkie śmigłowce"))] if z.kampania else tr("Wynik %s, fala %d.%s") % [Profil.nf(z.punkty), z.fala, " " + tr("Nowy rekord!") if g.rekordowo else ""]
	pisz(x, 44, 600, t, zmiesc(t, 42, 520, true), KREM, 0, true); pisz(x, 98, w, i, zmiesc(i, 16, w, false, 2)); guz(x, 142, w, 54, b, "i_go", glowny, 25, "glowny", 31); var y := 204.0
	if not k and z.kampania: guz(x, y, w, 44, "Zapisz", "i_mSave", zapisy.bind("zapisz")); y += 52
	if k and not ok and z.kampania and g.pr.bieg(g.pr.slot): guz(x, y, w, 44, "Wczytaj", "i_mLoad", zapisy.bind("wczytaj")); y += 52
	rzad(x, y, w, 44, [["Opcje", "i_mOpt", opcje.bind("gra")], ["Wyjść bez zapisu?" if pewny else "Lobby", "i_mLobby", do_lobby]])

func wybor(z: Zasady) -> void:
	pole(0, 0, W, H, Color(0, 0, 0, .28)); var pr := g.pr; var l := pr.dostepne(); var X := x0 + 24; pisz(X, 8, 600, "Wybierz śmigłowiec", zmiesc("Wybierz śmigłowiec", 32, 560, true), KREM, 0, true); var sw := x1 - 24 - X - 108; var w := (sw - 6.0 * 4) / 5; const h := 238.0; const y := 104.0
	for i in 5:
		var c := g.d.smiglowce[i]; var on: bool = c.id == pr.stat.smiglowiec; var ma: bool = c.id in l; var x := X + i * (w + 6); if on: pole(x - 2.5, y - 2.5, w + 5, h + 5, KREM)
		pole(x, y, w, h, CIEMNY); if g.pokaz: var t := g.pokaz.get_texture(); var q := minf(w, 58.0 * Pokaz.SZ / Pokaz.WY); draw_texture_rect_region(t, R(x + (w - q) / 2, y + 2, q, q * Pokaz.WY / Pokaz.SZ), Rect2(i * Pokaz.SZ, 0, Pokaz.SZ, Pokaz.WY), Color(1, 1, 1, 1.0 if ma else .35))
		var kol := KREM if ma else Color(KREM, .55); pisz(x + 9, y + 58, w, c.nazwa, 17.5, kol, 0, true); if c.id in z.nowe: pole(x + w - 40, y + 5, 35, 16, CZERWONY); srodkiem(x + w - 40, y + 5, 35, 16, "Nowy", 10.5)
		var yy := y + 84; var pl: bool = not ma and pr.platny(c); if pl: pisz(x + 9, yy - 2, w - 12, "Pełna wersja", zmiesc("Pełna wersja", 12.5, w - 14, false), ZLOTY); yy += 17; dotyk(x, y, w, h, pelna.bind(1))
		elif not ma: pisz(x + 9, yy - 2, w - 12, tr("%s / %s pkt") % [Profil.nf(pr.stat.pkt), Profil.nf(c.cena)] if pr.brama(c) else "Zdobądź " + c.lup, 12.5, ROZ); yy += 17 if szer("Zdobądź " + c.lup, 12.5, false) < w - 12 or pr.brama(c) else 30
		for o in [["Szybkość", 1.0], ["Pancerz", .55 / c.rany], ["Paliwo", c.bak / 200], ["Miejsca", c.miejsca / 8.0]]:
			var bw := minf(44, w * .36); pisz(x + 9, yy, w, o[0], zmiesc(o[0], 12.5, w - bw - 22, false), kol); for j in 5: var bx: float = x + w - bw - 8 + j * bw / 5; pole(bx, yy + 5, bw / 5 - 1, 8, Color(1, 1, 1, .16)); pole(bx, yy + 5, (bw / 5 - 1) * clampf(o[1] * 5 - j, 0, 1), 8, kol)
			yy += 17
		pisz(x + 9, yy + 3, w - 14, c.opis, zmiesc(c.opis, 12.5, w - 14, false, int((y + h - yy - 6) / 16)), kol); if ma: dotyk(x, y, w, h, func(): pr.stat.smiglowiec = c.id)
	guz(x1 - 24 - 98, y, 98, h, "Dalej" if z.kampania and z.nastepny() == null else "Startuj", "", func(): pr.zapisz(); z.wybierz(), 18, "czerwony")

# ---------- opcje, zapisy, mapa, aktualizacja ----------
func rysuj_opcje() -> void:
	var o := okienko(minf(680, W - 24), 336); var x := o.x; var y := o.y; var w := minf(680, W - 24); dotyk(0, 0, W, H, func(): pass); pole(x, y, w, 48, Color(.12, .07, .07)); var q := (w - 52) / karty().size(); var i := 0
	for k in karty():
		if k == karta: pole(x + i * q, y, q, 48, CIEMNY); pole(x + i * q, y + 45, q, 3, CZERWONY)
		srodkiem(x + i * q, y, q, 46, KARTY[k], 15); dotyk(x + i * q, y, q, 48, opcje.bind(k)); i += 1
	for s in [1, -1]: draw_line(Vector2(x + w - 33, y + 24 - 7 * s) * S, Vector2(x + w - 19, y + 24 + 7 * s) * S, KREM, 2 * S, true)
	dotyk(x + w - 52, y, 52, 48, zamknij); y += 56; var p: Dictionary = g.pr.opcje; var X := x + w - 18; var wiersz := func(t: String, l: Array, k: String) -> void: pass
	var L := []
	match karta:
		"gra": L = [["Zapis kampanii", [["Automatyczny", "auto"], ["Ręczny", "reczny"]], "zapis"], ["Drążek lotu", [["Po lewej", 1], ["Po prawej", 0]], "lewy"], ["Wstrząsy ekranu", TN, "wstrzas"], ["Wibracje", TN, "wibracje"], ["Tryb deweloperski (wszystkie plansze i śmigłowce)", TN, "dev"]]; if g.sklep.aktywny: L.pop_back()
		"grafika": L = [["Jakość grafiki", [["Auto", "auto"], ["Niska", "low"], ["Średnia", "mid"], ["Wysoka", "high"]], "grafika"], ["Cienie", TN, "cienie"], ["Licznik klatek", TN, "klatki"]]
		"dzwiek": L = [["Dźwięk", [["Włączony", 0], ["Wyciszony", 1]], "wycisz"], ["Głośność ogólna", [], "ogolna"], ["Muzyka", [], "muzyka"], ["Strzały i wybuchy", [], "strzaly"], ["Silnik śmigłowca", [], "silnik"]]
		"pomoc": przewijane(x + 20, y, w - 40, 268); return
		"jezyk":
			var l := ["auto"] + Jezyk.LISTA.keys(); for j in l.size():
				var on: bool = p.jezyk == l[j]; var cw := (w - 46) / 2; var cx := x + 20 + (j % 2) * (cw + 6); var cy := y + 6 + (j >> 1) * 64; pole(cx, cy, cw, 56, KREM if on else JASNY); srodkiem(cx + 6, cy, cw - 12, 56, tr("Automatycznie (%s)") % Jezyk.LISTA[Jezyk.wykryj()] if j == 0 else Jezyk.LISTA[l[j]], 18, CIEMNY if on else KREM, false, false); dotyk(cx, cy - 2, cw, 60, ustaw.bind("jezyk", l[j]))
			return
		"akt":
			srodkiem(x, y + 10, w, 40, tr("Wersja %s") % akt.nazwa, 28, KREM, true); srodkiem(x, y + 62, w, 40, {"nic": "Sprawdź, czy jest nowa wersja gry.", "sprawdzam": "Sprawdzam…", "pobieram": "Pobieram nową wersję…", "aktualna": "Masz najnowszą wersję.", "blad": akt.blad, "gotowa": "Aktualizacja gotowa. Zamknij grę i otwórz ją ponownie."}.get(akt.stan, tr("Dostępna jest wersja %s.") % akt.dane.get("nazwa", "")), 16)
			if akt.stan != "sprawdzam": guz(x + w / 2 - 150, y + 120, 300, 50, "Zobacz zmiany i zaktualizuj" if akt.jest() else "Sprawdź aktualizacje", "", aktualizuj if akt.jest() else akt.sprawdz.bind(1), 16, "czerwony")
			return
	for r in L:
		var hh := 54.0; if r[1].size(): var lx := segment(X, y + 6, 42, r[1], p[r[2]], func(v, k = r[2]): ustaw(k, v)); srodek_l(x + 20, y, hh, r[0], zmiesc(r[0], 16, lx - x - 32, false))
		else:
			srodek_l(x + 20, y, hh, r[0], zmiesc(r[0], 16, w - 310, false)); var v: int = p[r[2]]; for s in [-1, 1]: var bx := X - 262 + (0 if s < 0 else 164); pole(bx, y + 6, 42, 42, JASNY); srodkiem(bx, y + 6, 42, 40, "−" if s < 0 else "+", 22, KREM, false, false); dotyk(bx - 3, y + 3, 48, 48, ustaw.bind(r[2], clampi(v + s, 0, 10)))
			pole(X - 212, y + 21, 106, 12, JASNY); pole(X - 212, y + 21, 106 * v / 10.0, 12, ZLOTY); pisz(X - 52, y + 17, 52, "%d%%" % (v * 10), 15, KREM, 2)
		pole(x + 20, y + hh, w - 40, 1, Color(1, .95, .86, .14)); y += hh + 1
func srodek_l(x: float, y: float, h: float, t: String, r := 16.0) -> void: var px := maxi(8, roundi(r * S)); pisz(x, y + (h - (tekst.get_ascent(px) + tekst.get_descent(px)) / S) / 2, 500, t, r)

func rysuj_zapisy() -> void:
	var w := minf(700, W - 24); var o := okienko(w, 324); dotyk(0, 0, W, H, func(): pass); var x := o.x + 18; var y := o.y; var pr := g.pr; w -= 36; pisz(x, y + 10, w, {"nowa": "Nowa gra", "wczytaj": "Wczytaj grę", "zapisz": "Zapisz grę"}[na_co], 27, KREM, 0, true); y += 50
	if na_co != "zapisz":
		srodek_l(x, y, 42, "Tryb zapisu"); segment(x + w + 2, y, 42, [["Automatyczny", "auto"], ["Ręczny", "reczny"]], pr.opcje.zapis, func(v): ustaw("zapis", v)); y += 46
		var op := "Gra zapisuje się sama w trakcie misji. Po utracie wszystkich śmigłowców misja zaczyna się od nowa." if pr.opcje.zapis == "auto" else "Zapisujesz w pauzie przyciskiem Zapisz. Do zapisu możesz wracać dowolnie często."; pisz(x, y, w, op, zmiesc(op, 14.5, w, false)); y += 28
	var h := o.y + 324 - 66 - y; var q := (w - 16) / 3
	for i in 3:
		var p = pr.sloty[i]; var X := x + i * (q + 8); var pusty: bool = p == null; var ask := pytam == i; if i == pr.slot and not pusty and not ask: pole(X - 2, y - 2, q + 4, h + 4, KREM)
		pole(X, y, q, h, CZERWONY if ask else JASNY if not (pusty and na_co == "wczytaj") else Color(JASNY, .5)); pisz(X + 12, y + 8, q, "Nadpisać?" if ask else tr("Zapis %d") % (i + 1), zmiesc("Nadpisać?" if ask else tr("Zapis %d") % (i + 1), 19, q - 20, true), KREM, 0, true); var yy := y + 36
		var t := "Pusty"; if ask: t = "Dotknij jeszcze raz. Ten zapis przepadnie."
		elif not pusty:
			var b = pr.bieg(i); var st: Dictionary = b.stat if b else p.stat; var c := g.d.smiglowiec(st.smiglowiec); var czas := Time.get_datetime_dict_from_unix_time(int(p.get("czas", 0)) + Time.get_time_zone_from_system().bias * 60)
			t = tr("%s, %s pkt\n%s\n%d.%02d, %02d:%02d") % [c.nazwa, Profil.nf(int(st.pkt)), tr("%s, życia %d") % [g.d.plansze[int(b.misja)].nazwa, int(b.zycia)] if b else tr("Między misjami"), czas.day, czas.month, czas.hour, czas.minute]
		pisz(X + 12, yy, q - 18, t, zmiesc(t, 14, q - 18, false, 4)); dotyk(X, y, q, h, wybor_zapisu.bind(i))
	guz(x, o.y + 324 - 58, w, 44, "Wróć", "", zamknij, 16)

func rysuj_akt() -> void:
	var o := okienko(470, 330); var gotowa := akt.stan == "gotowa"; dotyk(0, 0, W, H, func(): pass); pisz(o.x + 18, o.y + 12, 440, "Aktualizacja gotowa" if gotowa else tr("Nowa wersja %s") % str(akt.dane.get("nazwa", "")), 25, ZLOTY, 0, true); var y := o.y + 50
	if akt.blad and akt.stan == "nowa": pisz(o.x + 18, y, 434, akt.blad, 14, ROZ); y += 38
	if gotowa: przewijak.visible = false; pisz(o.x + 18, y, 434, "Gra się teraz zamknie. Otwórz ją ponownie, a uruchomi się nowa wersja. Zapisy zostają.", 17); guz(o.x + 18, o.y + 330 - 62, 434, 46, "OK, zamknij grę", "", func(): g.pr.zapisz(); get_tree().quit(), 17, "czerwony"); return
	przewijane(o.x + 18, y, 434, o.y + 330 - 72 - y, 16)
	if akt.stan == "pobieram": pole(o.x + 18, o.y + 285, 434, 12, JASNY); pole(o.x + 18, o.y + 285, 434 * akt.postep() / 100.0, 12, ZLOTY); srodkiem(o.x + 18, o.y + 298, 434, 24, tr("Pobieram… %d%%") % akt.postep(), 14); return
	guz(o.x + 18, o.y + 330 - 62, 211, 46, "Później", "", zamknij, 16); guz(o.x + 241, o.y + 330 - 62, 211, 46, "OK", "", akt.instaluj, 18, "czerwony")

func rysuj_sklep() -> void:
	const w := 520.0; const h := 330.0; var o := okienko(w, h); var s: Node = g.sklep; dotyk(0, 0, W, H, func(): pass); var x := o.x + 20; var y := o.y; const q := w - 40
	pisz(x, y + 12, q, "Dziękujemy!" if s.kupiona else "Pełna wersja", 28, ZLOTY, 0, true); y += 56
	if s.kupiona:
		pisz(x, y, q, "Pełna wersja jest odblokowana. Wszystkie misje i śmigłowce czekają.", 17); guz(x, o.y + h - 66, q, 48, "Gramy", "i_go", po_zakupach, 20, "czerwony"); return
	for t in ["Trzy kolejne misje: Jungle Strike, City Hit i Air Force Down", "Śmigłowce Cobra, Apache i Comanche", "Pojedynki z Kolosem, Behemotem i F-35", "Płacisz raz. Bez reklam i bez abonamentu"]: kolo(Vector2(x + 6, y + 11), 3.5, CZERWONY); var r := zmiesc(t, 16, q - 22, false); pisz(x + 20, y, q - 20, t, r); y += 29
	if s.info: pisz(x, y + 8, q, s.info, zmiesc(s.info, 14.5, q, false, 2), ROZ)
	y = o.y + h - 118; if s.stan in ["kupuje", "lacze"] or s.po_polaczeniu: srodkiem(x, y, q, 48, "Łączę ze Sklepem Play…", 17)
	elif s.stan != "czeka": guz(x, y, q, 48, tr("Odblokuj za %s") % s.cena if s.cena.strip_edges() else "Odblokuj", "", s.kup, 20, "czerwony")
	guz(x, o.y + h - 58, q / 2 - 5, 42, "Przywróć zakup", "", s.przywroc, 15); guz(x + q / 2 + 5, o.y + h - 58, q / 2 - 5, 42, "Później", "", zamknij, 15)
func rysuj_odprawe() -> void:
	pole(0, 0, W, H, Color(.17, .11, .1, .6)); pola.clear(); dotyk(0, 0, W, H, func(): pass); var x := x0 + 10; var w := x1 - x0 - 20; var mw := minf(w * .51, 420); var zywa := g.stan == Widok.Stan.MAPA; pole(x, 10, w, 340, CIEMNY); plotno.position = Vector2(x, 10) * S; plotno.size = Vector2(mw, 340) * S; plotno.queue_redraw()
	var X := x + mw + 18; var q := w - mw - 36; var y := 22.0
	if not zywa:
		for i in 4:
			var ma: bool = i <= g.pr.ostatnia(); var bx := X + (i % 2) * (q / 2 + 2); var by := y + (i >> 1) * 44; var on := i == sel; pole(bx, by, q / 2 - 2, 40, KREM if on else JASNY if ma else Color(JASNY, .5)); srodkiem(bx, by - (6 if not ma else 0), q / 2 - 2, 40, g.d.plansze[i].nazwa, 15, CIEMNY if on else KREM if ma else Color(KREM, .5), false, false); if not ma: srodkiem(bx, by + 18, q / 2 - 2, 16, tr("Najpierw ukończ %s") % g.d.plansze[i - 1].nazwa, 9.5, Color(KREM, .6), false, false)
			if ma: dotyk(bx, by, q / 2, 42, func(): sel = i; opis_misji())
		y += 92
	pisz(X, y, q, g.d.plansze[sel].nazwa, 25, KREM, 0, true); y += 34; przewijane(X, y, q, 286 - y, 15)
	if zywa: guz(X, 296, q, 44, "Leć dalej", "", zamknij_mape, 19, "czerwony")
	elif not g.sklep.wolno(sel): guz(X, 296, q * .36 - 5, 44, "Wróć", "", zamknij_mape, 16); guz(X + q * .36 + 5, 296, q * .64 - 5, 44, "Pełna wersja", "", func(): var n := sel; zamknij_mape(); pelna(n), 19, "czerwony")
	else: guz(X, 296, q * .36 - 5, 44, "Wróć", "", zamknij_mape, 16); guz(X + q * .36 + 5, 296, q * .64 - 5, 44, "Startuj", "", func(): var n := sel; zamknij(); g.zacznij(n), 19, "czerwony")

const MAPY := [["c98650", "e8b676", "b06a45"], ["3f6d38", "7fa957", "4b6b3c"], ["59635a", "a9ab97", "6d7478"], ["5f7a45", "94a86a", "78828a"]]
func rysuj_mape() -> void: # mapa taktyczna, obrócona tak jak widok gry
	var K := plotno; var w := K.size.x; var h := K.size.y; var m := g.d.plansze[sel]; var zywa := g.stan == Widok.Stan.MAPA; var z := g.g; var kol := []; for c in MAPY[sel]: kol.append(Color(c))
	var q := minf(w, h) / 545; var T := func(a: float, b: float) -> Vector2: return Vector2(w / 2 + ((a - b) * .7071 - 116) * q, h / 2 + ((a + b) * .7071 + 112) * q)
	K.draw_rect(Rect2(Vector2.ZERO, K.size), Color("17606c")); var L := PackedVector2Array([T.call(-700.0, -1500.0)]); var N := PackedVector2Array([T.call(-123.0, -405.0)])
	for i in range(-70, 71): var a := i * 10.0; L.append(T.call(a, Zasady.brzeg(a))); if absf(a) < 125: N.append(T.call(clampf(a, -123, 123), Zasady.brzeg(a)))
	L.append(T.call(700.0, -1500.0)); N.append(T.call(123.0, -405.0)); K.draw_colored_polygon(L, kol[0]); K.draw_colored_polygon(N, kol[1])
	for o in m.przeszkody:
		if o.w > 0: K.draw_colored_polygon(PackedVector2Array([T.call(o.x - 5.5, o.y - 4.5), T.call(o.x + 5.5, o.y - 4.5), T.call(o.x + 5.5, o.y + 4.5), T.call(o.x - 5.5, o.y + 4.5)]), kol[2])
		elif o.z > 3 and o.z != 8: K.draw_circle(T.call(o.x, o.y), o.z * q, Color("2f9d9b") if o.z == 11 else kol[2], true, -1, true)
	for r in m.rzeki:
		var l := PackedVector2Array(); for p in r: l.append(T.call(p.x, p.y))
		K.draw_polyline(l, Color("2f8f9d"), maxf(3, 11 * q), true)
	if sel == 3: K.draw_colored_polygon(PackedVector2Array([T.call(-15.0, -396.0), T.call(15.0, -396.0), T.call(15.0, 48.0), T.call(-15.0, 48.0)]), Color("3f444a"))
	for e in m.odcinki: K.draw_line(T.call(m.wezly[e.x].x, m.wezly[e.x].y), T.call(m.wezly[e.y].x, m.wezly[e.y].y), Color(["755a50", "755a50", "4b4e54", "c3c8c6"][sel]), maxf(1.6 * S, 5 * q), true)
	var P := g.d.ladowisko; K.draw_colored_polygon(PackedVector2Array([T.call(P.x - 37, P.z - 7), T.call(P.x + 10, P.z - 7), T.call(P.x + 20, P.z - 1), T.call(P.x + 10, P.z + 5), T.call(P.x - 37, P.z + 5)]), Color("3a4247"))
	var napisz := func(t: String, p: Vector2, c: Color, r: float) -> void: var px := roundi(r * S); var s := tekst.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px); K.draw_string(tekst, p + Vector2(-s.x / 2, px * .36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)
	var kropka := func(p: Vector2, r: float, c: Color, ob_: Color) -> void: K.draw_circle(p, (r + 1.5) * S, ob_, true, -1, true); K.draw_circle(p, r * S, c, true, -1, true)
	napisz.call(tr("Okręt"), T.call(P.x + 48, P.z - 16), KREM, 13); var CZ := Color(.17, .11, .1); var rz := z.rzeczy.map(func(i): return [i.rodzaj, i.x, i.z]) if zywa else m.skrzynki
	for i in rz: if i[0] in ["fuel", "ammo", "armor"]: var p: Vector2 = T.call(i[1], i[2]); kropka.call(p, 5, g.d.rzeczy[i[0]][1], CZ); napisz.call(tr({"fuel": "P paliwo", "ammo": "A amunicja", "armor": "+ pancerz"}[i[0]])[0], p, CZ, 9.5)
	for i in (z.wrogowie.filter(func(o): return o.k.id == "camp").map(func(o): return ["", o.x, o.z]) if zywa else m.wrogowie.filter(func(o): return o[0] == "camp")): var p: Vector2 = T.call(i[1], i[2]); kropka.call(p, 6.5, Color("7dff9a"), CZ); napisz.call(tr("J jeńcy")[0], p, CZ, 11.5)
	var znak := func(a: float, b: float, i: int) -> void: var p: Vector2 = T.call(a, b); kropka.call(p, 8, CZERWONY, KREM); napisz.call(str(i + 1), p, Color.WHITE, 11.5)
	for i in m.cele.size():
		var c: Array = m.cele[i]
		match c[0]:
			"plane": if not zywa or z.eskorta(): znak.call(z.samolot.x if zywa else 0.0, z.samolot.z if zywa else m.samolot, i)
			"tag": for o in (z.wrogowie.filter(func(o): return o.tag == c[1]).map(func(o): return ["", o.x, o.z]) if zywa else m.wrogowie.filter(func(o): return o[3] == c[1])): if o[1] != 0 or o[2] != 0: znak.call(o[1], o[2], i)
			_: for o in (z.rzeczy.map(func(r): return [r.rodzaj, r.x, r.z]) if zywa else []): if o[0] == c[1] or c[0] == "save" and o[0] == "man": znak.call(o[1], o[2], i)
	if zywa: kropka.call(T.call(z.x, z.z), 5, Color("7dff9a"), CZ)
	var ly := h - 66 * S; for t9 in ["J jeńcy", "P paliwo", "A amunicja", "+ pancerz"]: var t := tr(t9); var px := roundi(12.5 * S); var s := tekst.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px); K.draw_string(tekst, Vector2(w - s.x - 10 * S, ly), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, KREM if sel else CZ); ly += 16 * S

# ---------- panel gry ----------
func na_ekran(p: Vector3) -> Vector2: return g.kamera.unproject_position(p) / S
static func kier(a: float, b: float) -> Vector2: return Vector2(a - b, a + b) * .7071
func zegar(c: Vector2, v: float, n: String, k: Color, malo: bool) -> void:
	v = clampf(v, 0, 1); kolo(c, 29, Color(.09, .1, .07, .95)); const N := 11; for i in N: var a := deg_to_rad(140 + i * 260.0 / N); var on := v * N > i; draw_arc(c * S, 23 * S, a + .035, a + deg_to_rad(260.0 / N) - .035, 6, (CZERWONY if malo else k) if on else Color(1, 1, 1, .1), 6 * S, true)
	srodkiem(c.x - 30, c.y - 11, 60, 24, str(ceili(v * 100)), 19, ROZ if malo else k, true); srodkiem(c.x - 34, c.y + 24, 68, 14, n, 12.5)
func pasek(x: float, y: float, w: float, v: float, malo: bool) -> void: for i in 10: pole(x + i * w / 10, y, w / 10 - 1.5, 9, (CZERWONY if malo else ZLOTY) if v * 10 > i else Color(1, 1, 1, .13))

func gra(z: Zasady) -> void:
	var X := lewa(0, 160) + 10; var c := z.nastepny(); var zl := z.eskorta() and (z.at_cel == null or z.at_st == 2); var bar := zl or z.kampania and z.wrogowie.any(func(w): return w.k.id == "shore") or z.at_cel and z.at_st < 2; var cel := z.opis_ataku() if z.opis_ataku() else "%s %d/%d" % [tr(c.tekst), c.ile - z.zostalo(c), c.ile] if c else "Wróć na okręt" if z.kampania else tr("Fala %d, cele %d/%d") % [z.fala, z.razem - z.wrogowie.size(), z.razem] if z.wrogowie.size() else tr("Fala %d ukończona") % z.fala
	var cr := zmiesc(cel, 13.5, 154, false, 2); var dwa := szer(cel, cr, false) > 154; var hh := (128.0 if dwa else 112.0) + (16 if bar else 0); obraz("panel", X - 2, 10, 172, hh); var pk := Profil.nf(z.suma() if z.kampania else z.punkty); var pr2 := 17.0; while z.kampania and szer(pk, pr2, true) > 58 and pr2 > 9: pr2 -= .5
	pisz(X + 13, 13 + (17 - pr2) * .75, 90, pk, pr2, ZLOTY, 0, true)
	if z.kampania: obraz("i_go", X + 74, 18, 14, 12, Color(KREM, .75)); pisz(X + 90, 15, 20, str(z.zycia), 14, KREM, 0, true); kolo(Vector2(X + 116, 20), 2.6, Color(KREM, .75)); pole(X + 113, 23.5, 6, 7, Color(KREM, .75)); pisz(X + 122, 15, 42, "%d/%d" % [z.ludzie, z.s.miejsca], 14, KREM, 0, true)
	zegar(Vector2(X + (45 if z.kampania else 84), 63), z.hp / 100, "Pancerz", LIMONKA if z.hp >= 65 else ZLOTY, z.hp < 35); if z.kampania: zegar(Vector2(X + 123, 63), z.paliwo / z.s.bak, "Paliwo", MORSKI, z.paliwo < Zasady.MALO)
	pisz(X + 9, 102, 154, cel, cr, ROZ); if bar: pisz(X + 9, 101 + (33 if dwa else 17), 60, "Samolot" if zl else "Okręt", zmiesc("Samolot" if zl else "Okręt", 12.5, 51, false)); var v := z.samolot.hp / Zasady.PHP if zl else z.okret / 100; pasek(X + 62, 107 + (33 if dwa else 17), 98, v, v < .4)
	radar(z); var tx := x1 - 130 - 212
	for i in 4:
		var bx := tx + i * 56 - 10; obraz("kafel", bx - 4, 8, 56, 56); if i == 0: srodkiem(bx, 15, 48, 16, "View", 11.5); srodkiem(bx, 29, 48, 22, "x%d" % g.pr.opcje.widok, 17, ZLOTY, true)
		else: obraz(["", "i_mapa", "i_dzwiek", "i_pauza"][i], bx + 13, 25, 22, 22, Color(1, 1, 1, .35 if i == 2 and g.pr.opcje.wycisz else 1.0))
		dotyk(bx, 8, 54, 56, [widok, mapa.bind(0) if z.kampania else g.pauza, func(): ustaw("wycisz", 1 - g.pr.opcje.wycisz), g.pauza][i])
	for q in g.napisy: var p := na_ekran(q[0]); pisz(p.x - 120, p.y - 14 - q[2] * 38, 240, q[1], 18, Color(1, .93, .7, 1 - q[2] * q[2]), 1, true)
	if z.namiar and z.martwy <= 0: znacznik(z.namiar)
	strzalka(z)
	if g.baner_t > 0:
		var a := clampf(g.baner_t * 2, 0, 1); var bw := tx - 24 - (X + 172); var r := 25.0; while szer(g.baner[0], r, true) > bw and r > 11: r -= 1
		if g.baner_t > 0: pisz(X + 176, 9, bw, g.baner[0], r, Color(KREM, a), 1, true); pisz(X + 176, 12 + r * 1.25, bw, g.baner[1], zmiesc(g.baner[1], 14.5, bw, false, 2), Color(KREM, a), 1)
	var t := z.ostrzezenie(); if t: ostrzez(73, t, 21, true)
	var bs := boss(z); var b := z.braki(); if b.size() and (t == "" or t == "Wciągam…"): var y := H - 62 - (40 if bs else 0); ostrzez(y - 3, b[0], 22, true); ostrzez(y + 24, b[1], 16.5, false)
	obsluga(z); if g.stan != Widok.Stan.GRA or okno: return
	var d0 := srodek if drazek >= 0 else Vector2(lewa(210, H) + 72 if g.pr.opcje.lewy else x1 - 88, H - 76); obraz("drazek", d0.x - 66, d0.y - 66, 132, 132); var gk := d0 + wych * 50; obraz("galka", gk.x - 33, gk.y - 33, 66, 66)
	amunicja(z, 10 + hh); pad(ogien, "", z.amunicja >= 1); pad(lekkie, "", z.lekkie >= 1); if z.s.ciezkie: pad(ciezkie, "", z.ciezkie >= 1)
	pad(flary, tr("%d s") % ceili(z.cd_flar) if z.cd_flar > 0 else "Flary", z.cd_flar <= 0); if z.kampania: pad(atak, "2000", z.atak_gotowy())
func amunicja(z: Zasady, dol: float) -> void: # zapas broni nad przyciskami: ikona i liczba; brak miga na czerwono
	var l := [["i_ogien", 14.0, 20.0, z.amunicja, z.s.pociski], ["i_lekkie", 11.0, 18.0, z.lekkie, z.s.lekkie]]; if z.s.ciezkie: l.append(["i_ciezkie", 25.0, 28.0, z.ciezkie, z.s.ciezkie]) # ikona, jej wysokość, wysokość wiersza, ile, z ilu
	const WW := 78.0; var h := 6.0; for q in l: h += q[2]
	var x := x1 - WW - 8; var y := H - 163 - h
	if not g.pr.opcje.lewy: y = maxf(dol + 3, H - 143 - h); x = x0 + (80 if y + h < H - 138 else 142)
	pole(x, y, WW, h, Color(.08, .1, .06, .72)); pole(x, y, 3, h, ZLOTY); var ry := y + 3
	for i in l.size():
		var q: Array = l[i]; var hw: float = q[2]; var bez: bool = i == 0 and not z.kampania; var malo: bool = not bez and q[3] < maxf(1, q[4] * .2); var k := CZERWONY.lerp(KREM, .5 + .5 * sin(z.czas * 9)) if malo and q[3] < 1 else ROZ if malo else KREM
		var t: Texture2D = ob[q[0]]; var ih: float = q[1]; var iw := ih * t.get_width() / t.get_height(); obraz(q[0], x + 19 - iw / 2, ry + (hw - ih) / 2, iw, ih); ry += hw
		if not bez: pisz(x, ry - hw / 2 - 11.6, WW - 9, str(int(q[3])), 16, k, 2, true); continue
		var os := PackedVector2Array(); for j in 33: var u := TAU * j / 32; var m := 1 + sin(u) ** 2; os.append(Vector2(x + WW - 21 + 11 * cos(u) / m, ry - hw / 2 + 13 * sin(u) * cos(u) / m) * S) # znak nieskończoności: w falach amunicja się nie kończy
		draw_polyline(os, KREM, 2.4 * S, true)
func pad(b: Guzik, t: String, ok: bool) -> void: var on := b.palec >= 0; var r := b.r * (.95 if on else 1.0) + 8; obraz(b.id, b.c.x - r, b.c.y - r, r * 2, r * 2, Color(1.3, 1.3, 1.3) if on else Color.WHITE if ok else Color(.55, .55, .55, .9)); srodkiem(b.c.x - b.r, b.c.y + b.r * .2, b.r * 2, b.r * .5, t, clampf(b.r * .36, 11.5, 16.5) - (2 if t.length() > 6 else 0), KREM if ok else Color(KREM, .6), true)
func znacznik(w: Zasady.Wrog) -> void:
	var p := na_ekran(Vector3(w.x, w.y if w.k.lata else 1.2, w.z)); const R9 := 23.0; const L := 11.0
	for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: var q: Vector2 = p + s * R9; draw_line(q * S, (q - Vector2(s.x * L, 0)) * S, KREM, 2.5 * S); draw_line(q * S, (q - Vector2(0, s.y * L)) * S, KREM, 2.5 * S)
	for s in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line((p + s * 9) * S, (p + s * 17) * S, ROZ, 2.2 * S)
	pole(p.x - 22, p.y - 33, 44, 5, Color(0, 0, 0, .5)); pole(p.x - 22, p.y - 33, 44 * clampf(w.hp / w.k.hp, 0, 1), 5, CZERWONY)
func boss(z: Zasady) -> bool:
	if not z.kampania: return false
	var l := z.wrogowie.filter(func(w): return (w.k.kolos or w.k.behemot or w.k.id == "f35" or w.k.klapa or w.k.id == "fort") and Vector2(w.x - z.x, w.z - z.z).length() < 70); var m: Zasady.Wrog = null; var dz := 0; var hp := 0.0; var otw := true
	for w in l:
		hp += w.hp; if w.k.kolos or w.k.behemot or w.k.id == "f35": m = w
		if w.k.klapa: dz += 1; otw = otw and w.otwarty
	if l.is_empty() or m and m.up < 1 or not m and not otw: return false
	var mx := m.k.hp if m else 0.0; if m == null: for w in z.pl.wrogowie: if w[0] in ["fort", "fgun", "frak"]: mx += g.d.rodzaje[w[0]].hp
	var y := H - 44; pole(W / 2 - 150, y, 300, 34, Color(.12, .11, .09, .85)); srodkiem(W / 2 - 150, y + 1, 300, 18, m.k.nazwa if m else tr("Twierdza: zostało dział %d") % dz if dz else "Twierdza bez osłony", 14, KREM, true); pole(W / 2 - 140, y + 21, 280, 7, Color(1, 1, 1, .15)); pole(W / 2 - 140, y + 21, 280 * clampf(hp / mx, 0, 1), 7, CZERWONY); return true
func obsluga(z: Zasady) -> void:
	if z.obsluga <= 0: return
	var x := W / 2 - 130; var y := 210.0; var l := [["Tankowanie", z.paliwo / z.s.bak]] if z.kampania else []; l += [["Naprawa pancerza", z.hp / 100], ["Uzbrajanie", minf(z.amunicja / z.s.pociski if z.kampania else 1.0, minf(z.lekkie / z.s.lekkie, z.ciezkie / z.s.ciezkie if z.s.ciezkie else 1.0))]]; pole(x, y, 260, 30 + l.size() * 21, Color(.12, .11, .09, .86)); srodkiem(x, y + 4, 260, 20, "Obsługa na okręcie", 15.5, ZLOTY, true); y += 27
	for o in l: pisz(x + 12, y, 130, o[0], zmiesc(o[0], 13, 110, false)); pole(x + 126, y + 6, 84, 8, Color(1, 1, 1, .15)); pole(x + 126, y + 6, 84 * clampf(o[1], 0, 1), 8, MORSKI); pisz(x + 212, y, 38, "%d%%" % (100 if o[1] > .995 else int(o[1] * 100)), 12.5, KREM, 2); y += 21
func strzalka(z: Zasady) -> void:
	if z.martwy > 0: return
	var best = null; var bd := 1e9; for m in z.miejsca_celow(): var q := Vector2(m[0] - z.x, m[1] - z.z).length(); if q < bd: bd = q; best = m
	if best == null: return
	var p := na_ekran(Vector3(best[0], 1, best[1])); if Rect2(0, 0, W, H).has_point(p): return
	var v := p - Vector2(W, H) / 2; var t := minf(minf((W / 2 - 30) / maxf(1, absf(v.x)), (H / 2 - 30) / maxf(1, absf(v.y))), H * .36 / v.length()); p = Vector2(W, H) / 2 + v * t; v = v.normalized(); var n := Vector2(-v.y, v.x); var k := MORSKI if best[2] else CZERWONY
	for i in [-1, 0]: var o: Vector2 = p + v * (i * 12 + 6); draw_colored_polygon(PackedVector2Array([(o + v * 11) * S, (o + n * 10 - v * 6) * S, (o - n * 10 - v * 6) * S]), k); draw_polyline(PackedVector2Array([(o + v * 11) * S, (o + n * 10 - v * 6) * S, (o - n * 10 - v * 6) * S, (o + v * 11) * S]), Color(.17, .11, .1, .8), S, true)
	pisz(p.x - 40, p.y + 13, 80, tr("%d m") % roundi(bd), 12, KREM, 1)
func radar(z: Zasady) -> void:
	var c := Vector2(x1 - 66, 64); const R9 := 50.0; const Z := R9 / 52; kolo(c, R9, Color(.06, .12, .08, .88)); var sw := fmod(z.czas * 2.2, TAU); for i in 8: draw_colored_polygon(PackedVector2Array([c * S, (c + Vector2.from_angle(sw - i * .12) * 46) * S, (c + Vector2.from_angle(sw - (i + 1) * .12) * 46) * S]), Color(.49, 1, .6, .2 - i * .023))
	var ln := Color(.49, 1, .6, .3); for r in [16, 32]: obrecz(c, r, ln, 1)
	draw_line((c - Vector2(46, 0)) * S, (c + Vector2(46, 0)) * S, ln, S); draw_line((c - Vector2(0, 46)) * S, (c + Vector2(0, 46)) * S, ln, S); obrecz(c, 51, Color("15170f"), 5); obrecz(c, 50, Color("a3aa84"), 2.6)
	var gdzie := func(a: float, b: float) -> Vector2: return c + (kier(a - z.x, b - z.z) * Z).limit_length(R9 - 9)
	var o: Vector2 = gdzie.call(Zasady.OKRET.x, Zasady.OKRET.y); draw_set_transform(o * S, PI / 4); draw_colored_polygon(PackedVector2Array([Vector2(-6.5, -2.5) * S, Vector2(4, -2.5) * S, Vector2(7.5, 0) * S, Vector2(4, 2.5) * S, Vector2(-6.5, 2.5) * S]), MORSKI); draw_set_transform(Vector2.ZERO)
	for i in z.rzeczy: if i.rodzaj == "man" or hypot2(i.x - z.x, i.z - z.z) < 52: var p: Vector2 = gdzie.call(i.x, i.z); pole(p.x - 2.5, p.y - 2.5, 5, 5, g.d.rzeczy[i.rodzaj][1])
	if z.kampania: for m in z.miejsca_celow(): obrecz(gdzie.call(m[0], m[1]), 5.5, KREM, 1.5)
	for w in z.wrogowie:
		if z.ukryty(w) or z.kampania and hypot2(w.x - z.x, w.z - z.z) > 56: continue
		var p: Vector2 = gdzie.call(w.x, w.z); if w.k.lata: draw_colored_polygon(PackedVector2Array([(p + Vector2(0, -5)) * S, (p + Vector2(4.5, 3.5)) * S, (p + Vector2(-4.5, 3.5)) * S]), Color("ff9ae0"))
		elif w.lowi == 7: kolo(p, 2.2, Color("ffb13a"))
		else: kolo(p, 2.5 if w.k.droga else 3.5, Color("ffd23e") if w.k.id == "sam" else Color("7dff9a") if w.k.id == "camp" else Color("ff5a40"))
	if z.samolot and z.samolot.st < 6: kolo(gdzie.call(z.samolot.x, z.samolot.z), 4, Color("8fc3dc"))
	var k := kier(sin(z.yaw), cos(z.yaw)); var n := Vector2(-k.y, k.x); draw_colored_polygon(PackedVector2Array([(c + k * 6) * S, (c - k * 4 + n * 4) * S, (c - k * 2) * S, (c - k * 4 - n * 4) * S]), KREM)
static func hypot2(a: float, b: float) -> float: return sqrt(a * a + b * b)
func ekran_ataku(z: Zasady) -> void:
	srodkiem(0, 10, W, 26, "Przesuń palcem celownik na cel", 17); var gora := na_ekran(Vector3(z.a_x, 1, z.a_z)).y > H * .6; var y := 42.0 if gora else H - 66; pole(x0 + 20, y, x1 - x0 - 40, 54, Color(.17, .11, .1, .92)); dotyk(x0 + 20, y, x1 - x0 - 40, 54, func(): pass); var za := z.atak_za_slaby()
	pisz(x0 + 34, y + 6, 330, z.a_cel.k.nazwa if z.a_cel else "Wybrane miejsce", 18, ZLOTY, 0, true); pisz(x0 + 34, y + 29, 360, "Za gruby pancerz, potrzebny lepszy śmigłowiec" if za else tr("Koszt %s pkt, masz %s") % [Profil.nf(Zasady.ATAK), Profil.nf(g.pr.stat.pkt)], 14)
	guz(x1 - 330, y + 6, 110, 42, "Anuluj", "", func(): g.stan = Widok.Stan.GRA, 15); if za: srodkiem(x1 - 210, y + 6, 180, 42, "Nie przebije", 15, Color(KREM, .5), true)
	else: guz(x1 - 210, y + 6, 180, 42, "Odpal 5 rakiet", "", g.odpal, 17, "czerwony")
