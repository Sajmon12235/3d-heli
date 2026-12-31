extends Node
# Uruchamiany jako pierwszy: jeśli w pamięci gry jest pobrana aktualizacja, podmienia nią pliki, a dopiero potem otwiera grę.
# Nieudana aktualizacja (gra nie dotarła do lobby) jest przy następnym starcie pomijana.
const PACZKA := "user://gra.pck"; const STAN := "user://aktualizacja.json"
static func czytaj_stan() -> Dictionary: var j = JSON.parse_string(FileAccess.get_file_as_string(STAN)) if FileAccess.file_exists(STAN) else null; return j if j is Dictionary else {}
static func zapisz_stan(s: Dictionary) -> void: var f := FileAccess.open(STAN, FileAccess.WRITE); if f: f.store_string(JSON.stringify(s))
func _ready() -> void:
	var s := czytaj_stan(); var kod := int(FileAccess.get_file_as_string("res://dane/wersja.txt").get_slice(" ", 0))
	if OS.has_feature("sklep"): pass # wydanie do Sklepu Play aktualizuje tylko Sklep
	elif s.get("kod", 0) > kod and FileAccess.file_exists(PACZKA):
		if s.get("stan") == "proba": s.stan = "zla"; zapisz_stan(s) # poprzednie uruchomienie nie dotarło do lobby
		if s.get("stan") in ["nowa", "dobra"]:
			if s.stan == "nowa": s.stan = "proba"; zapisz_stan(s)
			if FileAccess.get_sha256(PACZKA) != s.get("suma", ""): s.stan = "zla"; zapisz_stan(s)
			else: ProjectSettings.load_resource_pack(PACZKA, true)
	elif s.size() and FileAccess.file_exists(PACZKA): DirAccess.remove_absolute(PACZKA); zapisz_stan({}) # aplikacja jest nowsza niż paczka
	get_tree().change_scene_to_file.call_deferred("res://gra.tscn")
