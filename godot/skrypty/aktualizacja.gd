class_name Aktualizacja
extends Node
# Sprawdza wydanie heli-attack-2 na GitHubie, pobiera paczkę z grą i przygotowuje ją do następnego uruchomienia
const ADRES := "https://github.com/Sajmon12235/3d-heli/releases/download/heli-attack-2/"; const START := preload("res://skrypty/start.gd")
var stan := "nic"; var dane := {}; var blad := ""; var kod := 1; var nazwa := "1.0"; var powloka := 1; var kiedy := -1e9; var http: HTTPRequest; var adres := ADRES
func _ready() -> void:
	if OS.get_name() == "Linux": for x in OS.get_cmdline_user_args(): if x.begins_with("--adres="): adres = x.substr(8) # tylko do testów na komputerze
	var w := FileAccess.get_file_as_string("res://dane/wersja.txt").strip_edges().split(" "); kod = int(w[0]); nazwa = w[1]; powloka = int(w[2]); http = HTTPRequest.new(); http.timeout = 120; http.use_threads = true; add_child(http)
	if OS.has_feature("sklep"): return # Google zabrania grom ze Sklepu Play aktualizować się samodzielnie
	var t := Timer.new(); t.wait_time = 60; t.autostart = true; t.timeout.connect(func(): sprawdz(180)); add_child(t)
	get_tree().create_timer(5).timeout.connect(func(): var s := START.czytaj_stan(); if s.get("stan") == "proba": s.stan = "dobra"; START.zapisz_stan(s)) # gra działa, aktualizacja zostaje
func jest() -> bool: return stan == "nowa" or stan == "powloka"
func postep() -> int: var c := http.get_body_size(); return clampi(int(http.get_downloaded_bytes() * 100.0 / c), 0, 100) if c > 0 else 0
func pobierz(plik: String, do_pliku := "") -> Array:
	for i in 3:
		http.download_file = do_pliku; if http.request(adres + plik, ["Cache-Control: no-cache"]) == OK:
			var r: Array = await http.request_completed; if r[0] == HTTPRequest.RESULT_SUCCESS and r[1] == 200: return r
		await get_tree().create_timer(1 + i).timeout
	return []
func sprawdz(odstep: float) -> void:
	if OS.has_feature("sklep"): return
	var t := Time.get_ticks_msec() / 1000.0; if stan in ["sprawdzam", "pobieram", "gotowa"] or t - kiedy < odstep: return
	kiedy = t; var bylo := stan; stan = "sprawdzam"; var r := await pobierz("wersja.json"); var j = JSON.parse_string(r[3].get_string_from_utf8()) if r.size() else null
	if not j is Dictionary: stan = bylo if bylo in ["nowa", "powloka"] else "blad"; blad = "Nie udało się połączyć. Sprawdź internet i spróbuj ponownie."; return
	dane = j; stan = "aktualna" if int(j.kod) <= kod else "powloka" if int(j.powloka) > powloka else "nowa"
func instaluj() -> void:
	if stan == "powloka": OS.shell_open(adres + "heli-attack-2.apk"); return
	if stan != "nowa": return
	stan = "pobieram"; blad = ""; var r := await pobierz("gra.pck", "user://gra.tmp")
	if r.is_empty() or FileAccess.get_sha256("user://gra.tmp") != dane.suma: stan = "nowa"; blad = "Nie udało się pobrać aktualizacji. Naciśnij OK, aby spróbować ponownie."; return
	var k := DirAccess.open("user://"); k.remove("gra.pck"); k.rename("gra.tmp", "gra.pck"); START.zapisz_stan({"kod": int(dane.kod), "stan": "nowa", "suma": dane.suma}); stan = "gotowa"
static func numer(v: String) -> int:
	var n := 0
	for p in v.split("."): n = n * 1000 + int(p)
	return n
func zmiany() -> String: # opis to linie „1.1: tekst”; pokazuje tylko wersje nowsze od tej w telefonie
	var l := Array(str(dane.get("opis" if TranslationServer.get_locale() == "pl" else "opis_en", "")).split("\n")).filter(func(x): return x.contains(": ") and numer(x.get_slice(": ", 0)) > numer(nazwa)); var t := ""
	for x in l: t += ("[b]" + tr("Wersja %s") % x.get_slice(": ", 0) + "[/b]\n" if l.size() > 1 else "") + "[ul]%s[/ul]\n" % x.substr(x.find(": ") + 2).replace(". ", ".\n")
	return t if t else tr("Poprawki i ulepszenia.") + "\n"
