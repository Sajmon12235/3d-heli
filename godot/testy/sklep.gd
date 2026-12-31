extends SceneTree
# Sprawdza zakup pełnej wersji z udawanym Sklepem Play: godot --headless --path godot -s testy/sklep.gd
class Udawany extends RefCounted:
	signal connected; signal disconnected; signal connect_error(k: int, t: String); signal query_product_details_response(r: Dictionary); signal query_purchases_response(r: Dictionary); signal on_purchase_updated(r: Dictionary); signal consume_purchase_response(r: Dictionary); signal acknowledge_purchase_response(r: Dictionary)
	var siec := true; var gotowy := false; var konto: Array = []; var potwierdzone: Array = []; var kod := 0; var platnosc := 1; var produkt := true
	func initPlugin() -> void: pass
	func isReady() -> bool: return gotowy
	func startConnection() -> void: gotowy = siec; if siec: connected.emit()
	else: connect_error.emit(2, "brak sieci")
	func queryProductDetails(_l: PackedStringArray, _t: String) -> void: query_product_details_response.emit({"response_code": 0, "product_details": [{"product_id": "pelna_wersja", "one_time_purchase_offer_details_list": [{"formatted_price": "19,99 zł"}]}] if produkt else []})
	func queryPurchases(_t: String, _s: bool) -> void: query_purchases_response.emit({"response_code": 0, "purchases": konto.duplicate(true)})
	func purchase(id: String, _a: String, _b: String, _c: bool) -> Dictionary:
		if kod: on_purchase_updated.emit({"response_code": kod})
		else: konto = [{"product_ids": PackedStringArray([id]), "purchase_state": platnosc, "is_acknowledged": false, "purchase_token": "zeton"}]; on_purchase_updated.emit({"response_code": 0, "purchases": konto.duplicate(true)})
		return {"response_code": 0}
	func acknowledgePurchase(t: String) -> void: potwierdzone.append(t); for p in konto: p.is_acknowledged = true
var bledy := 0
func sprawdz(n: String, ok: bool) -> void:
	print("  %s  %s" % ["dobrze" if ok else "ŹLE   ", n]); if not ok: bledy += 1
func nowy(f: Udawany, wlaczony := true) -> Node: var s: Node = load("res://skrypty/sklep.gd").new(); s.aktywny = wlaczony; s.u = f; root.add_child(s); return s
func smiglowce(s: Node, ile: int) -> void: # gracz z kompletem punktów i misji
	var d := Dane.new(); var p := Profil.new(d, false); p.sklep = s; p.ukonczone = 4; p.stat.pkt = 9999999; for h in d.smiglowce: p.stat.widziane.append(h.id)
	p.stat.smiglowiec = "rah"; p.bez_dev(); sprawdz("do zdobycia śmigłowców: %d, lata %s" % [ile, p.stat.smiglowiec], p.zdobyte().size() == ile and p.stat.smiglowiec == ("rah" if ile == 5 else "hawk"))
func _initialize() -> void:
	var P := "user://zakup.json"; var czysc := func(): if FileAccess.file_exists(P): DirAccess.remove_absolute(P)
	czysc.call(); await process_frame
	var s := nowy(Udawany.new(), false); sprawdz("wydanie z GitHuba: wszystko odblokowane", s.wolno(3) and s.wolno(-1)); smiglowce(s, 5)
	var f := Udawany.new(); s = nowy(f); sprawdz("bez zakupu: pierwsza misja i Fale za darmo", s.wolno(0) and s.wolno(-1)); sprawdz("bez zakupu: misje 2–4 zamknięte", not s.wolno(1) and not s.wolno(2) and not s.wolno(3)); sprawdz("bez zakupu: tylko dwa pierwsze śmigłowce", s.maszyna(0) and s.maszyna(1) and not s.maszyna(2) and not s.maszyna(4)); smiglowce(s, 2); sprawdz("cena ze Sklepu", s.cena == "19,99 zł")
	f.kod = 1; s.kup(); sprawdz("anulowanie niczego nie odblokowuje", not s.kupiona and s.info == "Zakup anulowany." and s.stan == "gotowy")
	f.kod = 6; s.kup(); sprawdz("błąd płatności niczego nie odblokowuje", not s.kupiona and s.stan == "blad")
	f.kod = 0; f.platnosc = 2; s.kup(); sprawdz("płatność w toku jeszcze nie odblokowuje", not s.kupiona and s.stan == "czeka" and f.potwierdzone.is_empty())
	f.konto[0].purchase_state = 1; s.notification(Node.NOTIFICATION_APPLICATION_RESUMED); sprawdz("po zakończeniu płatności gra się odblokowuje", s.kupiona and s.wolno(3)); smiglowce(s, 5); sprawdz("zakup potwierdzony w Google", f.potwierdzone == ["zeton"])
	s.notification(Node.NOTIFICATION_APPLICATION_RESUMED); sprawdz("potwierdzenie tylko raz", f.potwierdzone.size() == 1)
	var bez := Udawany.new(); bez.siec = false; s = nowy(bez); sprawdz("bez internetu kupiona gra dalej działa", s.kupiona and s.wolno(3))
	czysc.call(); var nowy_tel := Udawany.new(); nowy_tel.konto = f.konto.duplicate(true); s = nowy(nowy_tel); sprawdz("nowy telefon, to samo konto: zakup wraca sam", s.kupiona)
	nowy_tel.konto = []; s.notification(Node.NOTIFICATION_APPLICATION_RESUMED); sprawdz("zwrot pieniędzy zamyka pełną wersję", not s.kupiona and not s.wolno(1))
	s.przywroc(); sprawdz("przywracanie bez zakupu mówi, że go nie ma", s.info.begins_with("Na tym koncie"))
	bez = Udawany.new(); bez.siec = false; s = nowy(bez); sprawdz("brak sieci: komunikat", s.stan == "blad"); bez.siec = true; s.kup(); sprawdz("zakup sam łączy się ponownie", s.kupiona)
	czysc.call(); var pusty := Udawany.new(); pusty.produkt = false; s = nowy(pusty); s.kup(); sprawdz("brak produktu w Konsoli: komunikat, bez zakupu", s.stan == "blad" and not s.kupiona)
	czysc.call(); f = Udawany.new(); s = nowy(f); f.konto = [{"product_ids": ["pelna_wersja"], "purchase_state": 1, "is_acknowledged": true, "purchase_token": "x"}]; f.kod = 7; s.kup(); sprawdz("produkt już kupiony: odblokowuje bez drugiej płatności", s.kupiona)
	czysc.call(); print("SKLEP: %s" % ("WSZYSTKO DOBRZE" if bledy == 0 else "BŁĘDY %d" % bledy)); quit(bledy)
