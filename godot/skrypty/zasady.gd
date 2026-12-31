class_name Zasady
# Zasady gry: lot, broń, wrogowie, bossowie, eskorta, cele. Bez grafiki, więc automat z testy/automat.gd może grać sam.

enum Fx { WYBUCH, KURZ, PLUSK, DYM, ISKRY, BLYSK, SLAD, STRZAL, RAKIETA, CZOLG, WROG, PING, DOBRZE, KLIK, NAPIS, BANER, OGIEN, PARA, ALARM, LASER_LADUJ, LASER, SILNIK, DZIALKO, SWIATLO, ZAPIS, WIBRUJ, SALWA, PYL, LUSKA, SMUGA }
enum Faza { GRA, WYBOR, WYGRANA, PRZEGRANA }
enum P { POCISK, LEKKA, CIEZKA, SERIA, CZOLGOWY, SALWOWA, PRZECIWLOTNICZA, NABRZEZNA, OKRETOWA, DZIALKO }

class Wrog:
	var id: int; var k: Dane.Rodzaj; var tag := ""; var ludzie := 0
	var x: float; var y := 0.0; var z: float; var yaw: float; var wieza := 0.0; var hp: float; var cd: float; var v := 0.0; var vx := 0.0; var vz := 0.0; var trafiony := 0.0
	var tx: float; var tz: float; var stoj := 0.0; var nav := 0.0; var dom := Vector2.ZERO; var seria := 0; var od := 0; var do_ := 0; var martwy := false; var uwolniony := false
	var up := 1.0; var otwarty := false; var czekaj := 0.0; var kat := 0.0; var kier := 1.0; var salwa := 0; var wznies := 0.0; var pitch := 0.0; var roll := 0.0; var alt := false
	var lowi := 0; var oz := 0.0; var dyst := 0.0 # pojazdy polujące na samolot
	var c1 := 1.5; var c2 := 3.0; var c3 := 5.0; var b1 := 0; var b2 := 0; var wirniki := 4 # bossowie
	var ls := 0.0; var lc := 3.5; var tyk := 0.0; var ld := Vector3.FORWARD; var podwieza := 0.0; var nx := 30.0; var wiazka := 0; var lufa := Vector3.ZERO
	var spada := false; var vy := 0.0; var padl := 0.0; var t := 0.0; var dym := 0.0
	func poz() -> Vector3: return Vector3(x, y, z)
class Pocisk:
	var rodzaj: int; var p: Vector3; var v: Vector3; var t: float; var rany := 0.0; var sp := 0.0; var a := Vector3.ZERO; var z0 := 0.0; var duzy := false; var cel: Wrog; var flara: Flara; var pl := false; var hp := 0.0; var czekaj := 0.0; var o := Vector3.ZERO; var opor := 0.0; var smugowy := true; var odbity := false
class Flara:
	var p: Vector3; var v: Vector3; var t: float
class Rzecz:
	var id: int; var rodzaj: String; var x: float; var y := 0.0; var z: float; var w := 0.0
class Cel:
	var tekst: String; var typ: String; var tag: String; var ile := 0
class Samolot: # st: 0 czeka, 1 kołuje, 2 zawraca, 3 rozgrzewa silniki, 4 rozbieg, 5 w powietrzu, 6 rozbity, 7 odleciał
	var x := 0.0; var y := 0.0; var z := 22.0; var yaw := PI; var v := 0.0; var vz := 0.0; var st := 0; var t := 0.0; var hp := 1800.0; var cd := 5.0; var pitch := 0.0; var szum := 0.0; var stoi := false; var koniec := 3.4; var pul := 0; var pt := 0.0 # pul, pułapka na końcu pasa: 0 przed, 1 liny, 2 walka z F-35, 3 wolny
class Dzialko:
	var p: Vector3; var yaw: float; var spocz: float; var pitch := 0.0; var obrot := 0.0; var cd := 0.0

const LIMX := 120.0; const MINZ := -402.0; const MAXZ := 166.0; const KROK := 160.0
const OKRET := Vector2(4, 152); const POKLAD := 4.2; const MALO := 28.0; const WCIAGANIE := 2.4; const LIMIT := 60000; const ATAK := 2000; const PHP := 1800.0
const TRUDNOSC := 1.3 # o tyle mocniej biją wrogowie; ich wytrzymałość podnosi Dane.PANCERZ
const SILA := [.441, .5775, .7875, 1.05] # w kolejnych misjach gracz ma coraz lepszą maszynę, więc wróg bije coraz mocniej
const PORY := ["noon", "day", "dusk", "night"]
const WIRNIKI := [Vector2(6.6, 4.8), Vector2(-6.6, -4.4), Vector2(-6.6, 4.8), Vector2(6.6, -4.4)] # kolejność, w jakiej psują się wirniki Kolosa
const LUPY := {"major": ["Major uratowany", "Major bezpieczny"], "chip": ["Chip AI zdobyty", "Chip AI przejęty"], "disk": ["Dysk z planami zdobyty", "Tajne plany przejęte"]}

var d: Dane; var pr: Profil; var s: Dane.Smiglowiec; var pl: Dane.Plansza; var misja: int; var kampania: bool; var faza := Faza.GRA; var powod := ""; var nowe: Array = []; var byl := ""
var wrogowie: Array[Wrog] = []; var wraki: Array[Wrog] = []; var pociski: Array[Pocisk] = []; var flary: Array[Flara] = []; var rzeczy: Array[Rzecz] = []; var cele: Array[Cel] = []; var potem: Array = []; var dzialka: Array[Dzialko] = []; var samolot: Samolot
var przeszkody: Array[Vector4] = []; var zdarzenia: Array = []; var przywiezione: Array = []
var punkty := 0; var w_banku := 0; var zycia := 3; var uratowani := 0; var czas := 0.0; var okret := 100.0; var tonie := 0.0; var wstrzas := 0.0; var wlaz := 0.0; var cd_ataku := 0.0
var fala := 0; var razem := 0; var przerwa := 0.0
# atak na lotniskowiec (cel typu "def"): 0 czeka, 1 trwa, 2 odparty; najpierw odliczanie, żeby gracz zdążył wrócić
const ATAKI := {"nalot": [4, 4], "balist": [2, 3, 3, 4], "lodzie": [3]}; var at_cel: Cel; var at_st := 0; var at_t := 0.0; var at_grupa := 0; var at_koniec := 0
static func ile_ataku(n: String) -> int: return ATAKI[n].reduce(func(a, b): return a + b, 0)
var x: float; var y: float; var z: float; var vx := 0.0; var vz := 0.0; var yaw := 0.0; var pitch := 0.0; var roll := 0.0; var obroty := 0.0
var hp := 100.0; var paliwo := 0.0; var amunicja := 0.0; var lekkie := 0.0; var ciezkie := 0.0; var martwy := 0.0; var cd_ognia := 0.0; var cd_rakiet := 0.0; var cd_flar := 0.0; var dz_yaw := 0.0; var dz_pitch := 0.0
var ludzie := 0; var strona := 1; var stoi := true; var lecial := false; var rozbity := false; var niesie := ""
var cel := Vector3.ZERO; var namiar: Wrog; var lina: Rzecz; var alarm := false; var salwa_t := 0.0; var laser_t := 0.0
var we := Vector2.ZERO; var ogien := false; var wskaz := false; var mysz := Vector2.ZERO # wskaz: celownik idzie za myszą
var a_cel: Wrog; var a_x := 0.0; var a_z := 0.0
var rng := RandomNumberGenerator.new(); var drogi: Array = []; var ids := 0; var combo := 0; var combo_t := 0.0; var obsluga := 0.0; var alarm_t := 0.0; var tarcza_t := 0.0; var radar := false; var auto_t := 30.0; var sila := 1.05

func _init(dane: Dane, profil: Profil, nr: int, ziarno: int, zapis = null) -> void:
	d = dane; pr = profil; misja = nr; kampania = nr >= 0; rng.seed = ziarno; pl = d.plansze[maxi(0, nr)]; s = d.smiglowiec(pr.stat.smiglowiec); sila = SILA[nr] if kampania else 1.05
	for i in pl.wezly.size(): drogi.append([])
	for e in pl.odcinki: if e.x / 12 == e.y / 12: drogi[e.x].append(e.y); drogi[e.y].append(e.x)
	przeszkody = pl.przeszkody.duplicate()
	for o in d.dzialka: var q := Dzialko.new(); q.p = o[0]; q.yaw = o[1]; q.spocz = o[1]; dzialka.append(q)
	gotow()
	if not kampania: nowa_fala(); return
	if pl.samolot: samolot = Samolot.new(); samolot.z = pl.samolot
	for c in pl.cele:
		var q := Cel.new(); q.typ = c[0]; q.tag = c[1] if c[0] != "save" else ""; q.tekst = c[2]; q.ile = int(c[1]) if c[0] == "save" else 1; cele.append(q)
		if q.typ == "def": q.ile = ile_ataku(q.tag); at_cel = q
		if q.typ == "trap" and q.tag == "lina": q.ile = 4
		if q.typ == "tag": q.ile = pl.wrogowie.filter(func(w): return w[3] == q.tag).size()
	if zapis: wczytaj(zapis); return
	for w in pl.wrogowie: dodaj_wroga(w)
	for i in pl.skrzynki: upusc(i[0], i[1], i[2])
	baner(pl.nazwa, pl.haslo); fx(Fx.SWIATLO, Vector3.ZERO, 1, "noon")
	if pr.opcje.dev: lecial = true; pytaj()

# ---------- pomocnicze ----------
func rnd(a: float, b: float) -> float: return rng.randf_range(a, b)
func los(t: float) -> bool: return rng.randf() < t
static func hyp(a: float, b: float) -> float: return sqrt(a * a + b * b)
static func damp(v: float, do_: float, k: float, dt: float) -> float: return do_ + (v - do_) * exp(-k * dt)
static func kat(a: float) -> float: return wrapf(a, -PI, PI)
static func brzeg(a: float) -> float: return 77 + 4 * sin(a * .06) + 2.5 * sin(a * .13 + 1)
static func mokro(a: float, b: float) -> bool: return b > brzeg(a) + 3
static func nad_okretem(a: float, b: float, m: float) -> bool: return absf(a - OKRET.x) < 29 + m and absf(b - OKRET.y) < 7.5 + m
static func przy_wiezy(a: float, b: float) -> bool: return absf(a - OKRET.x - 1) < 13 and absf(b - OKRET.y + 5.3) < 6.5
func fx(co: int, p: Vector3, k := 1.0, a := "", b := "") -> void: zdarzenia.append([co, p, k, a, b])
func baner(a: String, b := "") -> void: fx(Fx.BANER, Vector3.ZERO, 1, a, b)
func napis(p: Vector3, a: String) -> void: fx(Fx.NAPIS, p, 1, a)
func zarob(n: int) -> void: punkty += n; if kampania: punkty = mini(LIMIT, punkty)
func suma() -> int: return int(pr.stat.pkt) + maxi(0, punkty - w_banku) # punkty ze wszystkich misji razem z trwającą
func bank() -> void: pr.stat.pkt += maxi(0, punkty - w_banku); w_banku = punkty
func ja() -> Vector3: return Vector3(x, y, z)
static func odl(w: Wrog, a: float, b: float) -> float: # odległość od osi: łódź podwodna jest długa, reszta to koła
	var dx := a - w.x; var dz := b - w.z; if w.k.id != "lodz": return hyp(dx, dz)
	var n := sin(w.yaw); var c := cos(w.yaw); var u := clampf(dx * n + dz * c, -8, 8); return hyp(dx - n * u, dz - c * u)
static func ukryty(w: Wrog) -> bool: return w.up < 1
func oslona(w: Wrog) -> bool: return w.k.id == "fort" and wrogowie.any(func(o): return o.tag == "tur")
func widac(w: Wrog) -> bool: return w.up >= 1 and not oslona(w)
func eskorta() -> bool: return samolot != null and samolot.st < 5

func wzgorze(a: float, b: float, g: float) -> float:
	var m := 0.0
	for h in pl.wzgorza:
		var dx := absf(a - h.x); var dz := absf(b - h.y); var r := h.z * 1.3 + g; if dx > r or dz > r: continue
		var q := hyp(dx, dz) - g; if q < h.z * 1.3: m = maxf(m, h.w * clampf((h.z * 1.3 - q) / (h.z * .4), 0, 1))
	return m
func nad_wzgorzem(a: float, b: float, va: float, vb: float) -> float: var h := maxf(wzgorze(a, b, 2.6), wzgorze(a + va * .75, b + vb * .75, 2.6)); return maxf(h * .55, h - 5.4)

func zostalo(c: Cel) -> int:
	match c.typ:
		"plane": return 0 if samolot and (samolot.st == 5 or samolot.st == 7) else 1
		"bring": return 0 if c.tag in przywiezione else 1
		"trap": return c.ile if samolot.pul < 1 else 0 if samolot.pul > 2 else maxi(1 if c.tag == "f35" and samolot.pul == 1 else 0, wrogowie.filter(func(w): return w.tag == c.tag).size())
		"save": return maxi(0, c.ile - uratowani)
		"def": return 0 if at_st == 2 else c.ile - at_koniec
	var n := 0
	for w in wrogowie: if w.tag == c.tag: n += 1
	return n
func otwarte() -> Array: return cele.filter(func(c): return zostalo(c) > 0)
func nastepny() -> Cel:
	if at_st == 1: return at_cel
	if pulapka(): for c in cele: if c.typ == "trap" and zostalo(c) > 0: return c
	for c in cele: if zostalo(c) > 0: return c
	return null
func pulapka() -> bool: return samolot != null and samolot.st == 3 and (samolot.pul == 1 or samolot.pul == 2)
func pora() -> String: return PORY[mini(3, (cele.size() - otwarte().size()) >> 1)]

# cele do strzałki, radaru i mapy: [x, z, czy na okręt]
func miejsca_celow() -> Array:
	var o := otwarte(); var l := []; var L := d.ladowisko; if not kampania: return wrogowie.map(func(w): return [w.x, w.z, false])
	if o.is_empty() or ludzie > 0 and (ludzie >= s.miejsca or not rzeczy.any(func(i): return i.rodzaj == "man")): l.append([L.x, L.z, true])
	if at_st == 1: # najpierw obrona lotniskowca
		l = wrogowie.filter(func(w): return w.lowi > 2).map(func(w): return [w.x, w.z, false]); return l if l.size() else [[L.x, L.z, true]]
	if pulapka(): return l + wrogowie.filter(func(w): return w.tag == "lina" or w.tag == "f35").map(func(w): return [w.x, w.z, false])
	var blok := -1e9; for w in wrogowie: if w.tag == "block": blok = maxf(blok, w.z)
	for g in ([o[0]] if o.size() and o[0].tag == "shore" else o):
		if g.typ == "plane":
			if samolot and (blok < -1e8 or samolot.st == 0): l.append([samolot.x, samolot.z, false])
		elif g.tag == "block":
			for w in wrogowie: if w.tag == "block" and w.z > blok - 5: l.append([w.x, w.z, false])
		elif g.typ == "bring":
			if niesie == g.tag: l.append([L.x, L.z, true])
			for i in rzeczy: if i.rodzaj == g.tag: l.append([i.x, i.z, false])
		elif g.typ == "save":
			var m := rzeczy.filter(func(i): return i.rodzaj == "man")
			if m.size() or ludzie >= zostalo(g): for i in m: l.append([i.x, i.z, false])
			else: for w in wrogowie: if w.ludzie > 0: l.append([w.x, w.z, false])
		else: for w in wrogowie: if w.tag == g.tag: l.append([w.x, w.z, false])
	return l

func braki() -> PackedStringArray:
	if not kampania or stoi or martwy > 0: return []
	var l: Array[PackedStringArray] = []
	if paliwo < MALO: l.append(PackedStringArray(["Kończy się paliwo!", "Znajdź paliwo na planszy lub wróć na statek"]))
	if amunicja < 1: l.append(PackedStringArray(["Brak amunicji!", "Znajdź amunicję na planszy lub wróć na statek"]))
	elif amunicja / s.pociski < .12: l.append(PackedStringArray(["Kończy się amunicja!", "Znajdź amunicję na planszy lub wróć na statek"]))
	return PackedStringArray() if l.is_empty() else l[int(czas / 3) % l.size()]
func ostrzezenie() -> String:
	if martwy > 0: return ""
	return "Laser! Leć w bok" if czas < laser_t else "Rakieta! Odpal flary" if alarm else "Salwa rakiet! Leć w bok" if czas < salwa_t else "Wciągam…" if lina else ""

# ---------- start ----------
func gotow() -> void:
	obsluga = 0; x = d.ladowisko.x; y = d.ladowisko.y; z = d.ladowisko.z; obroty = .3; stoi = true; vx = 0; vz = 0; hp = 100; pelne_uzbrojenie()
	lecial = false; ludzie = 0; niesie = ""; cd_ognia = 0; cd_rakiet = 0; cd_flar = 0; martwy = 0; pitch = 0; roll = 0; yaw = PI * .75; rozbity = false; namiar = null; wstrzas = 0
func pelne_uzbrojenie() -> void: amunicja = s.pociski; lekkie = s.lekkie; ciezkie = s.ciezkie; paliwo = s.bak

func dodaj_wroga(o: Array) -> Wrog:
	var k: Dane.Rodzaj = d.rodzaje[o[0]]; var w := Wrog.new(); ids += 1
	w.id = ids; w.k = k; w.hp = k.hp; w.tag = o[3]; w.ludzie = o[4]; w.yaw = rnd(0, TAU); w.cd = rnd(1.5, maxf(1.51, k.przerwa)); w.x = o[1]; w.z = o[2]
	for proba in 60:
		var ok := true
		if k.droga:
			var e := pl.odcinki[o[5] * pl.na_odcinek + rng.randi() % pl.na_odcinek]; var a := pl.wezly[e.x]; var b := pl.wezly[e.y]; var q := a.lerp(b, rnd(.1, .9)); w.x = q.x; w.z = q.y; w.od = e.x; w.do_ = e.y; w.yaw = atan2(b.x - a.x, b.y - a.y)
		elif kampania: break
		else:
			w.x = rnd(-68, 68); w.z = rnd(-68, 68)
			for q in przeszkody: if hyp(q.x - w.x, q.y - w.z) < q.z + 3: ok = false
		if hyp(w.x - x, w.z - z) < 30: ok = false
		for i in wrogowie: if hyp(i.x - w.x, i.z - w.z) < 6: ok = false
		if ok: break
	w.dom = Vector2(w.x, w.z)
	if k.staly: w.yaw = (-PI / 2 if w.x > 0 else PI / 2) if k.id == "gar" else k.yaw; przeszkody.append(Vector4(w.x, w.z, k.r + 1, 0))
	if k.klapa: w.up = 0; w.czekaj = rnd(0, .9)
	if k.kolos: w.up = 0; w.y = -6
	if k.behemot: w.up = 0; w.c2 = 4; w.c3 = 7
	if k.id == "lapacz": w.up = 0; w.y = -5; w.c1 = 0
	if k.id == "lodz": w.up = 0; w.y = -6.5; w.yaw = atan2((OKRET.x - w.x) * .8, OKRET.y - w.z); w.kat = rnd(0, TAU)
	if k.lata: w.kat = rnd(0, TAU); w.kier = -1.0 if los(.5) else 1.0; if not k.kolos: w.y = 9.6
	w.tx = w.x; w.tz = w.z; wrogowie.append(w); return w

func upusc(rodzaj: String, a: float, b: float) -> void:
	for o in przeszkody: if o.w > 0: # nic nie wypada wewnątrz budynku
		var q := Vector2(a - o.x, b - o.y); var l := q.length()
		if l < 8.5: q = q / l if l > .01 else Vector2.RIGHT; a = o.x + q.x * 8.5; b = o.y + q.y * 8.5
	var i := Rzecz.new(); ids += 1; i.id = ids; i.rodzaj = rodzaj; i.x = a; i.z = b; rzeczy.append(i)

func nowa_fala() -> void:
	fala += 1; var n := mini(6 + fala * 2, 24); var w := ["truck", "truck", "jeep", "tanker"]; if fala > 1: w += ["jeep", "tank"]
	if fala > 2: w += ["tank", "sam"]
	if fala > 4: w += ["tank", "sam", "jeep"]
	for i in n: dodaj_wroga([["truck", "jeep", "tanker"][i] if fala == 1 and i < 3 else "tank" if fala == 2 and i == 0 else "sam" if fala == 3 and i == 0 else w[rng.randi() % w.size()], 0.0, 0.0, "", 0, rng.randi() % 1])
	if fala > pr.stat.fala: pr.stat.fala = fala
	razem = n; baner(tr("Fala %d") % fala, tr("Wystartuj i leć nad ląd. Cele: %d") % n if stoi else tr("Cele do zniszczenia: %d") % n)

# ---------- broń gracza ----------
func celuj() -> void:
	var best: Wrog = null; var bs := 1e9
	if wskaz:
		cel = Vector3(mysz.x, 1, mysz.y)
		for w in wrogowie: if widac(w): var q := hyp(w.x - mysz.x, w.z - mysz.y) - w.y * .4; if q < 4.2 and q < bs: bs = q; best = w
	else:
		for w in wrogowie:
			if absf(w.x - x) > 34 or absf(w.z - z) > 34 or not widac(w): continue
			var q := hyp(w.x - x, w.z - z); if q > 34: continue
			var o := q + absf(kat(atan2(w.x - x, w.z - z) - yaw)) * 7 + (0.0 if w.k.zasieg > 0 else 6.0) - (4.0 if w == namiar else 0.0) - (12.0 if w.lowi == 5 or w.lowi == 7 or w.k.id == "f35" else 5.0 if w.k.id == "lapacz" else 0.0); if o < bs: bs = o; best = w
		if best == null: cel = Vector3(x + sin(yaw) * 16, .5, z + cos(yaw) * 16)
	namiar = best
	if best: # z wyprzedzeniem
		var t := sqrt((best.x - x) ** 2 + y * y + (best.z - z) ** 2) / ((V_DZIALKO if s.dzialko else V_KARABIN) * .92); cel = Vector3(best.x + best.vx * t, best.y, best.z + best.vz * t) if best.k.lata else Vector3(best.x + sin(best.yaw) * best.v * t, 1, best.z + cos(best.yaw) * best.v * t)

func w_swiecie(o: Vector3) -> Vector3: var a := sin(yaw); var c := cos(yaw); return Vector3(x + c * o.x + a * o.z, y + o.y, z - a * o.x + c * o.z)
func nowy(rodzaj: int, p: Vector3, v: Vector3, t: float) -> Pocisk: var q := Pocisk.new(); q.rodzaj = rodzaj; q.p = p; q.v = v; q.t = t; pociski.append(q); return q

# balistyka: ciężar ściąga pocisk w dół, opór powietrza go hamuje; celownik i strzelcy biorą na to poprawkę
const G := 6.0; const V_KARABIN := 96.0; const V_DZIALKO := 84.0; var strzaly := 0
static func balistyka(p: Vector3, c: Vector3, v0: float, opor: float, wiatr := Vector3.ZERO) -> Vector3: # prędkość wylotowa, z którą pocisk trafi w c; wiatr to prędkość strzelającego
	var t := p.distance_to(c) / v0; var w := Vector3.ZERO
	for i in 6: var e := 1 - exp(-opor * t); w = ((c - p) * opor + Vector3(0, G * (t - e / opor), 0)) / e - wiatr; t = clampf(t * w.length() / v0, .01, 4.0)
	return w.normalized() * v0 + wiatr
func rozrzut(v: Vector3, k: float) -> Vector3: var l := v.length(); return (v / l + Vector3(rng.randfn(0, k), rng.randfn(0, k * .7), rng.randfn(0, k))).normalized() * l
func rykoszet(q: Pocisk, n: Vector3, ile: float) -> void: # odbity pocisk leci w bok, wytraca prędkość i nikogo nie rani
	var o := nowy(q.rodzaj, q.p + n * .3, (q.v.bounce(n) * rnd(.25, .5) + Vector3(rnd(-1, 1), rnd(.2, 1.4), rnd(-1, 1)) * 9) * ile, rnd(.25, .6)); o.odbity = true; o.opor = 1.6; o.duzy = q.duzy
func strzel() -> void:
	if kampania:
		if amunicja < 1: cd_ognia = .4; fx(Fx.KLIK, ja()); return
		amunicja -= 1; if amunicja < 1: baner("Brak amunicji"); fx(Fx.KLIK, ja(), 2)
	var o := s.osie[2]; if o == Vector3.ZERO: strona = -strona; o = Vector3(strona * (1.13 if s.id == "light" else 1.07), -.45, 1.4) # karabiny po bokach
	var p := w_swiecie(o); p += (cel - p).normalized() * 1.3; var v0 := V_DZIALKO if s.dzialko else V_KARABIN; var opor := .45 if s.dzialko else .7; strzaly += 1
	var q := nowy(P.POCISK, p, rozrzut(balistyka(p, cel, v0, opor, Vector3(vx, 0, vz)), .008 if s.dzialko else .0105), 1.3); q.duzy = s.dzialko; q.opor = opor; q.smugowy = s.dzialko or strzaly % 3 == 0
	fx(Fx.LUSKA, w_swiecie(o * Vector3(1, 1, .6)), 1.6 if s.dzialko else 1.0); if s.dzialko: wstrzas = maxf(wstrzas, .22)
	fx(Fx.BLYSK, p, .6 if s.dzialko else .3); fx(Fx.STRZAL, p, 1.0 if s.dzialko else 0.0)
func lekka() -> void:
	if faza != Faza.GRA or martwy > 0 or lekkie < 1 or cd_rakiet > 0: return
	lekkie -= 1; cd_rakiet = .16; strona = -strona; var p := w_swiecie(Vector3(strona * {"ah64": 1.7, "rah": 1.29, "hawk": 1.51}.get(s.id, 1.6), -.3, 0)); var wys := namiar.y if namiar and namiar.k.lata else 1.0
	nowy(P.LEKKA, p, (Vector3(cel.x + rnd(-.5, .5), wys, cel.z + rnd(-.5, .5)) - p).normalized() * 52, 1.6); fx(Fx.RAKIETA, p); fx(Fx.WIBRUJ, p, 15)
func ciezka() -> void:
	if faza != Faza.GRA or martwy > 0 or ciezkie < 1 or cd_rakiet > 0: return
	ciezkie -= 1; cd_rakiet = .22; strona = -strona; var p := w_swiecie(Vector3(strona * {"ah64": 2.45, "cobra": 2.07}.get(s.id, 1.5), -.4, 0)); var q := nowy(P.CIEZKA, p, Vector3(sin(yaw) * 16, -1, cos(yaw) * 16), 4); q.sp = 18; q.cel = namiar; q.a = cel; fx(Fx.RAKIETA, p, 1.4); fx(Fx.WIBRUJ, p, 25)
func odpal_flary() -> void:
	if faza != Faza.GRA or martwy > 0 or cd_flar > 0: return
	cd_flar = 7; var nowa: Array[Flara] = []
	for i in 8: var a := i / 8.0 * TAU; var f := Flara.new(); f.p = Vector3(x, y - .5, z); f.v = Vector3(cos(a) * 9 + vx * .4, 3, sin(a) * 9 + vz * .4); f.t = 2.2; nowa.append(f)
	flary.append_array(nowa); fx(Fx.PING, ja(), 2)
	for q in pociski: if q.rodzaj == P.PRZECIWLOTNICZA: q.flara = nowa[rng.randi() % 8]

# atak rakietowy z okrętu
func atak_gotowy() -> bool: return pr.stat.pkt + punkty - w_banku >= ATAK and cd_ataku <= 0 and tonie <= 0 and martwy <= 0
func wskaz_atak(a: float, b: float) -> void:
	a_cel = null; var bd := 5.5
	for w in wrogowie: if not w.k.lata and widac(w): var q := odl(w, a, b) - w.k.r * .5; if q < bd: bd = q; a_cel = w
	a_x = a_cel.x if a_cel else a; a_z = a_cel.z if a_cel else b
func atak_za_slaby() -> bool: return a_cel != null and s.slaby and a_cel.k.pancerny # bez lepszego śmigłowca nie da się ukończyć gry, także rakietami okrętu
func odpal_atak() -> void:
	if not atak_gotowy() or atak_za_slaby(): return
	bank(); pr.stat.pkt -= ATAK; cd_ataku = 8; var o := Vector2(OKRET.x - 18, OKRET.y - 2); var D := maxf(1, hyp(o.x - a_x, o.y - a_z)); var dal := minf(D, 78); var u := (o - Vector2(a_x, a_z)) / D
	for i in 5:
		var k := i * 2.513; var R := 1.9 if i else 0.0; var q := nowy(P.OKRETOWA, Vector3(a_x + u.x * dal + u.y * (i - 2) * 3, 34.0 if dal < D else 7.0, a_z + u.y * dal - u.x * (i - 2) * 3), Vector3(-u.x * 20, 0.0 if dal < D else 14.0, -u.y * 20), 9)
		q.czekaj = i * .28; q.sp = 24; q.cel = a_cel; q.o = Vector3(cos(k) * R, 0, sin(k) * R); q.a = Vector3(a_x, 0, a_z) + q.o
	baner("Atak rakietowy", a_cel.k.nazwa if a_cel else "Pięć rakiet w drodze"); fx(Fx.WIBRUJ, ja(), 40); for i in 14: fx(Fx.PARA, Vector3(o.x + rnd(-1, 1), 5, o.y + rnd(-1, 1)))

# ---------- obrażenia ----------
func odbij(w: Wrog, t: String) -> void: if czas > tarcza_t: tarcza_t = czas + 1.5; napis(Vector3(w.x, 3 + w.y, w.z), t)
func zran(w: Wrog, n: float) -> void:
	if w.martwy or ukryty(w): return
	if oslona(w): odbij(w, "Najpierw działa"); return
	if w.k.id == "bunker" and wrogowie.any(func(o): return o.tag == "gen"): odbij(w, "Najpierw generatory"); return
	if s.slaby and w.k.pancerny: odbij(w, "Za gruby pancerz"); return
	w.hp -= n; w.trafiony = .08; if w.hp > 0: return
	w.martwy = true; wrogowie.erase(w); wraki.append(w); w.padl = czas; if namiar == w: namiar = null
	var id := w.k.id; var glebia: float = [.8, 1.05, 1.3][clampi(roundi(-w.z / KROK), 0, 2)] if kampania else 1.0
	if id == "camp": # jeńcom nic się nie dzieje: pada tylko wieżyczka i brama
		combo = 1; zarob(roundi(w.k.punkty * glebia / 10) * 10); w.uwolniony = true; fx(Fx.WYBUCH, Vector3(w.x + 3.2, 2.6, w.z - .7), .7); baner("Jeńcy wolni", "Zawieź ich na okręt"); fx(Fx.DOBRZE, ja())
		for i in w.ludzie: upusc("man", w.x + 4 + i % 2 * 3.4, w.z + 4 + (i >> 1) * 3.4)
		return
	combo = mini(combo + 1, 2 if kampania else 5) if combo_t > 0 else 1; combo_t = 4; var ile := roundi(w.k.punkty * combo * glebia / 10) * 10; zarob(ile); pr.stat.zniszczone += 1; napis(Vector3(w.x, 3 + w.y, w.z), "+%d" % ile)
	var duzy := id == "tanker" or id == "lodz" or id == "f35" or w.k.staly and id != "aa" and id != "flak" or w.k.skala > 1; fx(Fx.WYBUCH, Vector3(w.x, w.y if w.k.lata else 1.2, w.z), 2.1 if duzy else 1.3, "wybuch_d" if duzy or id == "f35" or w.k.kolos or w.k.behemot else "wybuch_p" if w.k.lata else "wybuch"); wstrzas = maxf(wstrzas, .6 if duzy else .35)
	if w.lowi == 5: w.t = 0; policz_atak(); return # rakieta rozpada się w powietrzu
	if w.lowi == 7: w.t = 0; for i in 5: fx(Fx.PLUSK, Vector3(w.x + rnd(-1, 1), .4, w.z + rnd(-1, 1)), 1.6)
	if w.lowi == 7: return
	if id == "lodz":
		w.t = 16; w.dym = czas + 9; for i in 6: var u := rnd(-8, 8); potem.append([.15 + i * .28, Vector3(w.x + sin(w.yaw) * u, 1.5, w.z + cos(w.yaw) * u), rnd(1, 1.9)])
		wstrzas = maxf(wstrzas, .8); var zos := at_cel.ile - at_koniec - 1; if zos > 0: baner("Łódź zatopiona", tr("Zostało łodzi: %d") % zos)
		policz_atak(); return
	if w.k.lata: w.spada = true; w.vy = 1; w.t = 20
	else: fx(Fx.SLAD, Vector3(w.x, 0, w.z), 4.0 if duzy else 2.6); w.t = 1e9 if w.k.staly else 40.0 if w.k.behemot else 12.0
	w.dym = czas + (16 if w.k.staly else 8); if w.k.staly and duzy: fx(Fx.WYBUCH, Vector3(w.x + 1.5, 2, w.z - 1), 1.3)
	if w.lowi > 2: policz_atak()
	for c in cele: if c.typ == "tag" and c.tag == w.tag and zostalo(c) == 0: cel_gotowy(c.tekst)
	for i in w.ludzie: upusc("man", w.x + (2 if i % 2 else -2), w.z + 5 + (i >> 1) * 3.2)
	if w.k.behemot:
		laser_t = 0; w.wiazka = 0; for i in 12: potem.append([.1 + i * .17, Vector3(w.x + rnd(-6, 6), rnd(1, 5), w.z + rnd(-6, 6)), rnd(1.2, 2.4)])
		wstrzas = 1; w.t = 25; upusc("disk", clampf(w.x + 8, 10 - LIMX, LIMX - 10), w.z + 9); baner("Behemot zniszczony", "Zabierz dysk z planami")
	if id == "lapacz":
		var zos := wrogowie.filter(func(o): return o.tag == "lina").size(); upusc(["ammo", "armor", "fuel", "ammo"][zos], w.x + signf(w.x - samolot.x) * 9, w.z); baner("Lina zerwana" if zos else "Liny zerwane", tr("Zostały %d") % zos if zos > 1 else "Została 1" if zos else "Zestrzel F-35" if wrogowie.any(func(o): return o.tag == "f35") else "")
	if id == "f35":
		w.vx = signf(w.x - samolot.x) * 13; w.vz = 8; wstrzas = 1; upusc("armor", clampf(w.x, 10 - LIMX, LIMX - 10), w.z + 6); baner("F-35 zestrzelony", "Zniszcz wieżyczki z linami" if wrogowie.any(func(o): return o.tag == "lina") else "")
		for i in 6: potem.append([.12 + i * .16, Vector3(w.x + w.vx * i * .1 + rnd(-3, 3), maxf(1, w.y - i * 1.4), w.z + rnd(-3, 3)), rnd(1.1, 2)])
	if id == "fort" or w.k.kolos:
		var F := id == "fort"; for i in 9: potem.append([.15 + i * .16, Vector3(w.x + rnd(-6, 6), rnd(1, 6) if F else w.y, w.z + rnd(-5, 5)), rnd(1.2, 2.2)])
		wstrzas = 1; w.vx = 0; w.vz = 0
		if F: upusc("major", w.x - 6, w.z + 13)
		else: upusc("chip", clampf(w.x + 7, 10 - LIMX, LIMX - 10), w.z + 7); w.t = 20
		baner("Twierdza zburzona" if F else "Kolos zestrzelony", "Zabierz majora" if F else "Zabierz chip AI")
	if id == "tanker" or w.k.wybucha: podmuch(w.x, w.z, 7, 20)
	if mokro(w.x, w.z): return
	if id == "truck": upusc(["fuel", "ammo", "armor"][rng.randi() % 3] if kampania else "armor", w.x + 2.6, w.z + 2.6); if kampania and los(.15): upusc("ammo", w.x - 2.6, w.z + 2.6)
	if id == "tanker" and kampania: upusc("fuel", w.x + 2.8, w.z + 2.8)

func cel_gotowy(t: String, tytul := "Cel wykonany") -> void:
	fx(Fx.SWIATLO, Vector3.ZERO, 0, pora()); zarob(500); auto_t = .5; baner(tytul, t); fx(Fx.DOBRZE, ja()); if nastepny() == null: baner("Wszystkie cele wykonane", "Wracaj na okręt")
func traf_okret(n: float, p: Vector3) -> void:
	var bylo := okret; fx(Fx.WYBUCH, p, 1.5, "wybuch_d" if n > 9 else ""); okret = maxf(0, okret - n * TRUDNOSC); if bylo >= 40 and okret < 40: baner("Okręt płonie", "Zniszcz wyrzutnie na plaży" if at_cel == null else "Broń go!")
	if okret <= 0 and tonie <= 0: tonie = 3; baner("Okręt zniszczony")

# ---------- atak na lotniskowiec ----------
func policz_atak() -> void:
	at_koniec += 1; if at_st != 1 or at_koniec < at_cel.ile or tonie > 0: return
	at_st = 2; zarob(2500); cel_gotowy("Premia +3000", "Nalot odparty" if at_cel.tag == "nalot" else "Lotniskowiec ocalony")
const AT_ZA := {"nalot": "Nalot na okręt za %d s", "balist": "Rakiety balistyczne za %d s", "lodzie": "Łodzie podwodne za %d s"}; const AT_START := {"nalot": ["Nalot na lotniskowiec!", "Strąć wszystkie śmigłowce"], "balist": ["Wykryto start rakiet!", "Zestrzel je, zanim trafią w lotniskowiec"], "lodzie": ["Łodzie podwodne!", "Zatop je i niszcz torpedy"]}
func opis_ataku() -> String: # tekst na ekranie: odliczanie do pierwszej fali
	return "" if at_st != 1 or at_grupa else tr(AT_ZA[at_cel.tag]) % ceili(at_t)
func atak(dt: float) -> void:
	var nalot := at_cel.tag == "nalot"; var lodzie := at_cel.tag == "lodzie"
	if at_st == 0: # rusza zaraz po starcie z pokładu
		if martwy > 0 or stoi or not lecial: return
		at_st = 1; at_t = clampf(hyp(x - OKRET.x, z - OKRET.y) / 15 + (2 if lodzie else 6), 4 if lodzie else 8, 42); fx(Fx.ALARM, ja()); auto_t = .5
		baner(AT_START[at_cel.tag][0], AT_START[at_cel.tag][1]); return
	if at_st != 1 or tonie > 0: return
	at_t -= dt; var g: Array = ATAKI[at_cel.tag]; if at_grupa >= g.size(): return
	var zywe := 0; for w in wrogowie: if w.lowi > 2: zywe += 1
	if at_t > 0 and (at_grupa == 0 or zywe > (1 if nalot else 0) or at_t > (34.0 if nalot else 12.0)): return
	var n: int = g[at_grupa]; at_grupa += 1; at_t = 45.0 if nalot else 15.0; fx(Fx.ALARM, ja())
	if lodzie: # wszystkie trzy wynurzają się jedna po drugiej między plażą a lotniskowcem
		for i in n: var l := dodaj_wroga(["lodz", OKRET.x + (i - 1) * 46.0, 104.0 if i == 1 else 113.0, "lodzie", 0, 0]); l.lowi = 6; l.czekaj = i * 1.6; l.c1 = 7 + i * 3.5; l.c2 = 5 + i * 3.0
		baner("Łodzie podwodne!", "Zatop je i niszcz torpedy"); return
	baner(tr("Fala %d z %d") % [at_grupa, g.size()], tr("%d śmigłowce nad morzem") % n if nalot else tr("Nadlatują rakiety: %d") % n)
	for i in n:
		var w: Wrog
		if nalot: # co czwarty osłania pozostałych i poluje na gracza
			var sx := OKRET.x + (i - (n - 1) / 2.0) * 15; w = dodaj_wroga(["hind", clampf(sx * 1.5, 8 - LIMX, LIMX - 8), 34.0 - (i % 2) * 8, "nalot", 0, 0]); w.lowi = 4 if i % 4 == 1 else 3; w.dom = Vector2(sx, 121.0 - (i % 2) * 5); w.yaw = 0; w.cd = rnd(1, 4)
		else:
			w = dodaj_wroga(["balist", clampf(OKRET.x + rnd(-75, 75), 6 - LIMX, LIMX - 6), OKRET.y - 150 - i * 17.0, "balist", 0, 0]); w.lowi = 5; w.dom = Vector2(OKRET.x + rnd(-20, 20), OKRET.y - 2); rakieta(w, 0)
func szturm(w: Wrog, dt: float) -> void: # śmigłowiec zawisa przed lotniskowcem i odpala w niego rakiety
	w.kat += dt * w.kier * .7; var wx := w.dom.x + sin(w.kat) * 7 - w.x; var wz := w.dom.y + cos(w.kat * 1.3) * 4 - w.z; var l := maxf(1, hyp(wx, wz)); var v := minf(w.k.predkosc * 1.15, l * 1.1); w.vx = damp(w.vx, wx / l * v, 1.5, dt); w.vz = damp(w.vz, wz / l * v, 1.5, dt)
	w.x += w.vx * dt; w.z += w.vz * dt; w.v = hyp(w.vx, w.vz); w.wznies = damp(w.wznies, nad_wzgorzem(w.x, w.z, w.vx, w.vz), 2.4, dt); w.y = 9.6 + w.wznies + sin(czas * 1.7 + w.kat) * .25; w.wieza += dt * 29
	w.yaw += clampf(kat(atan2(OKRET.x - w.x, OKRET.y + 14 - w.z) - w.yaw) * 3, -2.2, 2.2) * dt; var n := sin(w.yaw); var c := cos(w.yaw); w.pitch = clampf((w.vx * n + w.vz * c) * .02, -.25, .25); w.roll = clampf(-(w.vx * c - w.vz * n) * .025, -.35, .35)
	if w.z < w.dom.y - 14: return
	w.cd -= dt; if w.cd > 0: return
	w.seria = (w.seria + 1) % 3; w.cd = .28 if w.seria else rnd(4.6, 6.4); var s2 := -1.0 if w.seria % 2 else 1.0
	var q := nowy(P.NABRZEZNA, Vector3(w.x + s2 * 1.8 * c, w.y - .7, w.z - s2 * 1.8 * n), Vector3(rnd(-1, 1), 0, 16), 7); q.hp = rnd(.25, 2.6); q.a.x = clampf(w.x + rnd(-8, 8), OKRET.x - 24, OKRET.x + 24); q.z0 = OKRET.y - 80; q.rany = 1.5; fx(Fx.RAKIETA, q.p, .6)
func rakieta(w: Wrog, dt: float) -> void: # rakieta balistyczna spada po łuku na pokład
	var a := w.dom - Vector2(w.x, w.z); var d2 := a.length(); var kr := w.k.predkosc * dt; a = a / maxf(d2, .01); w.x += a.x * kr; w.z += a.y * kr; w.vx = a.x * w.k.predkosc; w.vz = a.y * w.k.predkosc; w.yaw = atan2(a.x, a.y)
	var wys := func(o: float) -> float: return 4.5 + 27 * (1 - pow(1 - clampf(o / 150, 0, 1), 1.7))
	d2 -= kr; w.y = wys.call(d2); w.pitch = atan2(w.y - wys.call(maxf(0, d2 - 1)), 1.0); w.roll += dt * 1.2; if dt <= 0: return
	if d2 < 95: w.czekaj -= dt; if w.czekaj <= 0: w.czekaj = .03; fx(Fx.SMUGA, w.poz() - Vector3(a.x, -sin(w.pitch), a.y) * 3.1, 2.0)
	if d2 > 1.5: return
	w.martwy = true; wrogowie.erase(w); if namiar == w: namiar = null
	traf_okret(11, w.poz()); wstrzas = maxf(wstrzas, .7); potem.append([.2, w.poz() + Vector3(rnd(-4, 4), 0, rnd(-3, 3)), 1.2]); policz_atak()

func lodz(w: Wrog, dt: float) -> void: # łódź podwodna: wynurza się, torpedy wysyła w lotniskowiec, a rakiety w śmigłowiec
	var n := sin(w.yaw); var c := cos(w.yaw)
	if w.up < 1:
		w.czekaj -= dt; if w.czekaj > 0: return
		w.up = minf(1, w.up + dt / 4); var e := w.up * w.up * (3 - 2 * w.up); w.y = -6.5 * (1 - e); w.pitch = -.24 * sin(w.up * PI)
		if los(dt * 50): var u := rnd(-9, 10); fx(Fx.PLUSK if los(.6) else Fx.PARA, Vector3(w.x + n * u + rnd(-2, 2), .5, w.z + c * u + rnd(-2, 2)), 1.7)
		return
	w.kat += dt * .25; var s0 := sin(w.kat) * 5; w.x = w.dom.x + n * s0; w.z = w.dom.y + c * s0; w.v = cos(w.kat) * 1.25; w.y = sin(czas * 1.1 + w.id) * .13; w.pitch = sin(czas * .9 + w.id) * .012; w.roll = sin(czas * .7 + w.id * 2) * .03; w.wieza += dt * 1.6
	if los(dt * 5): var u := 9.6 * signf(w.v); fx(Fx.PLUSK, Vector3(w.x + n * u + rnd(-1, 1), .3, w.z + c * u + rnd(-1, 1)), .8)
	if w.hp < w.k.hp * .5 and los(dt * 9): fx(Fx.OGIEN if los(.25) else Fx.DYM, Vector3(w.x - n * 4, 2, w.z - c * 4), 1.1)
	if tonie > 0: return
	w.c1 -= dt
	if w.c1 < 0:
		w.c1 = rnd(11, 14); var t := dodaj_wroga(["torpeda", w.x + n * 11.5, w.z + c * 11.5, "torpeda", 0, 0]); t.lowi = 7; t.yaw = w.yaw; t.y = -.5; t.v = 3; t.dom = Vector2(OKRET.x + rnd(-20, 20), OKRET.y - 7)
		fx(Fx.RAKIETA, t.poz(), .4); for i in 5: fx(Fx.PLUSK, Vector3(t.x + rnd(-1, 1), .4, t.z + rnd(-1, 1)), 1.3)
		if not torpedy: torpedy = true; baner("Torpeda w wodzie!", "Zniszcz ją, zanim trafi w lotniskowiec")
	if martwy > 0 or stoi and nad_okretem(x, z, 0) or hyp(x - w.x, z - w.z) > w.k.zasieg: return
	w.c2 -= dt; if w.c2 > 0: return
	w.c2 = rnd(9, 12); var p := Vector3(w.x - n * 4.5, 2.2, w.z - c * 4.5); var q := nowy(P.PRZECIWLOTNICZA, p, Vector3(n * 2, 14, c * 2), 6.5); q.rany = w.k.rany; q.sp = 15; fx(Fx.RAKIETA, p); for i in 6: fx(Fx.PARA, p + Vector3(rnd(-1, 1), rnd(-.5, .5), rnd(-1, 1)), 1.1)
var torpedy := false
func torpeda(w: Wrog, dt: float) -> void: # płynie tuż pod powierzchnią, zostawia biały ślad
	var a := w.dom - Vector2(w.x, w.z); w.v = minf(w.k.predkosc, w.v + dt * 3); w.yaw += clampf(kat(atan2(a.x, a.y) - w.yaw), -1.2 * dt, 1.2 * dt); w.x += sin(w.yaw) * w.v * dt; w.z += cos(w.yaw) * w.v * dt; w.y = minf(.12, w.y + dt * .4); w.roll += dt * 2
	w.czekaj -= dt; if w.czekaj <= 0: w.czekaj = .07; fx(Fx.PLUSK, Vector3(w.x - sin(w.yaw) * 2, .25, w.z - cos(w.yaw) * 2), .55)
	if w.z < OKRET.y - 8: return
	w.martwy = true; wrogowie.erase(w); if namiar == w: namiar = null
	traf_okret(w.k.rany, Vector3(w.x, 1.5, w.z)); wstrzas = maxf(wstrzas, .6); for i in 7: fx(Fx.PLUSK, Vector3(w.x + rnd(-2, 2), rnd(.5, 3), w.z + rnd(-1, .5)), 2.2)

func podmuch(a: float, b: float, r: float, n: float, wys := 0.0) -> void:
	for w in wrogowie.duplicate():
		if absf(w.x - a) > 20 or absf(w.z - b) > 20 or w.k.lata != (wys > 5): continue # wybuch na ziemi nie rani śmigłowców i odwrotnie
		var q: float = odl(w, a, b) - w.k.r; if q < r: zran(w, n * (1 - maxf(0, q) / r * .6))

func ran(n: float) -> void:
	if martwy > 0 or faza != Faza.GRA: return
	n *= TRUDNOSC * sila * s.rany; hp -= n; fx(Fx.WIBRUJ, ja(), 60 if n > 8 else 20); if hp > 0: return
	hp = 0; martwy = .01; fx(Fx.WYBUCH, ja()); baner("Trafiony!")

# ---------- krok gry ----------
func krok(dt: float) -> void:
	czas += dt; combo_t -= dt; wstrzas = maxf(0, wstrzas - dt * 2.4); if faza != Faza.GRA: return
	if kampania and martwy <= 0: auto_t -= dt; if auto_t <= 0: auto_t = 30; fx(Fx.ZAPIS, ja())
	bank(); lec(dt); if faza != Faza.GRA: return
	radar = kampania and wrogowie.any(func(w): return w.k.id == "radar")
	for w in wrogowie.duplicate(): if not w.martwy and (not kampania or w.k.id == "shore" or w.lowi > 2 or w.tag == "f35" or w.tag == "lina" or absf(w.z - z) < 115): rusz(w, dt)
	for i in range(wraki.size() - 1, -1, -1): spadaj(wraki[i], dt); if wraki[i].t < 0: wraki.remove_at(i)
	wciagaj(dt); obrona(dt); if at_cel: atak(dt)
	for i in range(flary.size() - 1, -1, -1): var f := flary[i]; f.t -= dt; f.v = Vector3(f.v.x * (1 - dt), f.v.y - 7 * dt, f.v.z * (1 - dt)); f.p += f.v * dt; if f.t < 0 or f.p.y < 0: flary.remove_at(i)
	if pl.ma_wlaz and kampania:
		var b: Wrog = null
		for w in wrogowie: if w.k.kolos or w.k.behemot: b = w
		wlaz = clampf(wlaz + (-1 if b and not b.otwarty else 1) * dt / 2, 0, 1)
	lot_pociskow(dt)
	for i in range(potem.size() - 1, -1, -1): potem[i][0] -= dt; if potem[i][0] < 0: fx(Fx.WYBUCH, potem[i][1], potem[i][2]); wstrzas = maxf(wstrzas, .5); potem.remove_at(i)
	if samolot and faza == Faza.GRA: lec_samolotem(dt)

func lec(dt: float) -> void:
	var i := we.limit_length(1); if martwy > 0: i = Vector2.ZERO
	var dno := POKLAD + 1.1 if nad_okretem(x, z, 1) else 1.1; var moc := 0.0 if obroty < .9 else clampf(.12 + (y - dno) / 2.6, 0, 1); obroty = minf(1, obroty + .5 * dt)
	var ax := (i.x - i.y) * .7071 * s.predkosc * moc; var az := (-i.x - i.y) * .7071 * s.predkosc * moc; var ox := vx; var oz := vz
	if martwy <= 0: vx = damp(vx, ax, 2.3, dt); vz = damp(vz, az, 2.3, dt)
	x += vx * dt; z += vz * dt; var mz := MINZ if kampania else -LIMX; if absf(x) > LIMX: x = clampf(x, -LIMX, LIMX); vx = 0
	if z < mz or z > MAXZ: z = clampf(z, mz, MAXZ); vz = 0
	var pred := hyp(vx, vz)
	if martwy <= 0:
		celuj(); var chce := yaw
		if wskaz: chce = atan2(cel.x - x, cel.z - z)
		elif namiar and ogien: chce = atan2(namiar.x - x, namiar.z - z)
		elif hyp(ax, az) > 3: chce = atan2(ax, az)
		if stoi and y < dno + .6: chce = yaw
		yaw += clampf(kat(chce - yaw) * 5, -s.skret, s.skret) * dt
		var L := d.ladowisko; var przy := hyp(x - L.x, z - L.z) < 5; var siada := przy and i == Vector2.ZERO and not ogien and pred < 4 or obroty < .9
		if siada and przy: x = damp(x, L.x, 1.2, dt); z = damp(z, L.z, 1.2, dt)
		stoi = siada; if y > 8: lecial = true
		var wieza := przy_wiezy(x, z); var gora := 0.0 if siada else nad_wzgorzem(x, z, vx, vz); var wy := L.y if siada else 16.0 if wieza else (11.0 if nad_okretem(x, z, 3) else 9.0) + gora
		y = damp(y, wy, 1.5 if siada else 3.4 if wieza or gora > 0 and wy > y else 1.7, dt)
		if siada and przy and y < L.y + 1.5: obsluz(dt)
		else: obsluga = 0
		if faza != Faza.GRA: return
		if not kampania: ciezkie = minf(s.ciezkie, ciezkie + dt * s.ciezkie * .03); lekkie = minf(s.lekkie, lekkie + dt * s.lekkie * .025)
		elif not siada:
			var bylo := paliwo; paliwo -= dt * s.spalanie; if bylo >= MALO and paliwo < MALO: baner("Mało paliwa"); fx(Fx.KLIK, ja(), 2)
			if paliwo <= 0: paliwo = 0; ran(99999); baner("Brak paliwa", "Śmigłowiec spada")
		cd_rakiet -= dt; cd_ognia -= dt; cd_flar = maxf(0, cd_flar - dt); if ogien and cd_ognia <= 0: cd_ognia = s.tempo; strzel()
		dz_yaw = clampf(kat(atan2(cel.x - x, cel.z - z) - yaw), -1.6, 1.6); dz_pitch = atan2(y - cel.y, maxf(4, hyp(cel.x - x, cel.z - z))) * .8
		if not kampania and wrogowie.is_empty():
			if przerwa <= 0: przerwa = 3; punkty += fala * 250; hp = minf(100, hp + 25); ciezkie = s.ciezkie; lekkie = s.lekkie; baner("Teren czysty", tr("Premia +%d, pancerz +25") % (fala * 250)); fx(Fx.DOBRZE, ja())
			przerwa -= dt; if przerwa <= 0: przerwa = 0; nowa_fala()
	else:
		martwy += dt; yaw += 7 * dt; var ziemia := 1 + wzgorze(x, z, 0)
		if not rozbity:
			y -= (2 + martwy * 7) * dt; if los(dt * 40): fx(Fx.OGIEN, ja())
			if y < ziemia: rozbity = true; y = ziemia; vx = 0; vz = 0; fx(Fx.WYBUCH, ja(), 2.4); if ziemia < 1.5: fx(Fx.SLAD, Vector3(x, 0, z), 4)
		if martwy > 3.2:
			if kampania: zycia -= 1
			if not kampania or zycia <= 0: przegraj("smiglowce"); return
			var w := mokro(x, z)
			for n in ludzie: upusc("man", (clampf(x, 10 - LIMX, LIMX - 10) if w else x) + n * 3, brzeg(x) - 6 if w else z + 3)
			if niesie: upusc(niesie, clampf(x, 10 - LIMX, LIMX - 10), brzeg(x) - 6 if w else z)
			pociski.clear(); gotow(); lecial = true; auto_t = .5; baner("Nowy śmigłowiec", tr("Pozostałe życia: %d") % zycia)
	var sn := sin(yaw); var cs := cos(yaw); var px := (vx - ox) / dt * .5 + vx; var pz := (vz - oz) / dt * .5 + vz
	pitch = damp(pitch, clampf((px * sn + pz * cs) * .018, -.38, .38), 5, dt); roll = damp(roll, clampf(-(px * cs - pz * sn) * .02, -.42, .42), 5, dt)
	if hp < 35 and martwy <= 0 and los(dt * 14): fx(Fx.DYM, Vector3(x - sn, y + 1, z - cs), .6)
	if y < 7.8 and not nad_okretem(x, z, 1) and not rozbity and los(dt * 26): var a := rnd(0, TAU); fx(Fx.PLUSK if mokro(x, z) else Fx.KURZ, Vector3(x + cos(a) * 3, .3, z + sin(a) * 3))

func przegraj(p: String) -> void: faza = Faza.PRZEGRANA; powod = p; bank()

func pelny() -> bool: return hp > 99.5 and lekkie > s.lekkie - .05 and ciezkie > s.ciezkie - .05 and (not kampania or paliwo > s.bak - .5 and amunicja > s.pociski - 1)
func obsluz(dt: float) -> void: # ludzie wysiadają, tankowanie i naprawa, potem wybór śmigłowca, na końcu podsumowanie misji
	hp = minf(100, hp + 13 * dt); ciezkie = minf(s.ciezkie, ciezkie + s.ciezkie * .22 * dt); lekkie = minf(s.lekkie, lekkie + s.lekkie * .22 * dt)
	if kampania: paliwo = minf(s.bak, paliwo + s.bak * .22 * dt); amunicja = minf(s.pociski, amunicja + s.pociski * .22 * dt)
	if kampania and ludzie > 0: uratowani += ludzie; zarob(ludzie * 1000); napis(ja() + Vector3.UP * 2, tr("Uratowani: %d, +%d") % [ludzie, ludzie * 1000]); ludzie = 0; fx(Fx.DOBRZE, ja())
	if kampania and niesie: przywiezione.append(niesie); napis(ja() + Vector3.UP * 2, "+3000"); zarob(3000); baner(LUPY[niesie][1], "Wykonaj pozostałe cele" if nastepny() else ""); niesie = ""; fx(Fx.DOBRZE, ja())
	var zajety := not pelny(); if lecial or zajety: obsluga += dt
	else: obsluga = 0
	if zajety and los(dt * 14): fx(Fx.PARA, Vector3(x + rnd(-2, 2), y + rnd(0, 2), z + rnd(-2, 2)), .3)
	if zajety or lecial and obsluga < 1.6: return
	var koniec := kampania and nastepny() == null; obsluga = 0
	if koniec and not "win" in przywiezione: przywiezione.append("win"); zarob(1000 + zycia * 500); if pr.ukonczone == misja: pr.ukonczone = misja + 1
	bank(); if pytaj(): return
	if koniec: faza = Faza.WYGRANA; fx(Fx.DOBRZE, ja())
func pytaj() -> bool: # wybór śmigłowca po każdym lądowaniu na okręcie
	if not lecial: return false
	lecial = false; bank(); var l := pr.zdobyte(); nowe = l.filter(func(k): return not k in pr.stat.widziane); byl = pr.stat.smiglowiec
	for k in l: if not k in pr.stat.widziane: pr.stat.widziane.append(k)
	if nowe.size():
		fx(Fx.DOBRZE, ja()); var n: String = nowe[-1]; if d.smiglowiec(n).cena > d.smiglowiec(byl).cena: pr.stat.smiglowiec = n
	faza = Faza.WYBOR; return true
func wybierz() -> void:
	if faza != Faza.WYBOR: return
	faza = Faza.GRA; if pr.stat.smiglowiec != s.id: s = d.smiglowiec(pr.stat.smiglowiec); hp = 100; pelne_uzbrojenie(); obroty = .3; baner(s.nazwa, "Gotowy do startu")

func wciagaj(dt: float) -> void: # zwolnij nad ładunkiem, żeby go zaczepić; potem możesz lecieć, ładunek już się nie zerwie
	if lina and martwy > 0:
		lina.x = clampf(lina.x, 6 - LIMX, LIMX - 6); if mokro(lina.x, lina.z): lina.z = brzeg(lina.x) - 6
		lina.w = 0; lina = null
	if lina == null and martwy <= 0 and not stoi and hyp(vx, vz) < 8:
		var bd := 4.4
		for i in rzeczy: var q := hyp(i.x - x, i.z - z); if q < bd and not (i.rodzaj == "man" and ludzie >= s.miejsca): bd = q; lina = i
		if lina: fx(Fx.PING, ja())
	for i in rzeczy: if i != lina and i.y > 0: i.y = maxf(0, i.y - 14 * dt)
	if lina == null: return
	var w := lina; w.w += dt / WCIAGANIE; var f := 5 + w.w * 12; w.x = damp(w.x, x, f, dt); w.z = damp(w.z, z, f, dt); w.y = maxf(0, (y - 2.4) * minf(1, w.w) ** .8); if w.w < 1: return
	rzeczy.erase(w); lina = null; var t: String = d.rzeczy[w.rodzaj][0]
	match w.rodzaj:
		"fuel": paliwo = minf(s.bak, paliwo + 35)
		"ammo": amunicja = minf(s.pociski, amunicja + roundf(s.pociski * .45)); lekkie = minf(s.lekkie, lekkie + ceilf(s.lekkie / 2.0)); ciezkie = minf(s.ciezkie, ciezkie + ceilf(s.ciezkie / 2.0))
		"armor": hp = minf(100, hp + 35)
		"man": ludzie += 1; t = tr("Na pokładzie %d/%d") % [ludzie, s.miejsca]
		_: niesie = w.rodzaj; baner(LUPY[niesie][0], "Zawieź go na okręt"); auto_t = .5
	napis(ja() + Vector3.UP * 2, t); fx(Fx.DOBRZE, ja())

func obrona(dt: float) -> void: # działka okrętu strzelają do rakiet z plaży
	for m in dzialka:
		m.cd -= dt; var b: Pocisk = null; var bd := 46.0
		for q in pociski: if q.rodzaj == P.NABRZEZNA: var o := q.p.distance_to(m.p); if o < bd: bd = o; b = q
		var bw: Wrog = null
		if b == null and at_st == 1: # rakiety balistyczne działka tylko osłabiają
			for w in wrogowie: if w.lowi == 5: var o := w.poz().distance_to(m.p); if o < bd: bd = o; bw = w
			if bw: b = Pocisk.new(); b.p = bw.poz(); b.v = Vector3(bw.vx, 0, bw.vz)
		var e := kat((atan2(b.p.x - m.p.x, b.p.z - m.p.z) - PI / 2 if b else m.spocz + sin(czas * .4 + m.p.x) * .5) - m.yaw); m.yaw += clampf(e * 8, -3.2, 3.2) * dt; m.pitch = damp(m.pitch, -atan2(b.p.y - m.p.y, hyp(b.p.x - m.p.x, b.p.z - m.p.z)) if b else 0.0, 6, dt)
		if b == null or absf(e) > .12: continue
		m.obrot += dt * 40; b.hp -= dt; if bw: zran(bw, dt * .5)
		if m.cd <= 0: m.cd = .05; var t := bd / 85; var v := (b.p + b.v * t - m.p + Vector3(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1))).normalized(); nowy(P.DZIALKO, m.p + v * 1.7, v * 85, t + .12); fx(Fx.BLYSK, m.p + v * 1.8, .2); fx(Fx.DZIALKO, m.p)
	if not kampania: return
	cd_ataku = maxf(0, cd_ataku - dt); if okret < 70 and los(dt * (80 - okret) * .25): fx(Fx.OGIEN if los(.3) else Fx.DYM, Vector3(OKRET.x + rnd(-20, 20), 5, OKRET.y - 5 + rnd(-2, 2)), 1.4)
	if tonie > 0: tonie -= dt; if los(dt * 7): fx(Fx.WYBUCH, Vector3(OKRET.x + rnd(-24, 24), rnd(4, 8), OKRET.y + rnd(-6, 6)), 1.4)
	if tonie < 0: tonie = 0; przegraj("okret")

# ---------- samolot ----------
func zran_samolot(n: float) -> void:
	var p := samolot; if p.st > 4 or faza != Faza.GRA: return
	var a := p.hp; p.hp -= n * sila * TRUDNOSC * (.45 if pulapka() else 1.0)
	for q in [.6, .3]: if a > PHP * q and p.hp <= PHP * q: baner("Samolot obrywa" if q > .5 else "Samolot płonie", "Zniszcz pojazdy wokół niego")
	if p.hp <= 0: p.hp = 0; p.st = 6; p.v = 0; p.vz = 0; baner("Samolot zniszczony"); for i in 14: potem.append([i * .2, Vector3(p.x + rnd(-5, 5), rnd(2, 7), p.z + rnd(-18, 18)), rnd(1.2, 2.4)])
func w_samolot(q: Vector3) -> bool: var p := samolot; var dx := q.x - p.x; var dz := q.z - p.z; var c := cos(p.yaw); var n := sin(p.yaw); return absf(dx * c - dz * n) < 3.2 and absf(dx * n + dz * c) < 21 and absf(q.y - p.y - 4) < 3.6
func najazd() -> bool: # nowy pojazd wyjeżdża z garażu, a gdy w pobliżu nie ma garażu, zza ogrodzenia
	var p := samolot; var u := rng.randf(); var dal := p.z < -120; var gar := wrogowie.filter(func(w): return w.k.id == "gar" and absf(w.z - p.z) < 130); gar.sort_custom(func(a, b): return absf(a.z - p.z) < absf(b.z - p.z))
	var w := dodaj_wroga(["jeep" if u < .46 else "tank" if u < .72 else "zsu" if u < .88 or not dal else "grad", 0.0, 0.0, "", 0, 0]); var g: Wrog = gar[rng.randi() % mini(2, gar.size())] if gar.size() else null
	if g: w.x = g.x - signf(g.x) * 10; w.z = g.z + rnd(-3, 3)
	else: w.x = (-1 if los(.5) else 1) * (LIMX - 3); w.z = clampf(p.z + rnd(-45, 45), MINZ + 6, 60)
	w.yaw = -PI / 2 if w.x > 0 else PI / 2; w.lowi = 1 if los(.68) else 2; w.oz = rnd(-15, 15); w.dyst = rnd(20, 27); return g != null
func lec_samolotem(dt: float) -> void:
	var p := samolot; if p.st == 7: return
	if p.st == 6:
		if los(dt * 30): fx(Fx.OGIEN if los(.4) else Fx.DYM, Vector3(p.x + rnd(-3, 3), rnd(3, 7), p.z + rnd(-17, 17)), 1.8)
		p.koniec -= dt; if p.koniec < 0: przegraj("samolot")
		return
	var q := hyp(x - p.x, z - p.z)
	match p.st:
		0: if martwy <= 0 and not stoi and q < 92 and (at_cel == null or at_st == 2): p.st = 1; baner("Samolot rusza", "Osłaniaj go aż do startu"); fx(Fx.DOBRZE, ja())
		1:
			var blok := wrogowie.any(func(w): return w.tag == "block" and w.z < p.z and p.z - w.z < 36); if blok and not p.stoi: baner("Pas zablokowany", "Zniszcz blokadę przed samolotem")
			p.stoi = blok; p.v = damp(p.v, 0.0 if blok else 3.0, 1.6 if blok else .8, dt); p.z -= p.v * dt; p.vz = -p.v; if p.z < -367: p.st = 2; p.v = 0; p.vz = 0; baner("Samolot zawraca", "Zaraz będzie startował")
		2: p.yaw = maxf(0, p.yaw - dt * .36); if p.yaw <= 0: p.st = 3; p.t = 15
		3:
			if p.pul < 3 and los(dt * 16): fx(Fx.PARA, Vector3(p.x + (-1 if los(.5) else 1) * rnd(6, 13), 2.6, p.z - 3 - rnd(0, 6)))
			match p.pul: # pułapka: wieżyczki łapią samolot linami, potem nadlatuje F-35
				0:
					p.pul = 1; p.pt = 6; fx(Fx.ALARM, ja()); baner("Pułapka!", "Wieżyczki łapią samolot linami"); for o in LAPACZE: var w := dodaj_wroga(["lapacz", p.x + o.x, p.z + o.y, "lina", 0, 0]); w.yaw = atan2(-o.x, -o.y * .4); w.czekaj = rnd(0, .8)
				1:
					p.pt -= dt; if p.pt < 0: p.pul = 2; var w := dodaj_wroga(["f35", p.x + 46, MINZ - 95, "f35", 0, 0]); w.y = 30; w.yaw = 0; w.dom = Vector2(p.x + 20, p.z + 34); w.c1 = 1; w.c2 = 2.5; w.c3 = 6; fx(Fx.ALARM, ja()); baner("Nadlatuje F-35!", "Zestrzel go i uwolnij samolot")
				2: if not wrogowie.any(func(w): return w.tag == "lina" or w.tag == "f35"): p.pul = 3; p.t = 9; zarob(3000); auto_t = .5; fx(Fx.DOBRZE, ja()); baner("Samolot wolny!", "Silniki na pełną moc")
			if p.pul < 3: p.st = 3
			else: p.t -= dt
			if p.pul == 3 and los(dt * 30): fx(Fx.PARA, Vector3(p.x + (-1 if los(.5) else 1) * rnd(6, 13), 2.6, p.z - 3 - rnd(0, 6)))
			if p.pul == 3 and p.t < 0: p.st = 4; baner("Startuje!")
		_:
			p.v = minf(46, p.v + dt * 3); p.z += p.v * dt; p.vz = p.v; var up := p.v > 33; p.pitch = damp(p.pitch, .2 if up else 0.0, 1.2, dt); if up: p.y += dt * minf(9, (p.v - 33) * 1.6)
			if q < 60: wstrzas = maxf(wstrzas, .28)
			if los(dt * 40): fx(Fx.PARA, Vector3(p.x + (-1 if los(.5) else 1) * rnd(6, 13), p.y + 2.6, p.z - 4))
			if p.st == 4 and p.y > 7: p.st = 5; zarob(5000); auto_t = .5; fx(Fx.DOBRZE, ja()); fx(Fx.SWIATLO, Vector3.ZERO, 0, "night"); baner("Samolot w powietrzu", "Wykonaj pozostałe cele" if nastepny() else "Wróć na okręt")
			if p.z > 330: p.st = 7
			if p.st == 4: for w in wrogowie.duplicate(): if absf(w.x - p.x) < 4.5 and w.z > p.z and w.z - p.z < 24: zran(w, 999)
	if p.st > 0 and p.st < 4: # odpychanie pojazdów spod kadłuba i kolejne fale
		var n := 0
		for w in wrogowie:
			if not w.k.staly and not w.k.lata and absf(w.z - p.z) < 24 and absf(w.x - p.x) < 6: w.x += (-1 if w.x < p.x else 1) * dt * 9
			if w.lowi == 1 or w.lowi == 2: n += 1
		p.cd -= dt * (.4 if stoi or martwy > 0 else 1.0)
		if p.cd < 0:
			if n >= (5 if pulapka() else 12 if p.st == 3 else 9): p.cd = 2.0
			else: # po dwa pojazdy naraz, w czasie walki z F-35 pojedynczo i rzadziej
				var g := najazd(); if n < 8 and not pulapka(): najazd()
				p.cd = (rnd(6, 8.5) - (1.5 if p.st > 1 else 0.0) if g else rnd(8, 11)) * (1.4 if pulapka() else 1.0)
	if p.hp < PHP * .6 and p.y < 20 and los(dt * (26 if p.hp < PHP * .3 else 9)): fx(Fx.OGIEN if los(.25) else Fx.DYM, Vector3(p.x + rnd(-2, 2), p.y + 6, p.z + rnd(-10, 8)), 1.4)
	p.szum -= dt; if p.szum < 0 and q < 90: p.szum = .35; fx(Fx.SILNIK, Vector3(p.x, 0, p.z), 2 if p.st > 2 else 1)
# łowcy samolotu strzelają do niego, chyba że jesteś tuż obok; pozostali do ciebie
func w_ciebie(w: Wrog) -> bool: return not (eskorta() and samolot.st > 0 and w.lowi and (martwy > 0 or stoi or hyp(x - w.x, z - w.z) > (11 if w.lowi == 1 else 34)))

# ---------- wróg ----------
func spadaj(w: Wrog, dt: float) -> void:
	w.t -= dt
	if w.spada:
		w.vy -= 15 * dt; w.y += w.vy * dt; w.x += w.vx * dt * .6; w.z += w.vz * dt * .6; w.yaw += dt * 6; w.pitch += dt * .5; if los(dt * 45): fx(Fx.OGIEN if los(.5) else Fx.DYM, w.poz())
		if w.y < .9: w.spada = false; w.y = .9; w.t = 2.0 if mokro(w.x, w.z) else 10.0; w.dym = czas + 7; w.pitch = .15; fx(Fx.WYBUCH, Vector3(w.x, 1, w.z), 1.7, "wybuch"); if not mokro(w.x, w.z): fx(Fx.SLAD, Vector3(w.x, 0, w.z), 3.2)
		return
	if w.k.id == "lodz": # tonie rufą w dół
		w.y -= dt * (.12 + (16 - w.t) * .06); w.pitch = maxf(-.5, w.pitch - dt * .05); w.roll += dt * .03; if los(dt * 14): var u := rnd(-8, 8); fx(Fx.PLUSK, Vector3(w.x + sin(w.yaw) * u, .4, w.z + cos(w.yaw) * u), 1.5)
		if w.y < -2.5: return
	if czas < w.dym and not w.uwolniony and absf(w.z - z) < 90 and los(dt * 9): fx(Fx.OGIEN if los(.4) else Fx.DYM, Vector3(w.x + rnd(-.7, .7), 1.3, w.z + rnd(-.7, .7)))
	if w.t < 2: w.y -= dt * 1.3

func rusz(w: Wrog, dt: float) -> void:
	var k := w.k; if w.trafiony > 0: w.trafiony -= dt
	if k.kolos: kolos(w, dt); return
	if k.id == "f35": f35(w, dt); return
	if k.id == "lapacz": lapacz(w, dt); return
	if k.behemot: behemot(w, dt); return
	if w.lowi == 5: rakieta(w, dt); return
	if w.lowi == 3: szturm(w, dt); return
	if w.lowi == 6: lodz(w, dt); return
	if w.lowi == 7: torpeda(w, dt); return
	if k.lata: hind(w, dt); return
	if k.klapa and w.up < 1:
		if not w.otwarty:
			if martwy <= 0 and hyp(x - w.x, z - w.z) < 38: for o in wrogowie: if o.k.klapa: o.otwarty = true
			if w.otwarty: baner("Twierdza", "Działa się wysuwają!"); fx(Fx.ALARM, ja())
			return
		w.czekaj -= dt; if w.czekaj > 0: return
		w.up = minf(1, w.up + dt / 1.5); if los(dt * 18): fx(Fx.PARA, Vector3(w.x + rnd(-2, 2), 1.6, w.z + rnd(-2, 2)), .7)
		return
	if k.id == "shore": # wyrzutnia na plaży strzela tylko do okrętu
		if tonie > 0: return
		w.cd -= dt; if w.cd > 0: return
		w.cd = rnd(7, 10); var q := nowy(P.NABRZEZNA, Vector3(w.x, 3.4, w.z), Vector3(rnd(-2, 2), 12, 9), 14); q.hp = rnd(1, 5.3); q.a.x = OKRET.x + rnd(-20, 20); q.z0 = w.z; for i in 6: fx(Fx.PARA, Vector3(w.x + rnd(-1, 1), 1.5, w.z - 2.5 - rnd(0, 2)))
		fx(Fx.RAKIETA, Vector3(w.x, 2, w.z), .6); return
	if k.kreci: w.wieza += dt * 1.3; return
	if not k.staly: jedz(w, dt)
	if k.zasieg <= 0: return
	var na_mnie := w_ciebie(w); var q := ja() if na_mnie else Vector3(samolot.x, 4 + samolot.y, samolot.z + clampf(w.z - samolot.z, -13, 13)); var dx := q.x - w.x; var dz := q.z - w.z; var dd := hyp(dx, dz); var ta := kat(atan2(dx, dz) - w.yaw - w.wieza); var zas := k.zasieg * (1.15 if radar else .95)
	if dd < zas + 8: w.wieza += clampf(ta * 4, -2.4, 2.4) * dt
	if na_mnie and (martwy > 0 or stoi and nad_okretem(x, z, 0)) or dd > zas: return
	w.cd -= dt / .95 * (1.25 if radar else 1.0) * (1 + clampf(-w.z / KROK, 0, 3) * .05 if kampania else 1.0); if w.cd > 0 or absf(ta) > .25: return
	match k.ogien:
		"mg": strzal_wroga(w, P.SERIA, k.v, k.rany, k.rozrzut, q, na_mnie); w.seria = (w.seria + 1) % k.seria; w.cd = k.odstep if w.seria > 0 else maxf(.8, k.przerwa - fala * .05); fx(Fx.WROG, Vector3(w.x, 2, w.z))
		"shell": strzal_wroga(w, P.CZOLGOWY, 36, 13, 1.2, q, na_mnie); w.cd = maxf(minf(2, k.przerwa), k.przerwa - fala * .1); fx(Fx.CZOLG, Vector3(w.x, 2, w.z)); for i in 3: fx(Fx.PARA, Vector3(w.x + sin(w.yaw + w.wieza) * 3.5, 2.2, w.z + cos(w.yaw + w.wieza) * 3.5), .5)
		"sam": strzal_wroga(w, P.PRZECIWLOTNICZA, 12, 22, 0, q, na_mnie).sp = 15 + minf(5, fala * .4); w.cd = maxf(3.5, k.przerwa - fala * .1); fx(Fx.RAKIETA, Vector3(w.x, 2, w.z))
		_: # salwa niekierowanych rakiet; wyrzutnie twierdzy na zmianę z rakietą naprowadzaną
			if k.ogien == "mix" and w.alt: w.alt = false; w.cd = k.przerwa; var o := strzal_wroga(w, P.PRZECIWLOTNICZA, 12, 14, 0, q, na_mnie); o.t = 6; fx(Fx.RAKIETA, Vector3(w.x, 2, w.z)); return
			if w.seria == k.seria - 1: w.alt = true
			if w.seria == 0 and na_mnie: salwa_t = czas + 1.6
			strzal_wroga(w, P.SALWOWA, k.v + rnd(-1.5, 1.5), k.rany, k.rozrzut, q, na_mnie); w.seria = (w.seria + 1) % k.seria; w.cd = k.odstep if w.seria else k.przerwa; var a := w.yaw + w.wieza; fx(Fx.PARA, Vector3(w.x - sin(a) * 2.8, 2, w.z - cos(a) * 2.8), .8); if w.seria & 1: fx(Fx.SALWA, Vector3(w.x, 2, w.z))

func strzal_wroga(w: Wrog, rodzaj: int, sp: float, rany: float, jit: float, c: Vector3, na_mnie: bool) -> Pocisk:
	var h := 3.2 if w.k.id == "bunker" else 2.2; var p := Vector3(w.x, h, w.z); var t := c.distance_to(p) / sp * .95; var cv := Vector3(vx, 0, vz) if na_mnie else Vector3(0, 0, samolot.vz); var gdzie := c + cv * t + Vector3(rnd(-jit, jit), 0, rnd(-jit, jit)); var q := (gdzie - p).normalized()
	if rodzaj == P.SERIA or rodzaj == P.CZOLGOWY: var l := p + q * Vector3(2.4, 1.5, 2.4); var k := nowy(rodzaj, l, balistyka(l, gdzie, sp * 1.3, .22), 3.2); k.rany = rany; k.pl = not na_mnie; k.opor = .22; return k
	var o := nowy(rodzaj, p + q * Vector3(2.4, 1.5, 2.4), q * sp, 6.5 if rodzaj == P.PRZECIWLOTNICZA else 3.0); o.rany = rany; o.sp = 15; o.pl = not na_mnie; return o

func jedz(w: Wrog, dt: float) -> void:
	var k := w.k
	if w.lowi: # łowca samolotu trzyma się z boku kadłuba
		var c := Vector2(samolot.x, samolot.z) if eskorta() else Vector2(x, z); w.tx = clampf(c.x + (-1 if w.x < c.x else 1) * w.dyst, 4 - LIMX, LIMX - 4); w.tz = clampf(c.y + w.oz, MINZ + 5, 66); w.stoj = .3 if hyp(w.tx - w.x, w.tz - w.z) < 5 else 0.0
	elif k.droga:
		var n := pl.wezly[w.do_]; var p := pl.wezly[w.od]; var l := maxf(.01, n.distance_to(p)); w.tx = n.x - (n.y - p.y) / l * 1.1; w.tz = n.y + (n.x - p.x) / l * 1.1
		if hyp(w.x - n.x, w.z - n.y) < 3.2: var o: Array = drogi[w.do_].filter(func(i): return i != w.od); var nx: int = o[rng.randi() % o.size()] if o.size() else w.od; w.od = w.do_; w.do_ = nx
	elif w.stoj > 0: w.stoj -= dt
	else:
		w.nav -= dt; if hyp(w.x - w.tx, w.z - w.tz) < 3 or w.nav < 0: w.nav = 12; w.stoj = rnd(.5, 3); var a := rnd(0, TAU); var R := 9.0 if kampania else 22.0; var o := w.dom if kampania else Vector2(w.x, w.z); w.tx = clampf(o.x + cos(a) * R, 6 - LIMX, LIMX - 6); w.tz = clampf(o.y + sin(a) * R, MINZ + 4, 68)
	var da := kat(atan2(w.tx - w.x, w.tz - w.z) - w.yaw); w.v = damp(w.v, 0.0 if w.stoj > 0 else k.predkosc * (1.45 if w.lowi else 1.0) * maxf(.25, cos(da)), 2.5, dt); if w.stoj <= 0: w.yaw += clampf(da, -1, 1) * (3.4 if k.droga or w.lowi else 1.5) * dt
	w.x += sin(w.yaw) * w.v * dt; w.z += cos(w.yaw) * w.v * dt; if absf(w.x - x) + absf(w.z - z) > 110 and not w.lowi: return # omijanie liczymy tylko dla tych, których widać
	if not k.droga or w.lowi:
		for o in przeszkody:
			var ex := w.x - o.x; var ez := w.z - o.y; var q := o.z + 1.5; if absf(ex) > q or absf(ez) > q: continue
			var l := hyp(ex, ez); if l < q and l > .01: w.x += ex / l * (q - l); w.z += ez / l * (q - l)
	for o in wrogowie:
		var ex := w.x - o.x; var ez := w.z - o.z; var q := k.r + o.k.r + .3; if absf(ex) > q or absf(ez) > q or o == w or o.k.lata: continue
		var l := hyp(ex, ez); if l < q and l > .01: w.x += ex / l * (q - l) * dt * 3; w.z += ez / l * (q - l) * dt * 3
	if w.v > 2 and los(dt * w.v * .5): fx(Fx.KURZ, Vector3(w.x - sin(w.yaw) * 2.2, .3, w.z - cos(w.yaw) * 2.2), .7)

# strzał z burty: o to miejsce lufy względem środka maszyny
func z_burty(w: Wrog, rodzaj: int, sp: float, rany: float, jit: float, o: Vector3, wys: float) -> Pocisk:
	var c := cos(w.yaw); var n := sin(w.yaw); var p := Vector3(w.x + o.x * c + o.z * n, wys, w.z - o.x * n + o.z * c); var t := hyp(x - w.x, z - w.z) / sp * .92; var gdzie := Vector3(x + vx * t + rnd(-jit, jit), y + rnd(-.6, .6), z + vz * t + rnd(-jit, jit)); var q := (gdzie - p).normalized()
	if rodzaj == P.SERIA: var k := nowy(rodzaj, p, balistyka(p, gdzie, sp * 1.3, .22), 3.0); k.rany = rany; k.opor = .22; return k
	var e := nowy(rodzaj, p, q * sp, 6.0 if rodzaj == P.PRZECIWLOTNICZA else 2.8); e.rany = rany; e.sp = 15; return e

func hind(w: Wrog, dt: float) -> void: # śmigłowiec wroga: patroluje okolicę, a gdy cię zobaczy, krąży wokół i strzela seriami
	var k := w.k; var dx := x - w.x; var dz := z - w.z; var dd := hyp(dx, dz); var lowy := martwy <= 0 and dd < 46 and (w.lowi == 4 or z < brzeg(x) + 30); w.kat += dt * w.kier * (.45 if lowy else .3); var R := 15.0 if lowy else 16.0
	var wx := (x if lowy else w.dom.x) + sin(w.kat) * R - w.x; var wz := (z if lowy else w.dom.y) + cos(w.kat) * R - w.z; var l := maxf(1, hyp(wx, wz)); var v := minf(k.predkosc, l * 1.1); w.vx = damp(w.vx, wx / l * v, 1.5, dt); w.vz = damp(w.vz, wz / l * v, 1.5, dt)
	for o in wrogowie: if o != w and o.k.lata: var ex := w.x - o.x; var ez := w.z - o.z; var e := hyp(ex, ez); if e < 7 and e > .01: w.vx += ex / e * (7 - e) * dt * 6; w.vz += ez / e * (7 - e) * dt * 6
	w.x = clampf(w.x + w.vx * dt, 2 - LIMX, LIMX - 2); w.z = clampf(w.z + w.vz * dt, MINZ, 136.0 if w.lowi == 4 else brzeg(w.x) + 14); w.v = hyp(w.vx, w.vz); w.wznies = damp(w.wznies, nad_wzgorzem(w.x, w.z, w.vx, w.vz), 2.4, dt); w.y = 9.6 + w.wznies + sin(czas * 1.7 + w.kat) * .25
	w.yaw += clampf(kat((atan2(dx, dz) if lowy else atan2(w.vx, w.vz)) - w.yaw) * 3, -2.2, 2.2) * dt; var n := sin(w.yaw); var c := cos(w.yaw); w.pitch = clampf((w.vx * n + w.vz * c) * .02, -.25, .25); w.roll = clampf(-(w.vx * c - w.vz * n) * .025, -.35, .35); w.wieza += dt * 29
	if not lowy or stoi and nad_okretem(x, z, 0) or dd > k.zasieg: return
	w.cd -= dt / .95; if w.cd > 0 or absf(kat(atan2(dx, dz) - w.yaw)) > .3: return
	if w.seria == 0: w.salwa += 1; if w.salwa % 4 == 0: z_burty(w, P.PRZECIWLOTNICZA, 13, 16, 0, Vector3(w.kier * 2, 0, 3), w.y - .6).t = 5; w.cd = 2.4; fx(Fx.RAKIETA, w.poz()); return
	z_burty(w, P.SERIA, 32, 3, 1.9, Vector3(0, 0, 3), w.y - .6).t = 2.2; w.seria = (w.seria + 1) % 7; w.cd = .11 if w.seria else k.przerwa; fx(Fx.WROG, w.poz())

func kolos(w: Wrog, dt: float) -> void: # czterowirnikowa forteca z podziemnego hangaru
	var k := w.k; var dx := x - w.x; var dz := z - w.z; var dd := hyp(dx, dz); var h := w.dom; var on := martwy <= 0; var odl := hyp(x - h.x, z - h.y)
	if w.up < 1:
		if not w.otwarty: if on and odl < 34: w.otwarty = true; baner("Uwaga!", "Właz hangaru się otwiera"); fx(Fx.ALARM, ja())
		if not w.otwarty or wlaz < 1: return
		w.up = minf(1, w.up + dt / 4.2); var e := w.up * w.up * (3 - 2 * w.up); w.y = -4 + 15 * e; w.yaw += kat(atan2(dx, dz) - w.yaw) * dt * .5; w.wieza += dt * (8 + 22 * w.up); wstrzas = maxf(wstrzas, .25)
		if los(dt * 40): var a := rnd(0, TAU); fx(Fx.KURZ, Vector3(w.x + cos(a) * 9, .5, w.z + sin(a) * 9), 1.5)
		if w.up >= 1: baner("Kolos", "Zestrzel go i zabierz chip AI")
		return
	var lowy := on and dd < 62 and odl < 85; var cz := w.hp / k.hp; w.kat += dt * w.kier * (.38 if lowy else .2); var R := 17.0 if lowy else 12.0
	var wx := clampf((x if lowy else h.x) + sin(w.kat) * R, 10 - LIMX, LIMX - 10) - w.x; var wz := clampf((z if lowy else h.y) + cos(w.kat) * R, MINZ + 4, 60) - w.z; var l := maxf(1, hyp(wx, wz)); var v := minf(k.predkosc, l); w.vx = damp(w.vx, wx / l * v, 1.1, dt); w.vz = damp(w.vz, wz / l * v, 1.1, dt)
	w.x += w.vx * dt; w.z += w.vz * dt; w.v = hyp(w.vx, w.vz); w.wznies = damp(w.wznies, nad_wzgorzem(w.x, w.z, w.vx, w.vz), 2, dt); w.y = 11 + w.wznies + sin(czas * 1.2) * .4; w.yaw += clampf(kat((atan2(dx, dz) if lowy else atan2(w.vx, w.vz)) - w.yaw) * 2, -1.3, 1.3) * dt; w.wieza += dt * 30
	# co ćwierć pancerza wybucha kolejny wirnik i maszyna przechyla się na tę stronę
	var n := sin(w.yaw); var c := cos(w.yaw); var tx := 0.0; var tz := 0.0
	for i in 4:
		var r: Vector2 = WIRNIKI[i]; var p := Vector3(w.x + r.x * c + r.y * n, w.y + 1, w.z - r.x * n + r.y * c)
		if cz < .75 - i * .25 and w.wirniki > 3 - i: w.wirniki = 3 - i; fx(Fx.WYBUCH, p, 1.7); wstrzas = maxf(wstrzas, .6); baner("Kolos traci wirnik", "Został 1" if i == 2 else tr("Zostały %d") % (3 - i))
		if w.wirniki <= 3 - i: tx += r.y; tz += r.x; if los(dt * 22): fx(Fx.OGIEN if los(.35) else Fx.DYM, p)
	w.pitch = tx * .016 + w.v * .008; w.roll = -tz * .013; if not lowy or stoi and nad_okretem(x, z, 0) or dd > k.zasieg: return
	var q := dt / .95 * (1.25 if cz < .5 else 1.0)
	if absf(kat(atan2(dx, dz) - w.yaw)) < .7:
		w.c1 -= q; if w.c1 < 0: w.b1 = (w.b1 + 1) % 14; z_burty(w, P.SERIA, 33, 2.6, 2.5, Vector3(1.2 if w.b1 & 1 else -1.2, 0, 5.5), w.y - 1.6); w.c1 = .09 if w.b1 else 1.9; fx(Fx.WROG, w.poz())
		w.c2 -= q
		if w.c2 < 0:
			if w.b2 == 0: salwa_t = czas + 1.5
			w.b2 = (w.b2 + 1) % 10; z_burty(w, P.SALWOWA, rnd(23, 26), 6, 3, Vector3(3.3 if w.b2 & 1 else -3.3, 0, 1.6), w.y - 1.6); w.c2 = .11 if w.b2 else 6.0; if w.b2 & 1: fx(Fx.SALWA, w.poz())
	w.c3 -= q; if w.c3 < 0: w.c3 = 7.5; fx(Fx.RAKIETA, w.poz()); for e in [-1, 1]: z_burty(w, P.PRZECIWLOTNICZA, 12, 14, 0, Vector3(e * 2.4, 0, 0), w.y - 1.6)

const LAPACZE := [Vector2(15, 14), Vector2(-15, 14), Vector2(15, -17), Vector2(-15, -17)]
func lapacz(w: Wrog, dt: float) -> void: # wieżyczka wysuwa się z ziemi i wystrzeliwuje w samolot linę; c1 to długość liny od 0 do 1
	if w.up < 1:
		w.czekaj -= dt; if w.czekaj > 0: return
		w.up = minf(1, w.up + dt / 1.8); var e := w.up * w.up * (3 - 2 * w.up); w.y = -5 * (1 - e); if los(dt * 24): fx(Fx.PARA, Vector3(w.x + rnd(-2, 2), .5, w.z + rnd(-2, 2)), 1.0)
		if w.up >= 1: fx(Fx.CZOLG, w.poz()); fx(Fx.BLYSK, Vector3(w.x, 4, w.z), .7)
		return
	if w.c1 < 1: w.c1 = minf(1, w.c1 + dt * 1.3); if w.c1 >= 1: fx(Fx.ISKRY, Vector3(samolot.x + signf(w.x - samolot.x) * 2.6, 5, w.z * .5 + samolot.z * .5), 1.2); fx(Fx.KLIK, w.poz(), 2)
func f35(w: Wrog, dt: float) -> void: # finałowy przeciwnik: przylatuje, zawisa i ostrzeliwuje śmigłowiec z działka i rakietami
	var k := w.k; var p := samolot; var dx := x - w.x; var dz := z - w.z; var dd := hyp(dx, dz); var cz := w.hp / k.hp; w.t -= dt; var n := sin(w.yaw); var c := cos(w.yaw)
	if w.t < 0: w.t = .35; if absf(dx) + absf(dz) < 120: fx(Fx.SILNIK, w.poz(), 1.0 if w.otwarty else 2.0)
	if not w.otwarty: # nadlot: hamuje ciągiem w dół, z zadartym dziobem
		var ax := w.dom.x - w.x; var az := w.dom.y - w.z; var l := maxf(.1, hyp(ax, az)); var v := clampf(l * .9, 3, 52); w.vx = damp(w.vx, ax / l * v, 2.5, dt); w.vz = damp(w.vz, az / l * v, 2.5, dt); w.x += w.vx * dt; w.z += w.vz * dt
		w.y = damp(w.y, 12 + minf(18, l * .2), 2, dt); w.yaw += clampf(kat((atan2(ax, az) if l > 20 else atan2(dx, dz)) - w.yaw) * 3, -1.8, 1.8) * dt; w.pitch = damp(w.pitch, -.3 if l < 45 and l > 6 else 0.0, 2.5, dt); if l < 5: w.otwarty = true; baner("F-35", "Zestrzel go i uwolnij samolot")
		return
	var lowy := martwy <= 0 and hyp(x - p.x, z - p.z) < 95 and dd < 80; w.czekaj -= dt; if w.czekaj < 0: w.czekaj = rnd(3.5, 6.5); w.kier = -w.kier if los(.6) else w.kier
	w.kat += dt * w.kier * (.42 if lowy else .15); var R := 14.5; var sx := x if lowy else w.dom.x; var sz := z if lowy else w.dom.y
	var wx := clampf(sx + sin(w.kat) * R, 10 - LIMX, LIMX - 10) - w.x; var wz := clampf(sz + cos(w.kat) * R, MINZ + 5, p.z + 90) - w.z; var l := maxf(1, hyp(wx, wz)); var v := minf(k.predkosc, l); w.vx = damp(w.vx, wx / l * v, 1.3, dt); w.vz = damp(w.vz, wz / l * v, 1.3, dt); w.x += w.vx * dt; w.z += w.vz * dt; w.v = hyp(w.vx, w.vz)
	w.wznies = damp(w.wznies, maxf(nad_wzgorzem(w.x, w.z, w.vx, w.vz), 3.5 if absf(w.x - p.x) < 22 and absf(w.z - p.z) < 30 else 0.0), 2, dt); w.y = damp(w.y, 11 + w.wznies + sin(czas * 1.5) * .35, 3, dt)
	w.yaw += clampf(kat((atan2(dx, dz) if lowy else atan2(p.x - w.x, p.z - w.z)) - w.yaw) * 3, -1.7, 1.7) * dt; w.pitch = damp(w.pitch, clampf((w.vx * n + w.vz * c) * .018, -.2, .2), 4, dt); w.roll = damp(w.roll, clampf(-(w.vx * c - w.vz * n) * .03, -.38, .38), 4, dt)
	if los(dt * 26): fx(Fx.PARA, Vector3(w.x + rnd(-6, 6), .4, w.z + rnd(-6, 6)), .9) # podmuch dysz podrywa pył
	if los(dt * 16): fx(Fx.PARA, Vector3(w.x - n * 5.6 + rnd(-.3, .3), w.y - 2.4, w.z - c * 5.6 + rnd(-.3, .3)), .6)
	if cz < .55 and los(dt * (24 if cz < .3 else 10)): fx(Fx.OGIEN if los(.35) else Fx.DYM, Vector3(w.x - n * 1.8 + rnd(-.6, .6), w.y + .4, w.z - c * 1.8 + rnd(-.6, .6)), 1.0)
	if not lowy or stoi and nad_okretem(x, z, 0) or dd > k.zasieg or absf(kat(atan2(dx, dz) - w.yaw)) > .5: return
	var q := dt / .95 * (1.3 if cz < .5 else 1.0)
	w.c1 -= q; if w.c1 < 0: w.b1 = (w.b1 + 1) % 14; z_burty(w, P.SERIA, 38, 2.8, 2.0, Vector3(0, 0, .9), w.y - .95); w.c1 = .07 if w.b1 else 1.7; fx(Fx.WROG, w.poz()); fx(Fx.BLYSK, w.poz() + Vector3(n * .9, -.95, c * .9), .3)
	w.c2 -= q; if w.c2 < 0: w.c2 = 6.5; fx(Fx.RAKIETA, w.poz()); for e in [-1, 1]: z_burty(w, P.PRZECIWLOTNICZA, 13, 13, 0, Vector3(e * .7, 0, 1), w.y - 1)
	if cz > .6: return # uszkodzony dokłada salwy niekierowanych rakiet
	w.c3 -= q
	if w.c3 < 0:
		if w.b2 == 0: salwa_t = czas + 1.4
		w.b2 = (w.b2 + 1) % 8; z_burty(w, P.SALWOWA, rnd(24, 27), 6, 2.8, Vector3(.75 if w.b2 & 1 else -.75, 0, 1), w.y - 1); w.c3 = .1 if w.b2 else 6.0; if w.b2 & 1: fx(Fx.SALWA, w.poz())

func behemot(w: Wrog, dt: float) -> void: # czołg na czterech gąsienicach z laserem, ukryty w hangarze wykutym w skale
	var k := w.k; var on := martwy <= 0; var dx := x - w.x; var dz := z - w.z; var dd := hyp(dx, dz)
	if w.up < 1:
		if not w.otwarty: if on and hyp(x - w.dom.x, z - w.dom.y) < 42: w.otwarty = true; baner("Uwaga!", "Wrota w skale się otwierają"); fx(Fx.ALARM, ja())
		if not w.otwarty or wlaz < 1: return
		w.up = minf(1, w.up + dt / 4.6); var e := w.up * w.up * (3 - 2 * w.up); w.x = w.dom.x; w.z = w.dom.y - 9 + 24 * e; w.yaw = 0; wstrzas = maxf(wstrzas, .22); if los(dt * 40): fx(Fx.KURZ, Vector3(w.x + (4 if los(.5) else -4), .4, w.z - 5), 1.5)
		if w.up >= 1: w.nx = -30 if x < w.x else 30; baner("Behemot", "Omijaj laser i zniszcz go")
		return
	# jeździ tam i z powrotem ulicą przed skałą
	var pali := w.ls > 0; if absf(w.x - w.nx) < 2.5: w.nx = -w.nx; w.stoj = rnd(1, 3)
	w.stoj -= dt; var da := kat(atan2(w.nx - w.x, (w.dom.y + 14.5 - w.z) * 2) - w.yaw); w.v = damp(w.v, 0.0 if w.stoj > 0 or pali else k.predkosc * maxf(0, cos(da)), 1.6, dt); if not pali: w.yaw += clampf(da, -.55, .55) * dt
	w.x += sin(w.yaw) * w.v * dt; w.z += cos(w.yaw) * w.v * dt; if w.v > 1 and los(dt * 14): fx(Fx.KURZ, Vector3(w.x - sin(w.yaw) * 7 + rnd(-3, 3), .4, w.z - cos(w.yaw) * 7 + rnd(-3, 3)), 1.2)
	if w.hp < k.hp * .5 and los(dt * (20 if w.hp < k.hp * .25 else 9)): fx(Fx.OGIEN if los(.3) else Fx.DYM, Vector3(w.x + rnd(-2, 2), 4, w.z + rnd(-3, 3)), 1.4)
	var ty := atan2(dx, dz) - w.yaw; var mw := .32 if pali else 1.6; w.wieza += clampf(kat(ty - w.wieza) * 4, -mw, mw) * dt; w.podwieza += clampf(kat(ty - w.podwieza) * 5, -3, 3) * dt
	var a := w.yaw + w.wieza; var m := Vector3(w.x + .3 * sin(w.yaw) + cos(a) * 2.95 + sin(a) * 7.1, 5.05, w.z + .3 * cos(w.yaw) - sin(a) * 2.95 + cos(a) * 7.1); w.lufa = m; var dal := not on or stoi and nad_okretem(x, z, 0) or dd > k.zasieg
	# laser: 1,5 s celowania, potem 1,1 s wiązki, która wolno goni cel
	if w.ls <= 0:
		w.wiazka = 0; if not dal: w.lc -= dt / .95; if w.lc < 0: w.ls = 2.6; w.tyk = 0; w.ld = (ja() - m).normalized(); laser_t = czas + 2.6; fx(Fx.LASER_LADUJ, m)
	else:
		var bylo := w.ls; w.ls -= dt; var celuje := w.ls > 1.1; var v := ja() - m; if w.ls > 1.4 or not celuje: w.ld = w.ld.lerp(v.normalized(), 1 - exp(-dt * (6 if celuje else .85))).normalized()
		w.wiazka = 1 if celuje else 2
		if not celuje:
			wstrzas = maxf(wstrzas, .3); if bylo > 1.1: fx(Fx.LASER, m)
			var t := v.dot(w.ld); w.tyk -= dt; if w.tyk < 0: w.tyk = .12; if on and t > 0 and (v - w.ld * t).length() < 1.7: ran(3.5); fx(Fx.ISKRY, ja(), 1)
		if w.ls <= 0: w.wiazka = 0; w.lc = 6.0 if w.hp < k.hp * .5 else 7.5
	if dal: return
	var q := dt / .95 * (1.2 if w.hp < k.hp * .5 else 1.0)
	w.c1 -= q; if w.c1 < 0: w.b1 = (w.b1 + 1) % 12; z_burty(w, P.SERIA, 33, 2.4, 2.6, Vector3(3.7 if w.b1 & 1 else -3.7, 0, 4), 4); w.c1 = .09 if w.b1 else 2.2; fx(Fx.WROG, w.poz())
	if w.ls <= 0:
		w.c2 -= q
		if w.c2 < 0:
			if w.b2 == 0: salwa_t = czas + 1.4
			w.b2 = (w.b2 + 1) % 12; z_burty(w, P.SALWOWA, rnd(23, 26), 6, 3, Vector3(3.7 if w.b2 & 1 else -3.7, 0, -3.9), 4); w.c2 = .11 if w.b2 else 6.5; if w.b2 & 1: fx(Fx.SALWA, w.poz())
	w.c3 -= q; if w.c3 < 0: w.c3 = 10; fx(Fx.RAKIETA, w.poz()); for e in [-1, 1]: z_burty(w, P.PRZECIWLOTNICZA, 12, 12, 0, Vector3(e * 3.7, 0, -3.9), 4)

# ---------- pociski ----------
static func steruj(q: Pocisk, a: Vector3, rate: float, sp: float, dt: float) -> void: q.v = q.v.normalized().lerp((a - q.p).normalized(), 1 - exp(-rate * dt)).normalized() * sp
func ziemia(q: Pocisk) -> void: # trafienie w ziemię albo wodę: fontanna pyłu i czasem rykoszet
	var w := mokro(q.p.x, q.p.z); fx(Fx.PLUSK if w else Fx.PYL, Vector3(q.p.x, .2, q.p.z), .9 if q.duzy else .5); if q.smugowy and los(.12 if w else .3): rykoszet(q, Vector3.UP, .8)
func lot_pociskow(dt: float) -> void:
	alarm = false; var blisko: Array[Wrog] = []
	for w in wrogowie: if absf(w.z - z) < 130: blisko.append(w)
	for i in range(pociski.size() - 1, -1, -1):
		if i >= pociski.size(): continue
		var q := pociski[i]
		if q.czekaj > 0: q.czekaj -= dt; if q.czekaj <= 0: fx(Fx.RAKIETA, q.p, .8)
		if q.czekaj > 0: continue
		q.t -= dt; var koniec := q.t < 0
		match q.rodzaj:
			P.CIEZKA: q.sp = minf(46, q.sp + 42 * dt); if q.cel and not q.cel.martwy: q.a = Vector3(q.cel.x, q.cel.y if q.cel.k.lata else .8, q.cel.z)
			P.PRZECIWLOTNICZA:
				if q.flara: if q.flara.t > 0: steruj(q, q.flara.p, 1.9, q.sp, dt); if q.p.distance_to(q.flara.p) < 1.5: koniec = true
				if q.flara == null:
					if q.pl: if eskorta(): steruj(q, Vector3(samolot.x, samolot.y + 4, samolot.z), 1.9, q.sp, dt)
					if not q.pl: steruj(q, ja(), 1.9, q.sp, dt); alarm = alarm or martwy <= 0
			P.NABRZEZNA:
				steruj(q, Vector3(q.a.x, 15 if (q.p.z - q.z0) / (OKRET.y - q.z0) < .55 else 3, OKRET.y - 6), 1.7, 17, dt)
				if q.hp <= 0: fx(Fx.WYBUCH, q.p, .7); pociski.remove_at(i); continue # zestrzelona przez działka okrętu
				if q.p.z > OKRET.y - 8 and q.p.y < 8:
					traf_okret(q.rany if q.rany > 0 else 6.0, q.p)
					pociski.remove_at(i); continue
			P.OKRETOWA:
				if q.cel and not q.cel.martwy: q.a = Vector3(q.cel.x, 0, q.cel.z) + q.o
				q.sp = minf(64, q.sp + 60 * dt); steruj(q, Vector3(q.a.x, 22 if hyp(q.a.x - q.p.x, q.a.z - q.p.z) > 34 else .4, q.a.z), 5, q.sp, dt)
				if q.p.y < 1.6 or q.t < 0: fx(Fx.WYBUCH, Vector3(q.p.x, .8, q.p.z), 1.3); fx(Fx.SLAD, q.p, 2.4); podmuch(q.p.x, q.p.z, 4, 26); pociski.erase(q); continue
		if q.rodzaj == P.CIEZKA: steruj(q, q.a if q.cel else Vector3(q.a.x, .8, q.a.z), 5, q.sp, dt)
		if q.opor > 0: q.v *= exp(-q.opor * dt); q.v.y -= G * dt * (2.5 if q.odbity else 1.0)
		q.p += q.v * dt
		if q.odbity: if q.t < 0 or q.p.y < .1: pociski.erase(q)
		if q.odbity: continue
		if q.rodzaj <= P.CIEZKA:
			for w in blisko: if not w.martwy:
				var r := w.k.r + .25; var ex := w.x - q.p.x; var ez := w.z - q.p.z; var dl := 8.0 if w.k.id == "lodz" else 0.0; if absf(ex) > r + .2 + dl or absf(ez) > r + .2 + dl: continue
				if w.k.lata and w.poz().distance_to(q.p) < w.k.r + .4 or not w.k.lata and q.p.y < w.k.wys and odl(w, q.p.x, q.p.z) < r:
					koniec = true; if q.rodzaj == P.POCISK: zran(w, s.sila * (1.3 if w.k.staly and not w.k.maly else 1.0)); fx(Fx.ISKRY, q.p, 1.0 if q.duzy else .6); if los(.16 if w.k.pancerny else .06): rykoszet(q, Vector3(q.p.x - w.x, 1.2, q.p.z - w.z).normalized(), 1.0)
					if q.rodzaj == P.POCISK and q.duzy: podmuch(q.p.x, q.p.z, 1.5, .632, q.p.y)
					break
			if q.p.y < .15: koniec = true; if q.rodzaj == P.POCISK: ziemia(q); if q.duzy: podmuch(q.p.x, q.p.z, 1.5, .632)
			if koniec and q.rodzaj != P.POCISK: var l := q.rodzaj == P.LEKKA; fx(Fx.WYBUCH, Vector3(q.p.x, maxf(.5, q.p.y), q.p.z), .5 if l else 1.0); podmuch(q.p.x, q.p.z, 2.6 if l else 3.6, 7 if l else 22, q.p.y); if q.p.y < 3: fx(Fx.SLAD, Vector3(q.p.x, 0, q.p.z), 1.2 if l else 1.9)
		elif q.rodzaj <= P.PRZECIWLOTNICZA:
			if q.pl and samolot and samolot.st < 5 and w_samolot(q.p): koniec = true; zran_samolot(q.rany); fx(Fx.ISKRY, q.p, .7 if q.rodzaj == P.SERIA else 2.0)
			elif martwy <= 0 and q.p.distance_to(ja()) < (1.5 if q.rodzaj == P.SERIA else 1.6 if q.rodzaj == P.SALWOWA else 1.9): koniec = true; fx(Fx.ISKRY, q.p, .7 if q.rodzaj == P.SERIA else 2.0); ran(q.rany)
			elif q.p.y < 0: koniec = true; if q.rodzaj == P.SERIA: ziemia(q)
			if koniec and q.rodzaj == P.CZOLGOWY: fx(Fx.WYBUCH, Vector3(q.p.x, maxf(.4, q.p.y), q.p.z), .5); if q.p.y < 1: fx(Fx.SLAD, Vector3(q.p.x, 0, q.p.z), 1.0)
			if koniec and q.rodzaj >= P.SALWOWA: fx(Fx.WYBUCH, Vector3(q.p.x, maxf(.3, q.p.y), q.p.z), .45 if q.rodzaj == P.SALWOWA else .6)
		if koniec: pociski.erase(q)
	alarm_t -= dt; if alarm and alarm_t <= 0: alarm_t = .22; fx(Fx.PING, ja())

# ---------- zapis misji ----------
func moze_zapisac() -> bool: return kampania and martwy <= 0 and tonie <= 0 and not (samolot and samolot.st == 6) and faza in [Faza.GRA, Faza.WYBOR]
func zapis() -> Dictionary:
	bank(); var n := func(v: float) -> float: return snappedf(v, .01)
	return {"v": Profil.ZAPIS_MISJI[misja], "misja": misja, "ukonczone": pr.ukonczone, "stat": pr.stat.duplicate(true), "punkty": punkty, "uratowani": uratowani, "zycia": zycia, "okret": okret, "przywiezione": przywiezione.duplicate(), "atak": [at_st, n.call(at_t), at_grupa, at_koniec],
		"ja": {"x": n.call(x), "y": n.call(y), "z": n.call(z), "yaw": n.call(yaw), "hp": n.call(hp), "amunicja": floorf(amunicja), "lekkie": n.call(lekkie), "ciezkie": n.call(ciezkie), "paliwo": n.call(paliwo), "ludzie": ludzie, "niesie": niesie, "stoi": stoi, "lecial": lecial},
		"samolot": {"y": n.call(samolot.y), "z": n.call(samolot.z), "yaw": n.call(samolot.yaw), "v": n.call(samolot.v), "st": samolot.st, "t": n.call(samolot.t), "hp": n.call(samolot.hp), "pul": samolot.pul, "pt": n.call(samolot.pt)} if samolot else null,
		"wrogowie": wrogowie.map(func(w): return [w.k.id, n.call(w.x), n.call(w.z), n.call(w.yaw), n.call(w.hp), w.tag, w.ludzie, w.dom.x, w.dom.y, w.od, w.do_, w.up, w.lowi]),
		"ruiny": wraki.filter(func(w): return w.k.staly).map(func(w): return [w.k.id, n.call(w.x), n.call(w.z), n.call(w.yaw)]),
		"rzeczy": rzeczy.map(func(i): return [i.rodzaj, n.call(i.x), n.call(i.z)])}
func wczytaj(o: Dictionary) -> void: # przywraca misję dokładnie z chwili zapisu
	punkty = int(o.punkty); w_banku = punkty; uratowani = int(o.uratowani); zycia = int(o.zycia); okret = o.okret; przywiezione = Array(o.przywiezione); var j: Dictionary = o.ja; var at: Array = o.get("atak", [0, 0, 0, 0]); at_st = int(at[0]); at_t = at[1]; at_grupa = int(at[2]); at_koniec = int(at[3])
	if samolot and o.samolot: for k in o.samolot: samolot.set(k, o.samolot[k])
	if samolot and samolot.st > 3: samolot.pul = 3
	if samolot and samolot.st > 4: samolot.st = 7
	if samolot and samolot.st > 0 and at_cel and at_st == 0: at_st = 2 # zapis sprzed łodzi podwodnych: samolot już kołuje
	for r in o.wrogowie: if d.rodzaje.has(r[0]):
		var w := dodaj_wroga([r[0], float(r[1]), float(r[2]), r[5], int(r[6]), 0]); w.x = r[1]; w.z = r[2]; w.yaw = r[3]; w.hp = r[4]; w.dom = Vector2(r[7], r[8]); w.od = int(r[9]); w.do_ = int(r[10]); w.tx = w.x; w.tz = w.z; w.lowi = int(r[12]); w.oz = rnd(-15, 15); w.dyst = rnd(20, 27)
		if w.up < 1 and r[11] > 0: w.up = 1; w.otwarty = true; wlaz = 1; if w.k.kolos: w.y = 11; w.wirniki = clampi(ceili(w.hp / w.k.hp * 4), 1, 4)
	for w in wrogowie: if w.k.id == "f35": w.otwarty = true; w.y = 12
	if not wrogowie.any(func(w): return w.k.kolos or w.k.behemot): wlaz = 1
	for r in o.ruiny: if d.rodzaje.has(r[0]):
		var w := dodaj_wroga([r[0], float(r[1]), float(r[2]), "", 0, 0]); wrogowie.erase(w); w.yaw = r[3]; w.up = 1; w.martwy = true; w.uwolniony = r[0] == "camp"; w.t = 1e9; w.padl = -99; wraki.append(w)
	for r in o.rzeczy: upusc(r[0], r[1], r[2])
	x = j.x; y = j.y; z = j.z; yaw = j.yaw; hp = j.hp; amunicja = j.amunicja; lekkie = minf(s.lekkie, j.lekkie); ciezkie = minf(s.ciezkie, j.ciezkie); paliwo = minf(s.bak, j.paliwo); ludzie = int(j.ludzie); niesie = j.niesie; stoi = j.stoi; lecial = j.lecial; obroty = .3 if stoi else 1.0; fx(Fx.SWIATLO, Vector3.ZERO, 1, pora())
