class_name Dane
# Śmigłowce, rodzaje wrogów i plansza z pliku dane/plansza.txt

class Smiglowiec:
	var id: String; var nazwa: String
	var bak: float; var predkosc: float; var skret: float; var spalanie: float; var rany: float
	var pociski: int; var lekkie: int; var ciezkie: int; var miejsca: int
	var tempo: float; var sila: float; var dzialko: bool; var slaby: bool; var ton: float
	var osie: Array[Vector3] = [] # wirnik, śmigło ogonowe, działko

class Rodzaj:
	var id: String; var nazwa: String; var ogien: String
	var staly: bool; var droga: bool; var wybucha: bool; var kreci: bool
	var hp: float; var predkosc: float; var r: float; var zasieg: float; var przerwa: float; var skala: float; var yaw: float
	var punkty: int; var wieza: Vector3

var smiglowce: Array[Smiglowiec] = []
var rodzaje := {}
var wrogowie: Array = []; var skrzynki: Array = []
var wezly: Array[Vector2] = []; var odcinki: Array[Vector2i] = []
var przeszkody: Array[Vector4] = [] # x, z, promień, czy budynek
var wzgorza: Array[Vector4] = []
var ladowisko := Vector3.ZERO

func _init() -> void:
	for l in FileAccess.get_file_as_string("res://dane/plansza.txt").split("\n"):
		var p := l.strip_edges().split(" ")
		match p[0]:
			"craft":
				var s := Smiglowiec.new()
				s.id = p[1]; s.nazwa = p[2].replace("_", " "); s.bak = float(p[3]); s.predkosc = float(p[4]); s.skret = float(p[5]); s.spalanie = float(p[6]); s.rany = float(p[7])
				s.pociski = int(p[8]); s.lekkie = int(p[9]); s.ciezkie = int(p[10]); s.miejsca = int(p[11]); s.tempo = float(p[12]); s.sila = float(p[13]); s.dzialko = p[14] == "1"; s.slaby = p[15] == "1"; s.ton = float(p[16])
				for i in 3: s.osie.append(Vector3(float(p[17 + i * 3]), float(p[18 + i * 3]), float(p[19 + i * 3])))
				smiglowce.append(s)
			"kind":
				var k := Rodzaj.new()
				k.id = p[1]; k.nazwa = p[2].replace("_", " "); k.staly = p[3] == "1"; k.droga = p[4] == "1"; k.hp = float(p[5]); k.predkosc = float(p[6]); k.r = float(p[7]); k.punkty = int(p[8]); k.zasieg = float(p[9]); k.przerwa = float(p[10])
				k.ogien = p[11]; k.wybucha = p[12] == "1"; k.kreci = p[13] == "1"; k.skala = float(p[14]); k.wieza = Vector3(float(p[15]), float(p[16]), float(p[17])); k.yaw = float(p[18])
				rodzaje[k.id] = k
			"foe": wrogowie.append([p[1], float(p[2]), float(p[3]), "" if p[4] == "-" else p[4], int(p[5]), int(p[6])])
			"item": skrzynki.append([p[1], float(p[2]), float(p[3])])
			"node": wezly.append(Vector2(float(p[1]), float(p[2])))
			"edge": odcinki.append(Vector2i(int(p[1]), int(p[2])))
			"obst": przeszkody.append(Vector4(float(p[1]), float(p[2]), float(p[3]), float(p[4])))
			"hill": wzgorza.append(Vector4(float(p[1]), float(p[2]), float(p[3]), float(p[4])))
			"pad": ladowisko = Vector3(float(p[1]), float(p[2]), float(p[3]))

func smiglowiec(id: String) -> Smiglowiec:
	for s in smiglowce: if s.id == id: return s
	return smiglowce[1]
