extends Node
# Zakup pełnej wersji przez Google Play Billing. Działa tylko w wydaniu do Sklepu Play (cecha eksportu „sklep”); w pozostałych wszystko jest odblokowane.
# Rozmawia wprost z wtyczką GodotGooglePlayBilling. Bez class_name, żeby działało też jako aktualizacja starszej aplikacji.
const PRODUKT := "pelna_wersja" # identyfikator produktu w Konsoli Play: jednorazowy, nie subskrypcja
const DARMOWE := 1 # tyle pierwszych misji jest za darmo; tryb Fale (numer -1) też
const SMIGLOWCE := 2 # tyle pierwszych śmigłowców można zdobyć za darmo
const PLIK := "user://zakup.json"; const OK := 0; const ANULOWANO := 1; const JUZ_KUPIONE := 7; const KUPIONE := 1; const OCZEKUJE := 2
var aktywny := OS.has_feature("sklep"); var kupiona := false; var cena := ""; var stan := "nic"; var info := ""; var u: Object; var szukam := false; var po_polaczeniu := ""
# stan: nic, lacze, gotowy, kupuje, czeka (płatność w toku, np. przelew), blad

func _ready() -> void:
	if OS.get_name() == "Linux" and "--sklep" in OS.get_cmdline_user_args(): aktywny = true # tylko do testów na komputerze
	if not aktywny: return
	var j = JSON.parse_string(FileAccess.get_file_as_string(PLIK)) if FileAccess.file_exists(PLIK) else null; kupiona = j is Dictionary and j.get("kupiona", false) == true # bez internetu liczy się ostatnia odpowiedź Sklepu
	if u == null and Engine.has_singleton("GodotGooglePlayBilling"): u = Engine.get_singleton("GodotGooglePlayBilling")
	if u: podlacz()
func podlacz() -> void:
	u.initPlugin(); u.connect("connected", polaczono); u.connect("disconnected", func(): stan = "nic" if stan in ["gotowy", "lacze"] else stan); u.connect("connect_error", func(_k, _t): blad("Nie udało się połączyć ze Sklepem Play. Sprawdź internet i spróbuj ponownie."))
	u.connect("query_product_details_response", produkty); u.connect("query_purchases_response", zakupy); u.connect("on_purchase_updated", po_zakupie); polacz()
func wolno(nr: int) -> bool: return not aktywny or kupiona or nr < DARMOWE
func maszyna(nr: int) -> bool: return not aktywny or kupiona or nr < SMIGLOWCE
func blad(t: String) -> void: stan = "blad"; info = t; szukam = false; po_polaczeniu = ""
func polacz() -> void:
	if u == null: blad("Zakup działa tylko w grze zainstalowanej ze Sklepu Play."); return
	stan = "lacze"; u.startConnection()
func polaczono() -> void:
	stan = "gotowy"; info = ""; u.queryProductDetails(PackedStringArray([PRODUKT]), "inapp"); u.queryPurchases("inapp", false)
func produkty(r: Dictionary) -> void:
	if r.get("response_code") != OK: po_polaczeniu = ""; return
	cena = ""
	for p in r.get("product_details", []): if p.product_id == PRODUKT:
		cena = " "; var l = p.get("one_time_purchase_offer_details_list"); if l is Array and l.size(): cena = str(l[0].formatted_price)
	if po_polaczeniu == "kup": po_polaczeniu = ""; kup()
func kup() -> void:
	if kupiona or stan in ["kupuje", "czeka"]: return
	info = ""; if u == null or not u.isReady(): po_polaczeniu = "kup"; polacz(); return
	if cena == "": blad("Zakup jest teraz niedostępny. Spróbuj później."); return
	stan = "kupuje"; var r: Dictionary = u.purchase(PRODUKT, "", "", false); if r.get("response_code") != OK: stan = "gotowy"; wynik(int(r.get("response_code", 6)))
func przywroc() -> void: # zakup należy do konta Google, więc wraca też na nowym telefonie
	info = ""; szukam = true; if u == null or not u.isReady(): polacz(); return
	u.queryPurchases("inapp", false)
func wynik(k: int) -> void:
	match k:
		ANULOWANO: info = "Zakup anulowany."
		JUZ_KUPIONE: przywroc()
		_: blad("Zakup się nie udał. Spróbuj ponownie.")
func po_zakupie(r: Dictionary) -> void:
	stan = "gotowy"; if r.get("response_code") == OK: rozpatrz(r.get("purchases", []))
	else: wynik(int(r.get("response_code", 6)))
func zakupy(r: Dictionary) -> void: # pełna lista zakupów konta: brak naszego oznacza też zwrot pieniędzy
	if r.get("response_code") != OK: if szukam: blad("Nie udało się połączyć ze Sklepem Play. Sprawdź internet i spróbuj ponownie.")
	if r.get("response_code") != OK: return
	if stan == "czeka": stan = "gotowy"
	if not rozpatrz(r.get("purchases", [])) and kupiona: zapisz(false)
	if szukam and not kupiona and stan != "czeka": info = "Na tym koncie Google nie ma zakupu pełnej wersji."
	szukam = false
func rozpatrz(l: Array) -> bool: # odblokowuje dopiero opłacony zakup i potwierdza go, inaczej Google zwróci pieniądze po 3 dniach
	for p in l: if PRODUKT in Array(p.get("product_ids", [])):
		if int(p.get("purchase_state", 0)) == KUPIONE:
			info = ""; if not kupiona: zapisz(true)
			if not p.get("is_acknowledged", false): u.acknowledgePurchase(p.purchase_token)
			return true
		if int(p.get("purchase_state", 0)) == OCZEKUJE: stan = "czeka"; info = "Płatność jest w toku. Pełna wersja odblokuje się po jej zakończeniu."
	return false
func zapisz(t: bool) -> void: kupiona = t; var f := FileAccess.open(PLIK, FileAccess.WRITE); if f: f.store_string(JSON.stringify({"kupiona": t}))
func _notification(co: int) -> void: if co == NOTIFICATION_APPLICATION_RESUMED and aktywny and u and u.isReady() and stan != "kupuje": u.queryPurchases("inapp", false)
