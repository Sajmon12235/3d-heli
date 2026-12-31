extends RefCounted
# Języki gry. Kluczem jest polski tekst, tłumaczenia leżą w dane/jezyk_<kod>.txt (JSON). Bez class_name, żeby działało też jako aktualizacja starszej aplikacji.
const LISTA := {"pl": "Polski", "en": "English", "de": "Deutsch", "fr": "Français", "es": "Español", "ru": "Русский", "zh": "中文"}
static func wykryj() -> String: var l := OS.get_locale_language(); return l if LISTA.has(l) else "en" # język telefonu; nieznany to angielski
static func ustaw(wybor: String) -> void:
	var k := wybor if LISTA.has(wybor) else wykryj(); TranslationServer.clear()
	if k != "pl":
		var t := Translation.new(); t.locale = k; var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dane/jezyk_%s.txt" % k))
		for n in d: t.add_message(n, lamanie(d[n]) if k == "zh" else d[n])
		TranslationServer.add_translation(t)
	TranslationServer.set_locale(k)
static func lamanie(t: String) -> String: # chiński nie ma spacji: niewidoczny odstęp pokazuje, gdzie wolno przenieść wiersz
	var r := ""; var h := func(c: int) -> bool: return c >= 0x4e00 and c <= 0x9fff
	for i in t.length():
		if i > 0: var a := t.unicode_at(i - 1); var b := t.unicode_at(i); if h.call(b) and (h.call(a) or t[i - 1] in "，。：；！？、）”") or h.call(a) and t[i] in "（“": r += "\u200b"
		r += t[i]
	return r
