class_name Zasady
# Zasady gry: lot, broń, wrogowie, cele. Bez grafiki, więc automat z testy/automat.gd może grać sam.

enum Fx { WYBUCH, KURZ, PLUSK, DYM, ISKRY, BLYSK, SLAD, STRZAL, RAKIETA, CZOLG, WROG, PING, DOBRZE, KLIK, NAPIS, BANER }
enum Faza { GRA, WYBOR, WYGRANA, PRZEGRANA }
enum P { POCISK, LEKKA, CIEZKA, SERIA, CZOLGOWY, PRZECIWLOTNICZA, NABRZEZNA }

class Wrog:
	var id: int; var k: Dane.Rodzaj; var tag := ""; var ludzie := 0
	var x: float; var z: float; var yaw: float; var wieza := 0.0; var hp: float; var cd: float; var v := 0.0; var trafiony := 0.0
	var tx: float; var tz: float; var stoj := 0.0; var nav := 0.0; var dom := Vector2.ZERO; var seria := 0; var od := 0; var do_ := 0; var martwy := false; var uwolniony := false; var blisko := true
class Pocisk:
	var id: int; var rodzaj: int; var p: Vector3; var v: Vector3; var t: float; var rany := 0.0; var sp := 0.0; var a := Vector3.ZERO; var z0 := 0.0; var duzy := false; var cel: Wrog; var flara: Flara
class Flara:
	var p: Vector3; var v: Vector3; var t: float
class Rzecz:
	var id: int; var rodzaj: String; var x: float; var y := 0.0; var z: float; var w := 0.0
class Cel:
	var tekst: String; var tag: String; var ile := 0
	func _init(a: String, b: String) -> void: tekst = a; tag = b

const LIMX := 120.0; const MINZ := -402.0; const MAXZ := 166.0; const KROK := 160.0
const OKRET := Vector2(4, 152); const POKLAD := 4.2; const MALO := 28.0; const WCIAGANIE := 2.4
const SILA_WROGA := 0.735; const LIMIT := 60000

var d: Dane; var s: Dane.Smiglowiec; var faza := Faza.GRA
var wrogowie: Array[Wrog] = []; var wraki: Array[Wrog] = []; var pociski: Array[Pocisk] = []; var flary: Array[Flara] = []; var rzeczy: Array[Rzecz] = []; var cele: Array[Cel] = []
var przeszkody: Array[Vector4] = []; var zdarzenia: Array = []
var punkty := 0; var zycia := 3; var uratowani := 0; var zniszczone := 0; var czas := 0.0; var okret := 100.0; var wstrzas := 0.0; var bol := 0.0
# śmigłowiec gracza
var x: float; var y: float; var z: float; var vx := 0.0; var vz := 0.0; var yaw := 0.0; var pitch := 0.0; var roll := 0.0; var obroty := 0.0
var hp := 100.0; var paliwo := 0.0; var amunicja := 0.0; var lekkie := 0.0; var ciezkie := 0.0; var martwy := 0.0; var cd_ognia := 0.0; var cd_rakiet := 0.0; var cd_flar := 0.0; var dz_yaw := 0.0; var dz_pitch := 0.0
var ludzie := 0; var strona := 1; var stoi := true; var lecial := false; var rozbity := false
var cel := Vector3.ZERO; var namiar: Wrog; var lina: Rzecz; var alarm := false
# sterowanie
var we := Vector2.ZERO; var ogien := false

var rng := RandomNumberGenerator.new(); var drogi: Array = []; var ids := 0; var combo := 0; var combo_t := 0.0; var obsluga := 0.0; var alarm_t := 0.0; var pancerz_t := 0.0; var radar := true

func _init(dane: Dane, smiglowiec: String, ziarno: int) -> void:
	d = dane; s = d.smiglowiec(smiglowiec); rng.seed = ziarno
	for i in d.wezly.size(): drogi.append([])
	for e in d.odcinki: drogi[e.x].append(e.y); drogi[e.y].append(e.x)
	przeszkody = d.przeszkody.duplicate()
	for c in [["Obroń okręt: zniszcz wyrzutnie", "shore"], ["Zniszcz stacje radarowe", "radar"], ["Spal zbiorniki paliwa", "depot"], ["Zburz więzienie", "prison"], ["Zniszcz generatory", "gen"], ["Zniszcz ciężki czołg", "boss"]]: cele.append(Cel.new(c[0], c[1]))
	gotow()
	for w in d.wrogowie: dodaj_wroga(w)
	for c in cele: c.ile = zostalo(c)
	var l := Cel.new("Dowieź ludzi na okręt", ""); l.ile = 4; cele.append(l)
	for i in d.skrzynki: upusc(i[0], i[1], i[2])
	baner("Desert Impact", "Broń okrętu, startuj!")

# ---------- pomocnicze ----------
func rnd(a: float, b: float) -> float: return rng.randf_range(a, b)
static func hyp(a: float, b: float) -> float: return sqrt(a * a + b * b)
static func damp(v: float, do_: float, k: float, dt: float) -> float: return do_ + (v - do_) * exp(-k * dt)
static func kat(a: float) -> float: return wrapf(a, -PI, PI)
static func brzeg(a: float) -> float: return 77 + 4 * sin(a * .06) + 2.5 * sin(a * .13 + 1)
static func mokro(a: float, b: float) -> bool: return b > brzeg(a) + 3
static func nad_okretem(a: float, b: float, m: float) -> bool: return absf(a - OKRET.x) < 29 + m and absf(b - OKRET.y) < 7.5 + m
static func przy_wiezy(a: float, b: float) -> bool: return absf(a - OKRET.x - 1) < 13 and absf(b - OKRET.y + 5.3) < 6.5
func fx(co: int, p: Vector3, k := 1.0) -> void: zdarzenia.append([co, p, k])
func baner(a: String, b := "") -> void: zdarzenia.append([Fx.BANER, Vector3.ZERO, 1.0, a, b])
func napis(p: Vector3, a: String) -> void: zdarzenia.append([Fx.NAPIS, p, 1.0, a])
func zarob(n: int) -> void: punkty = mini(LIMIT, punkty + n)
func ja() -> Vector3: return Vector3(x, y, z)

func wzgorze(a: float, b: float, g: float) -> float:
	var m := 0.0
	for h in d.wzgorza:
		if absf(b - h.y) > 24: continue
		var q := hyp(a - h.x, b - h.y) - g
		if q < h.z * 1.3: m = maxf(m, h.w * clampf((h.z * 1.3 - q) / (h.z * .4), 0, 1))
	return m
func wznies() -> float:
	var h := maxf(wzgorze(x, z, 2.6), wzgorze(x + vx * .75, z + vz * .75, 2.6)); return maxf(h * .55, h - 5.4)

func zostalo(c: Cel) -> int:
	if c.tag == "": return maxi(0, c.ile - uratowani)
	var n := 0
	for w in wrogowie: if w.tag == c.tag: n += 1
	return n
func nastepny() -> Cel:
	for c in cele: if zostalo(c) > 0: return c
	return null

# dokąd prowadzi strzałka
func kierunek() -> Vector2:
	var c := nastepny(); var dom := Vector2(d.ladowisko.x, d.ladowisko.z); var tu := Vector2(x, z); var best := 1e9; var r := dom
	if c == null or ludzie >= s.miejsca: return dom
	if c.tag != "":
		for w in wrogowie: if w.tag == c.tag:
			var q := tu.distance_to(Vector2(w.x, w.z)); if q < best: best = q; r = Vector2(w.x, w.z)
	else:
		for i in rzeczy: if i.rodzaj == "man":
			var q := tu.distance_to(Vector2(i.x, i.z)); if q < best: best = q; r = Vector2(i.x, i.z)
		if best > 1e8 and ludzie < zostalo(c):
			for w in wrogowie: if w.ludzie > 0:
				var q := tu.distance_to(Vector2(w.x, w.z)); if q < best: best = q; r = Vector2(w.x, w.z)
	return r

func braki() -> PackedStringArray:
	if stoi or martwy > 0: return []
	var l: Array[PackedStringArray] = []
	if paliwo < MALO: l.append(PackedStringArray(["Kończy się paliwo!", "Znajdź paliwo na planszy lub wróć na statek"]))
	if amunicja < 1: l.append(PackedStringArray(["Brak amunicji!", "Znajdź amunicję na planszy lub wróć na statek"]))
	elif amunicja / s.pociski < .12: l.append(PackedStringArray(["Kończy się amunicja!", "Znajdź amunicję na planszy lub wróć na statek"]))
	return PackedStringArray() if l.is_empty() else l[int(czas / 3) % l.size()]

# ---------- start ----------
func gotow() -> void:
	obsluga = 0; x = d.ladowisko.x; y = d.ladowisko.y; z = d.ladowisko.z; obroty = .3; stoi = true; vx = 0; vz = 0; hp = 100; amunicja = s.pociski; lekkie = s.lekkie; ciezkie = s.ciezkie; paliwo = s.bak
	lecial = false; ludzie = 0; cd_ognia = 0; cd_rakiet = 0; cd_flar = 0; martwy = 0; pitch = 0; roll = 0; yaw = PI * .75; rozbity = false; namiar = null; bol = 0; wstrzas = 0

func dodaj_wroga(o: Array) -> void:
	var k: Dane.Rodzaj = d.rodzaje[o[0]]; var w := Wrog.new(); ids += 1
	w.id = ids; w.k = k; w.hp = k.hp; w.tag = "boss" if k.id == "boss" else o[3]; w.ludzie = o[4]; w.yaw = rnd(0, TAU); w.cd = rnd(1.5, maxf(1.6, k.przerwa)); w.x = o[1]; w.z = o[2]
	if k.droga:
		for proba in 40:
			var e := d.odcinki[rng.randi() % d.odcinki.size()]; var a := d.wezly[e.x]; var b := d.wezly[e.y]; var q := a.lerp(b, rnd(.1, .9)); w.x = q.x; w.z = q.y; w.od = e.x; w.do_ = e.y; w.yaw = atan2(b.x - a.x, b.y - a.y)
			var ok := absf(w.z + o[5] * KROK) <= KROK / 2 # trzy odcinki planszy po 160 m
			for i in wrogowie: if hyp(i.x - w.x, i.z - w.z) < 6: ok = false
			if ok: break
	elif k.staly: w.yaw = k.yaw; przeszkody.append(Vector4(w.x, w.z, k.r + 1, 0))
	w.tx = w.x; w.tz = w.z; w.dom = Vector2(w.x, w.z); wrogowie.append(w)

func upusc(rodzaj: String, a: float, b: float) -> void:
	for o in przeszkody: if o.w > 0:
		var q := Vector2(a - o.x, b - o.y); var l := q.length()
		if l < 8.5: q = q / l if l > .01 else Vector2.RIGHT; a = o.x + q.x * 8.5; b = o.y + q.y * 8.5
	var i := Rzecz.new(); ids += 1; i.id = ids; i.rodzaj = rodzaj; i.x = a; i.z = b; rzeczy.append(i)

# ---------- broń gracza ----------
func celuj() -> void:
	var best: Wrog = null; var bs := 1e9
	for w in wrogowie: if w.blisko:
		var q := hyp(w.x - x, w.z - z); if q > 34: continue
		var o := q + absf(kat(atan2(w.x - x, w.z - z) - yaw)) * 7 + (0.0 if w.k.zasieg > 0 else 6.0) - (4.0 if w == namiar else 0.0)
		if o < bs: bs = o; best = w
	namiar = best
	if best: # z wyprzedzeniem
		var t := sqrt((best.x - x) ** 2 + y * y + (best.z - z) ** 2) / 75; cel = Vector3(best.x + sin(best.yaw) * best.v * t, 1, best.z + cos(best.yaw) * best.v * t)
	else: cel = Vector3(x + sin(yaw) * 16, .5, z + cos(yaw) * 16)

func w_swiecie(o: Vector3) -> Vector3: var a := sin(yaw); var c := cos(yaw); return Vector3(x + c * o.x + a * o.z, y + o.y, z - a * o.x + c * o.z)
func nowy(rodzaj: int, p: Vector3, v: Vector3, t: float) -> Pocisk: var q := Pocisk.new(); ids += 1; q.id = ids; q.rodzaj = rodzaj; q.p = p; q.v = v; q.t = t; pociski.append(q); return q

func strzel() -> void:
	if amunicja < 1: cd_ognia = .4; fx(Fx.KLIK, ja()); return
	amunicja -= 1; if amunicja < 1: baner("Brak amunicji")
	var o := s.osie[2]; if o == Vector3.ZERO: strona = -strona; o = Vector3(strona * 1.15, -.45, 1.5) # karabiny po bokach
	var p := w_swiecie(o); var q := cel - p; var l := q.length(); q.x += rnd(-.018, .018) * l; q.z += rnd(-.018, .018) * l; q = q.normalized(); p += q * 1.3
	nowy(P.POCISK, p, q * 75, 1.2).duzy = s.dzialko; fx(Fx.BLYSK, p, .6 if s.dzialko else .3); fx(Fx.STRZAL, p, 1.0 if s.dzialko else 0.0)
func lekka() -> void:
	if faza != Faza.GRA or martwy > 0 or lekkie < 1 or cd_rakiet > 0: return
	lekkie -= 1; cd_rakiet = .16; strona = -strona; var p := w_swiecie(Vector3(strona * 1.55, -.3, 0)); nowy(P.LEKKA, p, (Vector3(cel.x + rnd(-.5, .5), 1, cel.z + rnd(-.5, .5)) - p).normalized() * 52, 1.6); fx(Fx.RAKIETA, p)
func ciezka() -> void:
	if faza != Faza.GRA or martwy > 0 or ciezkie < 1 or cd_rakiet > 0: return
	ciezkie -= 1; cd_rakiet = .22; strona = -strona; var p := w_swiecie(Vector3(strona * (2.45 if s.id == "ah64" else 2.07 if s.id == "cobra" else 1.5), -.4, 0)); var q := nowy(P.CIEZKA, p, Vector3(sin(yaw) * 16, -1, cos(yaw) * 16), 4); q.sp = 18; q.cel = namiar; q.a = cel; fx(Fx.RAKIETA, p, 1.4)
func odpal_flary() -> void:
	if faza != Faza.GRA or martwy > 0 or cd_flar > 0: return
	cd_flar = 7; var nowe: Array[Flara] = []
	for i in 8: var a := i / 8.0 * TAU; var f := Flara.new(); f.p = Vector3(x, y - .5, z); f.v = Vector3(cos(a) * 9 + vx * .4, 3, sin(a) * 9 + vz * .4); f.t = 2.2; nowe.append(f)
	flary.append_array(nowe); fx(Fx.PING, ja(), 2)
	for q in pociski: if q.rodzaj == P.PRZECIWLOTNICZA: q.flara = nowe[rng.randi() % 8]

# ---------- obrażenia ----------
func zran(w: Wrog, n: float) -> void:
	if w.martwy: return
	if s.slaby and w.k.id == "boss":
		if czas > pancerz_t: pancerz_t = czas + 1.5; napis(Vector3(w.x, 3, w.z), "Za gruby pancerz")
		return
	w.hp -= n; w.trafiony = .08; if w.hp > 0: return
	w.martwy = true; wrogowie.erase(w); wraki.append(w); if namiar == w: namiar = null
	combo = mini(combo + 1, 2) if combo_t > 0 else 1; combo_t = 4; var id := w.k.id
	var ile := roundi(w.k.punkty * (1 if id == "camp" else combo) * [.8, 1.05, 1.3][clampi(roundi(-w.z / KROK), 0, 2)] / 10) * 10; zarob(ile); zniszczone += 1; napis(Vector3(w.x, 3, w.z), "+%d" % ile)
	if id == "camp":
		w.uwolniony = true; fx(Fx.WYBUCH, Vector3(w.x + 3.2, 2.6, w.z - .7), .7); baner("Jeńcy wolni", "Zawieź ich na okręt"); fx(Fx.DOBRZE, ja())
		for i in w.ludzie: upusc("man", w.x + 4 + i % 2 * 3.4, w.z + 4 + (i >> 1) * 3.4)
		return
	var duzy := id == "tanker" or id == "boss" or w.k.staly and id != "aa" and id != "flak"
	fx(Fx.WYBUCH, Vector3(w.x, 1.2, w.z), 2.1 if duzy else 1.3); fx(Fx.SLAD, Vector3(w.x, 0, w.z), 4.0 if duzy else 2.6); if w.k.staly and duzy: fx(Fx.WYBUCH, Vector3(w.x + 1.5, 2, w.z - 1), 1.3)
	wstrzas = maxf(wstrzas, .6 if duzy else .3)
	for c in cele: if c.tag != "" and c.tag == w.tag and zostalo(c) == 0:
		zarob(500); baner("Cel wykonany", c.tekst); fx(Fx.DOBRZE, ja()); if nastepny() == null: baner("Wszystkie cele wykonane", "Wracaj na okręt")
	for i in w.ludzie: upusc("man", w.x + (2 if i % 2 else -2), w.z + 5 + (i >> 1) * 3.2)
	if id == "tanker" or w.k.wybucha: podmuch(w.x, w.z, 7, 20)
	if mokro(w.x, w.z): return
	if id == "truck":
		upusc(["fuel", "ammo", "armor"][rng.randi() % 3], w.x + 2.6, w.z + 2.6); if rng.randf() < .15: upusc("ammo", w.x - 2.6, w.z + 2.6)
	if id == "tanker": upusc("fuel", w.x + 2.8, w.z + 2.8)

func podmuch(a: float, b: float, r: float, n: float) -> void:
	for w in wrogowie.duplicate():
		if absf(w.x - a) > 14 or absf(w.z - b) > 14: continue
		var q: float = hyp(w.x - a, w.z - b) - w.k.r; if q < r: zran(w, n * (1 - maxf(0, q) / r * .6))

func ran(n: float) -> void:
	if martwy > 0 or faza != Faza.GRA: return
	n *= SILA_WROGA * s.rany; hp -= n; bol = minf(1, .35 + n / 30); wstrzas = maxf(wstrzas, minf(.8, n / 28)); if hp > 0: return
	hp = 0; martwy = .01; fx(Fx.WYBUCH, ja()); baner("Trafiony!")

# ---------- krok gry ----------
func krok(dt: float) -> void:
	czas += dt; combo_t -= dt; bol = maxf(0, bol - dt * 1.8); wstrzas = maxf(0, wstrzas - dt * 2.4); if faza != Faza.GRA: return
	lec(dt); if faza != Faza.GRA: return
	radar = false
	for w in wrogowie: w.blisko = absf(w.x - x) + absf(w.z - z) < 115; if w.k.id == "radar": radar = true
	wciagaj(dt)
	for w in wrogowie.duplicate(): if not w.martwy: jedz(w, dt)
	for i in range(flary.size() - 1, -1, -1): var f := flary[i]; f.t -= dt; f.v.y -= 6 * dt; f.p += f.v * dt; f.p.y = maxf(.2, f.p.y); if f.t <= 0: flary.remove_at(i)
	lot_pociskow(dt)
	if okret <= 0 and faza == Faza.GRA: faza = Faza.PRZEGRANA

func lec(dt: float) -> void:
	var i := we.limit_length(1); if martwy > 0: i = Vector2.ZERO
	var dno := POKLAD + 1.1 if nad_okretem(x, z, 1) else 1.1; var sila := 0.0 if obroty < .9 else clampf(.12 + (y - dno) / 2.6, 0, 1); obroty = minf(1, obroty + .5 * dt)
	var ax := (i.x - i.y) * .7071 * s.predkosc * sila; var az := (-i.x - i.y) * .7071 * s.predkosc * sila; var ox := vx; var oz := vz
	if martwy <= 0: vx = damp(vx, ax, 2.3, dt); vz = damp(vz, az, 2.3, dt)
	x += vx * dt; z += vz * dt; if absf(x) > LIMX: x = clampf(x, -LIMX, LIMX); vx = 0
	if z < MINZ or z > MAXZ: z = clampf(z, MINZ, MAXZ); vz = 0
	var pred := hyp(vx, vz)
	if martwy <= 0:
		celuj(); var chce := yaw
		if namiar and ogien: chce = atan2(namiar.x - x, namiar.z - z)
		elif hyp(ax, az) > 3: chce = atan2(ax, az)
		if stoi and y < dno + .6: chce = yaw
		yaw += clampf(kat(chce - yaw) * 5, -s.skret, s.skret) * dt
		var L := d.ladowisko; var przy := hyp(x - L.x, z - L.z) < 5; var siada := przy and i == Vector2.ZERO and not ogien and pred < 4 or obroty < .9
		if siada and przy: x = damp(x, L.x, 1.2, dt); z = damp(z, L.z, 1.2, dt)
		stoi = siada; if y > 8: lecial = true
		var wieza := przy_wiezy(x, z); var gora := 0.0 if siada else wznies(); var wy := L.y if siada else 16.0 if wieza else (11.0 if nad_okretem(x, z, 3) else 9.0) + gora
		y = damp(y, wy, 1.5 if siada else 3.4 if wieza or gora > 0 and wy > y else 1.7, dt)
		if siada and przy and y < L.y + 1.5: obsluz(dt)
		else: obsluga = 0
		if faza != Faza.GRA: return
		if not siada:
			var bylo := paliwo; paliwo -= dt * s.spalanie; if bylo >= MALO and paliwo < MALO: fx(Fx.KLIK, ja())
			if paliwo <= 0: paliwo = 0; ran(9999); baner("Brak paliwa", "Śmigłowiec spada")
		cd_rakiet -= dt; cd_ognia -= dt; cd_flar = maxf(0, cd_flar - dt); if ogien and cd_ognia <= 0: cd_ognia = s.tempo; strzel()
		dz_yaw = clampf(kat(atan2(cel.x - x, cel.z - z) - yaw), -1.6, 1.6); dz_pitch = atan2(y - cel.y, maxf(4, hyp(cel.x - x, cel.z - z))) * .8
	else:
		martwy += dt; yaw += 7 * dt; var ziemia := 1 + wzgorze(x, z, 0)
		if not rozbity:
			y -= (2 + martwy * 7) * dt; if rng.randf() < dt * 40: fx(Fx.DYM, ja())
			if y < ziemia: rozbity = true; y = ziemia; vx = 0; vz = 0; fx(Fx.WYBUCH, ja(), 2.4); if ziemia < 1.5: fx(Fx.SLAD, Vector3(x, 0, z), 4)
		if martwy > 3.2:
			zycia -= 1; if zycia <= 0: faza = Faza.PRZEGRANA; return
			var a := clampf(x, 10 - LIMX, LIMX - 10); var b := brzeg(a) - 6 if mokro(a, z) else z + 3
			for n in ludzie: upusc("man", a + n * 3 - ludzie * 1.5, b)
			pociski.clear(); gotow(); lecial = true; baner("Nowy śmigłowiec", "Pozostałe życia: %d" % zycia)
	var sn := sin(yaw); var cs := cos(yaw); var px := (vx - ox) / dt * .5 + vx; var pz := (vz - oz) / dt * .5 + vz
	pitch = damp(pitch, clampf((px * sn + pz * cs) * .018, -.38, .38), 5, dt); roll = damp(roll, clampf(-(px * cs - pz * sn) * .02, -.42, .42), 5, dt)
	if hp < 35 and martwy <= 0 and rng.randf() < dt * 14: fx(Fx.DYM, Vector3(x - sn, y + 1, z - cs), .6)
	if y < 7.8 and not nad_okretem(x, z, 1) and not rozbity and rng.randf() < dt * 26: var a := rnd(0, TAU); fx(Fx.PLUSK if mokro(x, z) else Fx.KURZ, Vector3(x + cos(a) * 3, .3, z + sin(a) * 3))

func obsluz(dt: float) -> void:
	hp = minf(100, hp + 13 * dt); ciezkie = minf(s.ciezkie, ciezkie + s.ciezkie * .22 * dt); lekkie = minf(s.lekkie, lekkie + s.lekkie * .22 * dt); paliwo = minf(s.bak, paliwo + s.bak * .22 * dt); amunicja = minf(s.pociski, amunicja + s.pociski * .22 * dt)
	if ludzie > 0: uratowani += ludzie; zarob(ludzie * 1000); napis(ja() + Vector3.UP * 2, "Uratowani: %d, +%d" % [ludzie, ludzie * 1000]); ludzie = 0; fx(Fx.DOBRZE, ja())
	var pelny := hp > 99.5 and lekkie > s.lekkie - .05 and ciezkie > s.ciezkie - .05 and paliwo > s.bak - .5 and amunicja > s.pociski - 1
	if lecial or not pelny: obsluga += dt
	else: obsluga = 0
	if not pelny or not lecial or obsluga < 1.6: return
	obsluga = 0; lecial = false; lekkie = s.lekkie; ciezkie = s.ciezkie; amunicja = s.pociski
	if nastepny() == null: zarob(1000 + zycia * 500); faza = Faza.WYGRANA; fx(Fx.DOBRZE, ja())
	else: faza = Faza.WYBOR
func wybierz(id: String) -> void:
	if faza != Faza.WYBOR: return
	if id != s.id: s = d.smiglowiec(id); var h := hp; var a := yaw; gotow(); obroty = 1; hp = h; yaw = a
	faza = Faza.GRA

func wciagaj(dt: float) -> void:
	if lina and martwy > 0: lina.x = clampf(lina.x, 6 - LIMX, LIMX - 6); if mokro(lina.x, lina.z): lina.z = brzeg(lina.x) - 6
	if lina and martwy > 0: lina.w = 0; lina = null
	if lina == null and martwy <= 0 and not stoi and hyp(vx, vz) < 8:
		var bd := 4.4
		for i in rzeczy:
			var q := hyp(i.x - x, i.z - z); if q < bd and not (i.rodzaj == "man" and ludzie >= s.miejsca): bd = q; lina = i
		if lina: fx(Fx.PING, ja())
	for i in rzeczy: if i != lina and i.y > 0: i.y = maxf(0, i.y - 14 * dt)
	if lina == null: return
	var w := lina; w.w += dt / WCIAGANIE; var f := 5 + w.w * 12; w.x = damp(w.x, x, f, dt); w.z = damp(w.z, z, f, dt); w.y = maxf(0, (y - 2.4) * minf(1, w.w) ** .8); if w.w < 1: return
	rzeczy.erase(w); lina = null; var t := ""
	match w.rodzaj:
		"fuel": paliwo = minf(s.bak, paliwo + 35); t = "Paliwo"
		"ammo": amunicja = minf(s.pociski, amunicja + roundf(s.pociski * .45)); lekkie = minf(s.lekkie, lekkie + ceilf(s.lekkie / 2.0)); ciezkie = minf(s.ciezkie, ciezkie + ceilf(s.ciezkie / 2.0)); t = "Amunicja"
		"armor": hp = minf(100, hp + 35); t = "Pancerz"
		"man": ludzie += 1; t = "Na pokładzie %d/%d" % [ludzie, s.miejsca]
	napis(ja() + Vector3.UP * 2, t); fx(Fx.DOBRZE, ja())

# ---------- wróg ----------
func jedz(w: Wrog, dt: float) -> void:
	var k := w.k; if w.trafiony > 0: w.trafiony -= dt
	if k.id == "shore":
		w.cd -= dt; if w.cd > 0: return
		w.cd = rnd(7, 10); var q := nowy(P.NABRZEZNA, Vector3(w.x, 3.4, w.z), Vector3(rnd(-2, 2), 12, 9), 14); q.rany = 1.0 if rng.randf() < .55 else 0.0; q.a.x = OKRET.x + rnd(-20, 20); q.z0 = w.z; fx(Fx.DYM, Vector3(w.x, 1.5, w.z - 2.5), 1.4); fx(Fx.RAKIETA, Vector3(w.x, 2, w.z), .6); return
	if k.kreci: w.wieza += dt * 1.3
	if not k.staly:
		if k.droga:
			var n := d.wezly[w.do_]; var p := d.wezly[w.od]; var l := maxf(.01, n.distance_to(p)); w.tx = n.x - (n.y - p.y) / l * 1.1; w.tz = n.y + (n.x - p.x) / l * 1.1
			if hyp(w.x - n.x, w.z - n.y) < 3.2:
				var o: Array = drogi[w.do_].filter(func(i): return i != w.od); var nx: int = o[rng.randi() % o.size()] if o.size() else w.od; w.od = w.do_; w.do_ = nx
		elif w.stoj > 0: w.stoj -= dt
		else:
			w.nav -= dt; if hyp(w.x - w.tx, w.z - w.tz) < 3 or w.nav < 0: w.nav = 12; w.stoj = rnd(.5, 3); var a := rnd(0, TAU); w.tx = clampf(w.dom.x + cos(a) * 9, 6 - LIMX, LIMX - 6); w.tz = clampf(w.dom.y + sin(a) * 9, MINZ + 4, 68)
		var da := kat(atan2(w.tx - w.x, w.tz - w.z) - w.yaw); w.v = damp(w.v, 0.0 if w.stoj > 0 else k.predkosc * maxf(.25, cos(da)), 2.5, dt); if w.stoj <= 0: w.yaw += clampf(da, -1, 1) * (3.4 if k.droga else 1.5) * dt
		w.x += sin(w.yaw) * w.v * dt; w.z += cos(w.yaw) * w.v * dt
		if w.blisko: # omijanie liczymy tylko dla tych, których widać
			if not k.droga:
				for o in przeszkody:
					var ex := w.x - o.x; var ez := w.z - o.y; var q := o.z + 1.5; if absf(ex) > q or absf(ez) > q: continue
					var l := hyp(ex, ez); if l < q and l > .01: w.x += ex / l * (q - l); w.z += ez / l * (q - l)
			for o in wrogowie:
				if o == w or not o.blisko: continue
				var ex := w.x - o.x; var ez := w.z - o.z; var q := k.r + o.k.r + .3; if absf(ex) > q or absf(ez) > q: continue
				var l := hyp(ex, ez); if l < q and l > .01: w.x += ex / l * (q - l) * dt * 3; w.z += ez / l * (q - l) * dt * 3
			if w.v > 2 and rng.randf() < dt * w.v * .5: fx(Fx.KURZ, Vector3(w.x - sin(w.yaw) * 2.2, .3, w.z - cos(w.yaw) * 2.2), .7)
	if k.zasieg <= 0 or not w.blisko: return
	var dx := x - w.x; var dz := z - w.z; var dd := hyp(dx, dz); var ta := kat(atan2(dx, dz) - w.yaw - w.wieza); var zas := k.zasieg * (1.15 if radar else .95)
	if dd < zas + 8: w.wieza += clampf(ta * 4, -2.4, 2.4) * dt
	if martwy > 0 or stoi and nad_okretem(x, z, 0) or dd > zas: return
	w.cd -= dt / .95 * (1.25 if radar else 1.0) * (1 + clampf(-w.z / KROK, 0, 3) * .05); if w.cd > 0 or absf(ta) > .25: return
	match k.ogien:
		"mg": strzal_wroga(w, P.SERIA, 27, 3, 2); w.seria = (w.seria + 1) % 4; w.cd = .13 if w.seria > 0 else maxf(.8, k.przerwa); fx(Fx.WROG, Vector3(w.x, 2, w.z))
		"shell": strzal_wroga(w, P.CZOLGOWY, 36, 13, 1.2); w.cd = k.przerwa; fx(Fx.CZOLG, Vector3(w.x, 2, w.z)); fx(Fx.DYM, Vector3(w.x + sin(w.yaw + w.wieza) * 3.5, 2.2, w.z + cos(w.yaw + w.wieza) * 3.5), .7)
		_: strzal_wroga(w, P.PRZECIWLOTNICZA, 12, 22, 0); w.cd = maxf(3.5, k.przerwa); fx(Fx.RAKIETA, Vector3(w.x, 2, w.z))

func strzal_wroga(w: Wrog, rodzaj: int, sp: float, rany: float, jit: float) -> void:
	var p := Vector3(w.x, 2.2, w.z); var t := ja().distance_to(p) / sp * .95; var q := (Vector3(x - w.x + vx * t + rnd(-jit, jit), y - 2.2, z - w.z + vz * t + rnd(-jit, jit))).normalized()
	var o := nowy(rodzaj, p + q * Vector3(2.4, 1.5, 2.4), q * sp, 6.5 if rodzaj == P.PRZECIWLOTNICZA else 3.0); o.rany = rany; o.sp = 15

static func steruj(q: Pocisk, a: Vector3, rate: float, sp: float, dt: float) -> void: q.v = q.v.normalized().lerp((a - q.p).normalized(), 1 - exp(-rate * dt)).normalized() * sp

func lot_pociskow(dt: float) -> void:
	alarm = false; var blisko: Array[Wrog] = []
	for w in wrogowie: if w.blisko: blisko.append(w)
	for i in range(pociski.size() - 1, -1, -1):
		if i >= pociski.size(): continue
		var q := pociski[i]; q.t -= dt; var koniec := q.t < 0
		match q.rodzaj:
			P.CIEZKA:
				q.sp = minf(46, q.sp + 42 * dt); if q.cel and not q.cel.martwy: q.a = Vector3(q.cel.x, .8, q.cel.z)
				steruj(q, Vector3(q.a.x, .8, q.a.z), 5, q.sp, dt)
			P.PRZECIWLOTNICZA:
				if q.flara:
					if q.flara.t > 0: steruj(q, q.flara.p, 1.9, q.sp, dt); if q.p.distance_to(q.flara.p) < 1.5: koniec = true
				else: steruj(q, ja(), 1.9, q.sp, dt); if martwy <= 0: alarm = true
			P.NABRZEZNA:
				steruj(q, Vector3(q.a.x, 15 if (q.p.z - q.z0) / (OKRET.y - q.z0) < .55 else 3, OKRET.y - 6), 1.7, 17, dt)
				if q.rany > 0 and q.p.z > OKRET.y - 26: fx(Fx.WYBUCH, q.p, .7); pociski.remove_at(i); continue # zestrzelona przez działka okrętu
				if q.p.z > OKRET.y - 8 and q.p.y < 8:
					fx(Fx.WYBUCH, q.p, 1.5); if okret >= 40 and okret < 46: baner("Okręt płonie", "Zniszcz wyrzutnie na plaży")
					okret = maxf(0, okret - 6); pociski.remove_at(i); continue
		q.p += q.v * dt
		if q.rodzaj <= P.CIEZKA:
			if q.p.y < 2.4:
				for w in blisko: if not w.martwy:
					var r := w.k.r + .25; var ex := w.x - q.p.x; var ez := w.z - q.p.z
					if ex * ex + ez * ez < r * r:
						koniec = true; if q.rodzaj == P.POCISK: zran(w, s.sila * (1.3 if w.k.staly and w.k.id != "aa" and w.k.id != "flak" and w.k.id != "shore" else 1.0)); fx(Fx.ISKRY, q.p, 1.0 if q.duzy else .6)
						break
				if q.p.y < .15: koniec = true; if q.rodzaj == P.POCISK: fx(Fx.PLUSK if mokro(q.p.x, q.p.z) else Fx.KURZ, Vector3(q.p.x, .2, q.p.z), .5)
			if koniec and q.duzy: podmuch(q.p.x, q.p.z, 1.5, .632)
			if koniec and q.rodzaj != P.POCISK: var l := q.rodzaj == P.LEKKA; fx(Fx.WYBUCH, Vector3(q.p.x, maxf(.5, q.p.y), q.p.z), .5 if l else 1.0); fx(Fx.SLAD, Vector3(q.p.x, 0, q.p.z), 1.2 if l else 1.9); podmuch(q.p.x, q.p.z, 2.6 if l else 3.6, 7 if l else 22)
		elif q.rodzaj != P.NABRZEZNA:
			if martwy <= 0 and q.p.distance_to(ja()) < (1.5 if q.rodzaj == P.SERIA else 1.9): koniec = true; fx(Fx.ISKRY, q.p, .7 if q.rodzaj == P.SERIA else 2.0); ran(q.rany)
			elif q.p.y < 0: koniec = true
			if koniec and q.rodzaj == P.PRZECIWLOTNICZA: fx(Fx.WYBUCH, Vector3(q.p.x, maxf(.3, q.p.y), q.p.z), .6)
		if koniec: pociski.erase(q)
	alarm_t -= dt; if alarm and alarm_t <= 0: alarm_t = .22; fx(Fx.PING, ja())
