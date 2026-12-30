extends Node
# Uruchamia grę, gra przez chwilę dotykiem i zapisuje zdjęcia: godot --path godot res://testy/zdjecia.tscn -- katalog
var g; var kat := "/tmp"
func dotyk(p: Vector2, wcisnij: bool, i := 0) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = wcisnij; g.ekran._input(e)
func ciag(p: Vector2, i := 0) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; g.ekran._input(e)
func czekaj(n: int) -> void: for i in n: await get_tree().process_frame
func krok(n: int, f := Callable()) -> void:
	for i in n:
		if f.is_valid(): f.call()
		g.klatka(1 / 60.0)
		if i % 6 == 0: await get_tree().process_frame
# rysowanie jest wyłączone poza zdjęciami, żeby test bez karty graficznej trwał krótko
func zdjecie(n: String) -> void: RenderingServer.render_loop_enabled = true; await czekaj(3); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [kat, n]); print("zdjęcie ", n); if n != "pauza": RenderingServer.render_loop_enabled = false
func przycisk(t: int) -> void: var p: Vector2 = g.ekran.pola[t][0].get_center() * g.ekran.S; dotyk(p, true); dotyk(p, false)
func _ready() -> void:
	if OS.get_cmdline_user_args().size(): kat = OS.get_cmdline_user_args()[0]
	RenderingServer.render_loop_enabled = false; g = load("res://gra.tscn").instantiate(); add_child(g); await czekaj(20); g.set_process(false); await krok(90); await zdjecie("menu")
	przycisk(3); await krok(2); print("wybrany ", g.wybrany); przycisk(5); await krok(100); var z: Zasady = g.g; await zdjecie("start")
	var do_ := func(a: float, b: float) -> void:
		var v := Vector2(a - z.x, b - z.z); v = v.limit_length(12) / 12; if v.length() < .15: v = Vector2.ZERO
		g.ekran.wych = Vector2(v.x - v.y, v.x + v.y) * .7071; z.hp = 100
	g.ekran.srodek = Vector2(70, 290); await krok(760, func(): do_.call(50, 52)); var s: float = g.ekran.S; dotyk(g.ekran.ogien.c * s, true, 2); await krok(50, func(): do_.call(50, 46)); await zdjecie("walka")
	dotyk(g.ekran.lekkie.c * s, true, 3); await krok(14); await zdjecie("rakiety"); var n0 := z.zniszczone; while z.zniszczone < n0 + 3: z.lekkie = 9; z.hp = 100; await krok(1)
	await krok(7); await zdjecie("wybuchy"); dotyk(Vector2.ZERO, false, 3); dotyk(Vector2.ZERO, false, 2)
	await krok(560, func(): do_.call(4, 10)); z.paliwo = 20; await krok(4); await zdjecie("paliwo"); z.paliwo = 150
	await krok(2000, func(): z.paliwo = z.s.bak; do_.call(z.d.ladowisko.x, z.d.ladowisko.z)); print("faza ", z.faza); await zdjecie("wybor"); if z.faza == Zasady.Faza.WYBOR: przycisk(5); await krok(3); print("po wyborze ", z.faza)
	await krok(4); z.faza = Zasady.Faza.WYGRANA; await krok(2); await zdjecie("wygrana"); przycisk(0); await krok(150); print("nowa gra ", g.g.faza, " ", g.g.punkty); g.g.martwy = .01; g.g.hp = 0; await krok(260); print("życia ", g.g.zycia); g.wstecz(); await krok(2); await zdjecie("pauza"); print("fps ", Engine.get_frames_per_second(), " rysowań ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " trójkątów ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)); get_tree().quit()
