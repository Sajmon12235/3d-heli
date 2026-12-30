class_name Ekran
extends Control
# Panel gry, menu i dotyk. Układ liczony przy wysokości 360, potem skalowany do telefonu.
class Guzik:
	var nazwa: String; var c := Vector2.ZERO; var r: float; var palec := -1

var g # widok.gd
var S := 1.0; var W := 640.0; var x0 := 10.0; var x1 := 630.0; const H := 360.0
var ogien := guzik("Ogień", 40); var lekkie := guzik("Lekkie", 28); var ciezkie := guzik("Ciężkie", 28); var flary := guzik("Flary", 26)
var drazek := -1; var srodek := Vector2.ZERO; var wych := Vector2.ZERO; var pola: Array = [] # przyciski menu: [prostokąt, funkcja]
var tytul: Font = load("res://czcionki/SairaStencilOne.ttf"); var tekst := FontVariation.new()
const CIEMNY := Color(.12, .11, .09, .82); const CZERWONY := Color(.88, .23, .14); const ZLOTY := Color(.94, .69, .24); const KREM := Color(1, .95, .86); const MORSKI := Color(.31, .82, .77); const LIMONKA := Color(.65, .85, .39); const OLIWKA := Color(.29, .32, .22, .92)

static func guzik(n: String, r: float) -> Guzik: var b := Guzik.new(); b.nazwa = n; b.r = r; return b
func _ready() -> void: set_anchors_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; tekst.base_font = load("res://czcionki/SairaSemiCondensed-Bold.ttf"); texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func uklad() -> void:
	var v := get_viewport_rect().size; S = v.y / H; tekst.spacing_bottom = -roundi(4.5 * S); W = v.x / S; x0 = 10; x1 = W - 10
	if OS.has_feature("mobile"): var a := DisplayServer.get_display_safe_area(); var okno := Vector2(DisplayServer.window_get_size()); if a.size.x > 0 and okno.x > 0: x0 += maxf(0, a.position.x) / okno.x * W; x1 -= maxf(0, okno.x - a.end.x) / okno.x * W
	ogien.c = Vector2(x1 - 46, H - 52); lekkie.c = Vector2(x1 - 122, H - 38); ciezkie.c = Vector2(x1 - 112, H - 102); flary.c = Vector2(x1 - 44, H - 126)

# ---------- dotyk ----------
func w_grze() -> bool: return g.g != null and g.stan == g.Stan.GRA and g.g.faza == Zasady.Faza.GRA
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position / S
		if not e.pressed:
			for b in [ogien, lekkie, ciezkie, flary]: if b.palec == e.index: b.palec = -1
			if drazek == e.index: drazek = -1; wych = Vector2.ZERO
			return
		for q in pola: if q[0].has_point(p): q[1].call(); get_viewport().set_input_as_handled(); return
		if not w_grze(): return
		for b in [ogien, lekkie, ciezkie, flary]: if (b != ciezkie or g.g.s.ciezkie > 0) and b.c.distance_to(p) < b.r + 7: b.palec = e.index; return
		if p.x < W * .5 and p.y > 110 and drazek < 0: drazek = e.index; srodek = Vector2(maxf(x0 + 50, p.x), minf(H - 55, p.y)); wych = Vector2.ZERO
	elif e is InputEventScreenDrag and e.index == drazek: wych = ((e.position / S - srodek) / 42).limit_length(1)

func sterowanie(z: Zasady) -> void:
	var v := Vector2(wych.x, -wych.y) if wych.length() > .12 else Vector2.ZERO
	var k := func(a: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) else 0.0
	v += Vector2(k.call(KEY_D) - k.call(KEY_A) + k.call(KEY_RIGHT) - k.call(KEY_LEFT), k.call(KEY_W) - k.call(KEY_S) + k.call(KEY_UP) - k.call(KEY_DOWN))
	z.we = v; z.ogien = ogien.palec >= 0 or k.call(KEY_CTRL) > 0; if lekkie.palec >= 0 or k.call(KEY_SPACE) > 0: z.lekka()
	if ciezkie.palec >= 0 or k.call(KEY_Q) > 0: z.ciezka()
	if flary.palec >= 0 or k.call(KEY_F) > 0: z.odpal_flary()
func pusc() -> void: for b in [ogien, lekkie, ciezkie, flary]: b.palec = -1

# ---------- rysowanie ----------
func pole(x: float, y: float, w: float, h: float, c: Color) -> void: draw_rect(Rect2(x * S, y * S, w * S, h * S), c)
func kolo(c: Vector2, r: float, k: Color) -> void: draw_circle(c * S, r * S, k, true, -1, true)
func obrecz(c: Vector2, r: float, k: Color, gr := 2.5) -> void: draw_arc(c * S, (r - gr / 2) * S, 0, TAU, 48, k, gr * S, true)
# wyr: 0 do lewej, 1 środek, 2 do prawej; y to górna krawędź wiersza
func pisz(x: float, y: float, w: float, t: String, r: float, c := KREM, wyr := 0, naglowek := false) -> void:
	var f := tytul if naglowek else tekst; var px := maxi(8, roundi(r * S)); var p := Vector2(x * S, y * S + f.get_ascent(px)); var a: HorizontalAlignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][wyr]
	draw_multiline_string(f, p + Vector2(.8, 1.2) * S, t, a, w * S, px, -1, Color(.1, .06, .05, .85 * c.a)); draw_multiline_string(f, p, t, a, w * S, px, -1, c)
func srodkiem(x: float, y: float, w: float, h: float, t: String, r: float, c := KREM, naglowek := false) -> void: var f := tytul if naglowek else tekst; var px := maxi(8, roundi(r * S)); pisz(x, y + (h - f.get_height(px) / S) / 2, w, t, r, c, 1, naglowek)
func przycisk(x: float, y: float, w: float, h: float, t: String, c: Color, co: Callable, r := 17.0) -> void:
	pola.append([Rect2(x - 3, y - 3, w + 6, h + 6), co]); pole(x, y, w, h, Color(0, 0, 0, .45)); pole(x + 1.5, y + 1.5, w - 3, h - 3, c); pole(x + 1.5, y + 1.5, w - 3, 2, Color(1, 1, 1, .28)); srodkiem(x, y, w, h, t, r, KREM, true)

func _draw() -> void:
	uklad(); pola.clear(); var z: Zasady = g.g
	if z == null: menu(); return
	if z.bol > 0: pole(0, 0, W, H, Color(.75, .1, .05, z.bol * .28))
	if z.faza == Zasady.Faza.GRA: gra(z)
	else: pusc()
	if g.stan == g.Stan.PAUZA:
		pusc(); pola.clear(); pole(0, 0, W, H, Color(0, 0, 0, .55)); pisz(0, 44, W, "Pauza", 38, KREM, 1, true); var x := W / 2 - 110; przycisk(x, 112, 220, 48, "Wróć do gry", CZERWONY, func(): g.stan = g.Stan.GRA); dzwiek(x, 170, 220); przycisk(x, 270, 220, 42, "Zakończ misję", OLIWKA, g.menu)
	elif z.faza == Zasady.Faza.WYBOR: pole(0, 0, W, H, Color(0, 0, 0, .5)); pisz(x0 + 6, 10, 500, "Wybierz śmigłowiec", 28, KREM, 0, true); karty(62); przycisk(W / 2 - 100, H - 64, 200, 50, "Startuj", CZERWONY, g.startuj, 22)
	elif z.faza != Zasady.Faza.GRA:
		var ok := z.faza == Zasady.Faza.WYGRANA; pole(0, 0, W, H, Color(0, 0, 0, .55)); pisz(0, 62, W, "Misja wykonana" if ok else "Okręt zniszczony" if z.okret <= 0 else "Śmigłowiec stracony", 36, ZLOTY if ok else KREM, 1, true)
		pisz(0, 116, W, "Punkty: %d\nZniszczone cele: %d, uratowani: %d" % [z.punkty, z.zniszczone, z.uratowani], 18, KREM, 1); przycisk(W / 2 - 110, 190, 220, 50, "Jeszcze raz", CZERWONY, g.start, 20); przycisk(W / 2 - 110, 250, 220, 42, "Menu", OLIWKA, g.menu)

func dzwiek(x: float, y: float, w: float) -> void:
	przycisk(x, y, w, 42, "Dźwięk: tak" if g.dzwieki.wlaczone else "Dźwięk: nie", OLIWKA, func(): g.dzwieki.przelacz(); g.zapisz()); przycisk(x, y + 50, w, 42, "Muzyka: tak" if g.dzwieki.z_muzyka else "Muzyka: nie", OLIWKA, func(): g.dzwieki.z_muzyka = not g.dzwieki.z_muzyka; g.zapisz())
func menu() -> void:
	pisz(x0 + 6, 8, 600, "HELI ATTACK 2", 46, KREM, 0, true); pisz(x0 + 8, 64, 420, "Próbna wersja w Godocie: Desert Impact", 16, ZLOTY); karty(100); przycisk(x0 + 6, H - 66, 200, 52, "Start", CZERWONY, g.start, 24)
	przycisk(x0 + 214, H - 62, 140, 44, "Dźwięk: tak" if g.dzwieki.wlaczone else "Dźwięk: nie", OLIWKA, func(): g.dzwieki.przelacz(); g.zapisz()); przycisk(x0 + 362, H - 62, 140, 44, "Muzyka: tak" if g.dzwieki.z_muzyka else "Muzyka: nie", OLIWKA, func(): g.dzwieki.z_muzyka = not g.dzwieki.z_muzyka; g.zapisz())
func karty(y: float) -> void:
	var l: Array = g.d.smiglowce; var w := minf(128, (x1 - x0 - 8.0 * (l.size() - 1)) / l.size()); var h := 178.0; var x := x0 + 6 if g.g == null else W / 2 - (w * l.size() + 8 * (l.size() - 1)) / 2
	for c in l:
		var on: bool = c.id == g.wybrany; pola.append([Rect2(x, y, w, h), func(): g.wybrany = c.id]); if on: pole(x - 2, y - 2, w + 4, h + 4, KREM)
		pole(x, y, w, h, Color(.15, .1, .09, 1.0 if on else .82)); pisz(x + 8, y + 7, w - 10, c.nazwa, 17, ZLOTY if on else KREM, 0, true)
		var s := [["Pancerz", 1.35 - c.rany], ["Paliwo", c.bak / 200], ["Siła ognia", c.sila / c.tempo / 12], ["Miejsca", c.miejsca / 8.0]]
		for i in 4: var q := y + 37 + i * 19; pisz(x + 8, q, w, s[i][0], 13); var bw := w * .42; var bx := x + w - bw - 8; pole(bx, q + 7, bw, 7, Color(1, 1, 1, .15)); pole(bx, q + 7, bw * clampf(s[i][1], 0, 1), 7, MORSKI)
		pisz(x + 8, y + 116, w - 12, "%s\nLekkie: %d\nCiężkie: %s" % ["Ciężkie działko" if c.dzialko else "Karabiny", c.lekkie, str(c.ciezkie) if c.ciezkie else "brak"], 13); x += w + 8

func pasek(y: float, n: String, v: float, c: Color) -> void: pisz(x0 + 8, y, 60, n, 13); pole(x0 + 62, y + 5, 92, 10, Color(1, 1, 1, .14)); pole(x0 + 62, y + 5, 92 * clampf(v, 0, 1), 10, CZERWONY if v < .25 else c)
func na_ekran(p: Vector3) -> Vector2: return g.kamera.unproject_position(p) / S
static func kier(a: float, b: float) -> Vector2: return Vector2(a - b, a + b) * .7071

func gra(z: Zasady) -> void:
	var c := z.nastepny(); var plaza := c != null and c.tag == "shore"; pole(x0, 8, 164, 122 if plaza else 104, CIEMNY); pisz(x0 + 8, 9, 90, str(z.punkty), 18, ZLOTY, 0, true); pisz(x0 + 50, 12, 106, "Życia %d  Ludzie %d/%d" % [z.zycia, z.ludzie, z.s.miejsca], 12, KREM, 2)
	pasek(33, "Pancerz", z.hp / 100, LIMONKA); pasek(50, "Paliwo", z.paliwo / z.s.bak, MORSKI); pisz(x0 + 8, 69, 152, "Wracaj na okręt" if c == null else "%s %d/%d" % [c.tekst, c.ile - z.zostalo(c), c.ile], 13.5, Color(1, .42, .32)); if plaza: pasek(107, "Okręt", z.okret / 100, ZLOTY)
	radar(z); strzalka(z)
	for q in g.napisy: var p := na_ekran(q[0]); pisz(p.x - 100, p.y - 14 - q[2] * 34, 200, q[1], 17, Color(1, .93, .7, 1 - q[2] * q[2]), 1, true)
	if z.namiar and not z.stoi and z.martwy <= 0: var p := na_ekran(Vector3(z.namiar.x, 1.2, z.namiar.z)); var r := 7.5 * z.namiar.k.r; obrecz(p, r + 6, Color(1, .35, .22, .9), 1.8); pole(p.x - 16, p.y - r - 14, 32, 4, Color(0, 0, 0, .5)); pole(p.x - 16, p.y - r - 14, 32 * clampf(z.namiar.hp / z.namiar.k.hp, 0, 1), 4, CZERWONY)
	if g.baner_t > 0: var a: float = clampf(g.baner_t * 2, 0, 1); pisz(W / 2 - 170, 9, 340, g.baner[0], 25, Color(KREM, a), 1, true); pisz(W / 2 - 170, 41, 340, g.baner[1], 15, Color(KREM, a), 1)
	var t := "" if z.martwy > 0 else "Rakieta! Odpal flary" if z.alarm else "Wciągam…" if z.lina else ""; if t: pole(W / 2 - 95, 76, 190, 28, CZERWONY if z.alarm else Color(.12, .45, .42, .95)); srodkiem(W / 2 - 95, 76, 190, 28, t, 16)
	var b := z.braki(); if b.size(): pole(W / 2 - 140, H - 58, 280, 48, Color(.72, .15, .08, .92)); srodkiem(W / 2 - 138, H - 57, 276, 24, b[0], 17, KREM, true); srodkiem(W / 2 - 138, H - 34, 276, 22, b[1], 13)
	if g.stan != g.Stan.GRA: return
	przycisk(x1 - 44, 8, 44, 34, "II", OLIWKA, func(): g.stan = g.Stan.PAUZA)
	var s := srodek if drazek >= 0 else Vector2(x0 + 58, H - 66); kolo(s, 46, Color(.1, .1, .08, .4)); obrecz(s, 46, Color(1, .95, .86, .55)); kolo(s + wych * 30, 20, Color(.55, .6, .42, .9))
	okragly(ogien, str(int(z.amunicja)), CZERWONY, z.amunicja >= 1); okragly(lekkie, str(int(z.lekkie)), OLIWKA, z.lekkie >= 1); if z.s.ciezkie: okragly(ciezkie, str(int(z.ciezkie)), OLIWKA, z.ciezkie >= 1)
	okragly(flary, "%d s" % ceili(z.cd_flar) if z.cd_flar > 0 else "", OLIWKA, z.cd_flar <= 0)
func okragly(b: Guzik, n: String, c: Color, ok: bool) -> void:
	var on: bool = b.palec >= 0; c.a = 1.0 if on else .85; if not ok: c = Color(.25, .24, .22, .75)
	kolo(b.c, b.r, c); obrecz(b.c, b.r, Color(1, .95, .86, 1.0 if on else .6)); var k: float = b.r / 40; if n == "": srodkiem(b.c.x - b.r, b.c.y - 10, b.r * 2, 20, b.nazwa, 13); return
	srodkiem(b.c.x - b.r, b.c.y - 17 * k - 3, b.r * 2, 18, b.nazwa, 9 + 5 * k); srodkiem(b.c.x - b.r, b.c.y - 1, b.r * 2, 22, n, 11 + 8 * k, KREM, true)
func radar(z: Zasady) -> void:
	var c := Vector2(x1 - 92, 46); const R := 38.0; kolo(c, R, Color(.06, .22, .16, .85)); obrecz(c, R, Color(.85, .82, .7, .8))
	for w in z.wrogowie: var v := kier(w.x - z.x, w.z - z.z) / 75; if v.length() < .92: kolo(c + v * R, 3 if w.tag else 2, Color(1, .3, .2) if w.tag else Color(1, .75, .55))
	for i in z.rzeczy: var v := kier(i.x - z.x, i.z - z.z) / 75; if v.length() < .92: kolo(c + v * R, 2, ZLOTY if i.rodzaj == "man" else MORSKI)
	kolo(c, 2.5, KREM)
func strzalka(z: Zasady) -> void:
	if z.martwy > 0: return
	var q := z.kierunek() - Vector2(z.x, z.z); if q.length() < 16: return
	var v := kier(q.x, q.y); v.y *= .52; v = v.normalized(); var p := Vector2(W / 2, H / 2) + v * 96; var n := Vector2(-v.y, v.x)
	for i in 2: var o := p + v * i * 11; draw_colored_polygon(PackedVector2Array([(o + v * 9) * S, (o + n * 8 - v * 4) * S, (o - v * 0) * S, (o - n * 8 - v * 4) * S]), Color(1, .25, .15))
	pisz(p.x - 40 + v.x * 44, p.y - 9 + v.y * 34, 80, "%d m" % roundi(q.length()), 13, KREM, 1)
