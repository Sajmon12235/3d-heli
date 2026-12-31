class_name Profil
# Ustawienia, punkty, odblokowane śmigłowce i trzy zapisy kampanii (user://zapis.json)
const PLIK := "user://zapis.json"; const ZAPIS_MISJI := [1, 1, 1, 1] # podnieś, gdy zmieni się układ misji i stare zapisy w toku przestaną pasować
var opcje := {"zapis": "auto", "lewy": 1, "wstrzas": 1, "wibracje": 1, "dev": 0, "grafika": "auto", "cienie": 1, "klatki": 0, "wycisz": 0, "ogolna": 8, "muzyka": 2, "strzaly": 10, "silnik": 7, "widok": 1, "jezyk": "auto"}
var stat := pusty_stat(); var ukonczone := 0; var sloty: Array = [null, null, null]; var slot := 0; var rekord := 0; var d: Dane; var trwaly := true; var sklep: Node # w wydaniu do Sklepu Play ogranicza śmigłowce do czasu zakupu

static func pusty_stat() -> Dictionary: return {"pkt": 0, "zniszczone": 0, "fala": 0, "smiglowiec": "light", "widziane": ["light"]}
func _init(dane: Dane, na_dysku := true) -> void:
	d = dane; trwaly = na_dysku; if not trwaly: return
	var j = JSON.parse_string(FileAccess.get_file_as_string(PLIK)) if FileAccess.file_exists(PLIK) else null
	if j == null and FileAccess.file_exists(PLIK + ".bak"): j = JSON.parse_string(FileAccess.get_file_as_string(PLIK + ".bak"))
	if j is Dictionary:
		for k in opcje: if j.get("opcje", {}).has(k): opcje[k] = j.opcje[k] if opcje[k] is String else int(j.opcje[k])
		if j.get("sloty") is Array and j.sloty.size() == 3: sloty = j.sloty
		slot = clampi(int(j.get("slot", 0)), 0, 2); rekord = int(j.get("rekord", 0)); if sloty[slot]: uzyj(sloty[slot])
func zapisz() -> bool:
	if not trwaly: return true
	if sloty[slot] == null and (stat.pkt > 0 or stat.zniszczone > 0): sloty[slot] = {"bieg": null}
	if sloty[slot]: sloty[slot].stat = stat.duplicate(true); sloty[slot].ukonczone = ukonczone; sloty[slot].czas = Time.get_unix_time_from_system()
	# najpierw kopia, potem podmiana, żeby przerwany zapis nie skasował postępów
	var f := FileAccess.open(PLIK + ".tmp", FileAccess.WRITE); if f == null: return false
	f.store_string(JSON.stringify({"opcje": opcje, "sloty": sloty, "slot": slot, "rekord": rekord})); f.close()
	var k := DirAccess.open("user://"); if k.file_exists("zapis.json"): k.rename("zapis.json", "zapis.json.bak")
	return k.rename("zapis.json.tmp", "zapis.json") == OK
func uzyj(p: Dictionary) -> void:
	stat = pusty_stat(); for k in stat: if p.get("stat", {}).has(k): stat[k] = p.stat[k]
	stat.pkt = int(stat.pkt); stat.zniszczone = int(stat.zniszczone); stat.fala = int(stat.fala); stat.widziane = Array(stat.widziane).duplicate(); ukonczone = int(p.get("ukonczone", 0)); bez_dev()

func brama(s: Dane.Smiglowiec) -> bool: return s.misja <= ukonczone # łup z bossa dowieziony na okręt
func platny(s: Dane.Smiglowiec) -> bool: return sklep != null and not sklep.maszyna(d.smiglowce.find(s))
func zdobyte() -> Array: return d.smiglowce.filter(func(s): return not platny(s) and brama(s) and (stat.pkt >= s.cena or s.id in stat.widziane)).map(func(s): return s.id)
func dostepne() -> Array: return d.smiglowce.map(func(s): return s.id) if opcje.dev else zdobyte()
func bez_dev() -> void: # bez trybu dewelopera latasz tylko zdobytą maszyną
	if opcje.dev: return
	var l := zdobyte(); if not (stat.smiglowiec in l and stat.smiglowiec in stat.widziane): var m := l.filter(func(k): return k in stat.widziane); stat.smiglowiec = m[-1] if m.size() else "light"
func ostatnia() -> int: return 3 if opcje.dev else mini(ukonczone, 3)
func bieg(i: int) -> Variant: # zapis trwającej misji, jeśli pasuje do tej wersji
	var q = sloty[i]; if q == null or not q.get("bieg") is Dictionary: return null
	var m := int(q.bieg.misja); return q.bieg if m >= 0 and m < 4 and int(q.bieg.v) == ZAPIS_MISJI[m] and (opcje.dev or m <= int(q.bieg.ukonczone)) else null
func nowa(i: int) -> void: slot = i; stat = pusty_stat(); ukonczone = 0; sloty[i] = {"bieg": null}; zapisz()
static func nf(n: int) -> String:
	var s := str(n); var r := ""; while s.length() > 3: r = "\u00a0" + s.right(3) + r; s = s.left(-3)
	return s + r
