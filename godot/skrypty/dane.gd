class_name Dane
# Śmigłowce, wrogowie i cztery plansze z katalogu dane/ (przeniesione z Heli Attack 9.9)

const PANCERZ := 1.15 # wytrzymałość wrogów
class Smiglowiec:
	var id: String; var nazwa: String; var lup: String; var opis: String
	var bak: float; var predkosc: float; var skret: float; var spalanie: float; var rany: float
	var pociski: int; var lekkie: int; var ciezkie: int; var miejsca: int; var cena: int; var misja: int
	var tempo: float; var sila: float; var dzialko: bool; var slaby: bool; var ton: float
	var osie: Array[Vector3] = [] # wirnik, śmigło ogonowe, działko

class Rodzaj:
	var id: String; var nazwa: String; var ogien: String
	var staly: bool; var droga: bool; var wybucha: bool; var kreci: bool; var lata: bool; var klapa: bool; var kolos: bool; var behemot: bool; var pancerny: bool; var maly: bool
	var hp: float; var predkosc: float; var r: float; var zasieg: float; var przerwa: float; var skala: float; var yaw: float; var wys: float
	var seria: int; var odstep: float; var rany: float; var v: float; var rozrzut: float
	var punkty: int; var wieza: Vector3

class Plansza:
	var nr: int; var nazwa: String; var haslo: String; var opis: String; var samolot := 0.0; var na_odcinek := 16
	var cele: Array = []; var wrogowie: Array = []; var skrzynki: Array = []
	var wezly: Array[Vector2] = []; var odcinki: Array[Vector2i] = []; var przeszkody: Array[Vector4] = []; var wzgorza: Array[Vector4] = []; var rzeki: Array = []
	var wlaz := Vector2.ZERO; var ma_wlaz := false; var drzwi: Array[Vector3] = []

var smiglowce: Array[Smiglowiec] = []; var rodzaje := {}; var rzeczy := {}; var plansze: Array[Plansza] = []; var swiatla := {}
var ladowisko := Vector3.ZERO; var radar_okretu := Vector3.ZERO; var dzialka: Array = []; var pomoc: PackedStringArray

static func f(s: String) -> float: return s.to_float()
func _init() -> void:
	for l in FileAccess.get_file_as_string("res://dane/wspolne.txt").split("\n"):
		var p := l.strip_edges().split(" ")
		match p[0]:
			"craft":
				var s := Smiglowiec.new()
				s.id = p[1]; s.nazwa = p[2].replace("_", " "); s.bak = f(p[3]); s.predkosc = f(p[4]); s.skret = f(p[5]); s.spalanie = f(p[6]); s.rany = f(p[7])
				s.pociski = int(p[8]); s.lekkie = int(p[9]); s.ciezkie = int(p[10]); s.miejsca = int(p[11]); s.tempo = f(p[12]); s.sila = f(p[13]); s.dzialko = p[14] == "1"; s.slaby = p[15] == "1"; s.ton = f(p[16])
				for i in 3: s.osie.append(Vector3(f(p[17 + i * 3]), f(p[18 + i * 3]), f(p[19 + i * 3])))
				s.cena = int(p[26]); s.misja = int(p[27]); s.lup = p[28].replace("_", " "); s.opis = p[29].replace("_", " "); smiglowce.append(s)
			"kind":
				var k := Rodzaj.new()
				k.id = p[1]; k.nazwa = p[2].replace("_", " "); k.staly = p[3] == "1"; k.droga = p[4] == "1"; k.hp = f(p[5]) * PANCERZ; k.predkosc = f(p[6]); k.r = f(p[7]); k.punkty = int(p[8]); k.zasieg = f(p[9]); k.przerwa = f(p[10])
				k.ogien = p[11]; k.wybucha = p[12] == "1"; k.kreci = p[13] == "1"; k.skala = f(p[14]); k.wieza = Vector3(f(p[15]), f(p[16]), f(p[17])); k.yaw = f(p[18])
				k.lata = p[19] == "1"; k.klapa = p[20] == "1"; k.kolos = p[21] == "1"; k.behemot = p[22] == "1"; k.wys = f(p[23]); k.seria = int(p[24]); k.odstep = f(p[25]); k.rany = f(p[26]); k.v = f(p[27]); k.rozrzut = f(p[28])
				k.pancerny = k.id in ["bunker", "boss", "fort", "mega", "titan", "f35"]; k.maly = k.id in ["aa", "flak", "shore"]; rodzaje[k.id] = k
			"item": rzeczy[p[1]] = [p[2].replace("_", " "), Color(p[3])]
			"swiatlo": swiatla[p[1]] = [Color(p[2]), f(p[3]), Color(p[4]), Color(p[5]), f(p[6])]
			"pad": ladowisko = Vector3(f(p[1]), f(p[2]), f(p[3]))
			"radar_okretu": radar_okretu = Vector3(f(p[1]), f(p[2]), f(p[3]))
			"ciws": dzialka.append([Vector3(f(p[1]), f(p[2]), f(p[3])), f(p[4]), Vector3(f(p[5]), f(p[6]), f(p[7]))])
	for i in 4: plansze.append(wczytaj(i))
	pomoc = FileAccess.get_file_as_string("res://dane/pomoc.txt").strip_edges().split("\n")

func wczytaj(nr: int) -> Plansza:
	var o := Plansza.new(); o.nr = nr; o.na_odcinek = [16, 15, 17, 14][nr]
	for l in FileAccess.get_file_as_string("res://dane/plansza%d.txt" % nr).split("\n"):
		var p := l.strip_edges().split(" ")
		match p[0]:
			"nazwa": o.nazwa = l.substr(6)
			"haslo": o.haslo = l.substr(6)
			"opis": o.opis = l.substr(5)
			"samolot": o.samolot = f(p[1])
			"cel": o.cele.append([p[1], p[2], " ".join(p.slice(3))])
			"foe": o.wrogowie.append([p[1], f(p[2]), f(p[3]), "" if p[4] == "-" else p[4], int(p[5]), int(p[6])])
			"item": o.skrzynki.append([p[1], f(p[2]), f(p[3])])
			"node": o.wezly.append(Vector2(f(p[1]), f(p[2])))
			"edge": o.odcinki.append(Vector2i(int(p[1]), int(p[2])))
			"obst": o.przeszkody.append(Vector4(f(p[1]), f(p[2]), f(p[3]), f(p[4])))
			"hill": o.wzgorza.append(Vector4(f(p[1]), f(p[2]), f(p[3]), f(p[4])))
			"rzeka": o.rzeki.append(Array(p.slice(1)).map(func(s): return Vector2(f(s.get_slice(",", 0)), f(s.get_slice(",", 1)))))
			"wlaz": o.ma_wlaz = true; o.wlaz = Vector2(f(p[1]), f(p[2])); o.drzwi = [Vector3(f(p[3]), f(p[4]), f(p[5])), Vector3(f(p[6]), f(p[7]), f(p[8]))]
	return o

func smiglowiec(id: String) -> Smiglowiec:
	for s in smiglowce: if s.id == id: return s
	return smiglowce[0]
