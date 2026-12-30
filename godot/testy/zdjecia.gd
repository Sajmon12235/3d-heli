extends Node
# Uruchamia grę, obsługuje ją dotykiem i zapisuje zdjęcia: godot --fixed-fps 60 --path godot res://testy/zdjecia.tscn -- katalog
# render_loop_enabled wyłącza rysowanie poza zdjęciami, żeby test bez karty graficznej trwał krótko (wymaga --fixed-fps)
var g: Widok; var kat := "/tmp"; var tylko := ""
func dotyk(p: Vector2, wcisnij: bool, i := 0) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = wcisnij; g.ekran._input(e)
func czekaj(n: int) -> void: for i in n: await get_tree().process_frame
func krok(n: int, f := Callable()) -> void:
	for i in n:
		if f.is_valid(): f.call()
		g.klatka(1 / 60.0)
		if i % 8 == 0: await get_tree().process_frame
func zdjecie(n: String) -> void:
	RenderingServer.render_loop_enabled = true; for i in 4: g.klatka(.0001); await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [kat, n]); print("zdjęcie ", n); RenderingServer.render_loop_enabled = false
# naciska przycisk, którego środek jest najbliżej punktu (układ 360)
func stuknij(x: float, y: float) -> void: RenderingServer.render_loop_enabled = true; g.ekran.queue_redraw(); await czekaj(2); RenderingServer.render_loop_enabled = false; dotyk(Vector2(x, y) * g.ekran.S, true); dotyk(Vector2(x, y) * g.ekran.S, false); await krok(2)
func lec_do(a: float, b: float) -> void:
	var z := g.g; var v := Vector2(a - z.x, b - z.z).limit_length(12) / 12; if v.length() < .15: v = Vector2.ZERO
	g.ekran.wych = Vector2(v.x - v.y, v.x + v.y) * .7071; z.hp = 100; z.paliwo = z.s.bak
func przenies(a: float, b: float) -> void: var z := g.g; z.x = a; z.z = b; z.vx = 0; z.vz = 0; z.obroty = 1; z.stoi = false; z.y = 11; z.lecial = true; g.punkt = Vector3(a, 4, b); g.ekran.wych = Vector2.ZERO
func misja(n: int, id: String) -> void: g.pr.stat.smiglowiec = id; g.pr.stat.widziane = ["light", id]; g.pr.ukonczone = maxi(g.pr.ukonczone, n); g.zacznij(n); await krok(3)
func pilnuj() -> void: g.g.hp = 100; g.g.paliwo = g.g.s.bak

func _ready() -> void:
	kat = OS.get_cmdline_user_args()[0]; tylko = OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else ""
	for f in ["zapis.json", "zapis.json.bak"]: DirAccess.remove_absolute("user://" + f)
	RenderingServer.render_loop_enabled = false; g = load("res://gra.tscn").instantiate(); add_child(g); await czekaj(4); g.set_process(false); g.ekran.akt.kiedy = 1e12
	if tylko in ["", "menu"]: await ekrany()
	if tylko in ["", "misje"]: await misje()
	get_tree().quit()

func ekrany() -> void:
	await krok(60); await zdjecie("01_logo"); await krok(150); await zdjecie("02_presents"); await krok(66 + 100); await zdjecie("03_przylot"); await krok(170); await zdjecie("04_tytul"); await krok(140); await zdjecie("05_lobby")
	await stuknij(130, 298); print("okno ", g.ekran.okno); await zdjecie("06_opcje"); g.ekran.opcje("dzwiek"); await zdjecie("07_dzwiek"); g.ekran.opcje("pomoc"); await krok(2); await zdjecie("08_pomoc"); g.wstecz(); print("po wstecz: ", g.ekran.okno)
	await stuknij(220, 200); print("okno ", g.ekran.okno, " ", g.ekran.na_co); await zdjecie("09_zapisy"); await stuknij(150, 200); print("okno ", g.ekran.okno, " slot ", g.pr.sloty[0] != null); await krok(4); await zdjecie("10_mapa")
	await stuknij(660, 318); print("stan ", g.stan, " misja ", g.g.misja); await krok(120); await zdjecie("11_start"); g.wstecz(); await krok(2); print("stan ", g.stan, " zapis w toku ", g.pr.bieg(0) != null); await zdjecie("12_pauza")
	g.wstecz(); przenies(30, 30); await krok(60, pilnuj); g.pr.stat.pkt = 61500; g.pr.ukonczone = 1; g.atak(); await krok(2); await zdjecie("13_atak"); g.odpal(); await krok(150, pilnuj); await zdjecie("14_atak_leci")
	g.ekran.mapa(0); await krok(3); await zdjecie("15_mapa_w_locie"); g.wstecz(); g.g.paliwo = 20; await krok(30); await zdjecie("16_paliwo"); przenies(14, 153.8); g.g.hp = 60; var n := 0; while g.g.obsluga < 1 and n < 900: n += 1; await krok(1)
	await zdjecie("17_obsluga"); n = 0; while g.g.faza != Zasady.Faza.WYBOR and n < 1500: n += 1; await krok(1)
	await krok(20); await zdjecie("18_wybor"); g.wstecz(); await krok(5); g.zapisz_misje(); var ile := g.g.wrogowie.size(); g.menu(); await krok(30); await zdjecie("19_lobby_zapis"); g.wczytaj(0); await krok(2); print("wczytano: wrogowie ", ile, " -> ", g.g.wrogowie.size(), ", okręt ", g.g.okret); g.menu()
	g.ekran.akt.stan = "nowa"; g.ekran.akt.dane = {"nazwa": "9.9", "opis": "9.9: Nowa rzecz w grze. Druga zmiana opisana całym zdaniem.\n1.0: Stare."}; await krok(20); await zdjecie("20_nowa_wersja"); g.ekran.aktualizuj(); await krok(2); await zdjecie("21_zmiany"); g.ekran.zamknij(); g.ekran.akt.stan = "nic"

func misje() -> void:
	g.stan = Widok.Stan.MENU; g.pr.opcje.zapis = "reczny"
	await misja(0, "ah64"); przenies(0, -352); var z := g.g; await krok(200, pilnuj); z.ogien = true; await krok(60, pilnuj); await zdjecie("30_twierdza")
	for w in z.wrogowie.duplicate(): if w.k.klapa: z.zran(w, 999)
	await krok(20, pilnuj); await zdjecie("31_dziala_padly"); for w in z.wrogowie.duplicate(): if w.k.id == "fort": z.zran(w, 9999)
	await krok(50, pilnuj); await zdjecie("32_twierdza_wybuch")
	await misja(1, "cobra"); z = g.g; przenies(40, 10); await krok(120, pilnuj); await zdjecie("33_dzungla"); przenies(0, -368); await krok(330, pilnuj); await zdjecie("34_wlaz"); await krok(420, pilnuj); await zdjecie("35_kolos"); for w in z.wrogowie: if w.k.kolos: w.hp = 170
	await krok(150, pilnuj); await zdjecie("36_kolos_ranny")
	await misja(2, "ah64"); z = g.g; przenies(20, 10); await krok(200, pilnuj); await zdjecie("37_miasto"); przenies(0, -355); await krok(560, pilnuj); await zdjecie("38_behemot"); var n := 0; while n < 1500 and not z.wrogowie.any(func(w): return w.wiazka == 2): n += 1; pilnuj(); await krok(1)
	await krok(14, pilnuj); await zdjecie("39_laser")
	await misja(3, "rah"); z = g.g; przenies(12, 26); await krok(200, pilnuj); await zdjecie("40_samolot"); for w in z.wrogowie.duplicate(): if w.tag == "block": z.zran(w, 999)
	z.samolot.z = -366; przenies(16, -352); await krok(900, pilnuj); await zdjecie("41_nawrot"); z.samolot.st = 4; z.samolot.v = 30; z.samolot.yaw = 0; await krok(150, func(): pilnuj(); z.x = z.samolot.x + 14; z.z = z.samolot.z + 4); await zdjecie("42_start")
	g.pr.opcje.widok = 3; await krok(60, pilnuj); await zdjecie("43_view3"); g.pr.opcje.widok = 1; z.faza = Zasady.Faza.WYGRANA; g.koniec(); await krok(5); await zdjecie("44_wygrana")
	await misja(-1, "hawk"); przenies(10, 10); await krok(200, pilnuj); await zdjecie("45_fale"); print("rysowań ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " trójkątów ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
