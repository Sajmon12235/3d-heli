extends Node
# Dwa palce naraz przez prawdziwy system wejścia Godota: lewy prowadzi drążek, prawy strzela, trzeci dotyka flar
func t(i: int, p: Vector2, d: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = d; Input.parse_input_event(e)
func c(n: int) -> void: for i in n: await get_tree().process_frame
func _ready() -> void:
	RenderingServer.render_loop_enabled = false; var g: Widok = load("res://gra.tscn").instantiate(); add_child(g); await c(5); g.pr.stat.smiglowiec = "light"; g.zacznij(0); await c(60)
	RenderingServer.render_loop_enabled = true; await c(3); RenderingServer.render_loop_enabled = false
	var s: float = g.ekran.S; var z := g.g; var a0 := z.amunicja; var p0 := Vector2(z.x, z.z)
	t(0, Vector2(88, 280) * s, true); var e := InputEventScreenDrag.new(); e.index = 0; e.position = Vector2(130, 260) * s; Input.parse_input_event(e); await c(30); t(1, Vector2(715, 300) * s, true); await c(150)
	print("drążek ", g.ekran.wych, " ogień ", z.ogien, " przeleciał ", p0.distance_to(Vector2(z.x, z.z)), " amunicja ", a0, "→", z.amunicja)
	t(2, Vector2(715, 207) * s, true); t(2, Vector2(715, 207) * s, false); await c(5); print("flary ", z.flary.size(), " przerwa ", z.cd_flar, " ogień nadal ", z.ogien)
	t(1, Vector2(715, 300) * s, false); await c(5); print("po puszczeniu: ogień ", z.ogien, ", drążek ", g.ekran.wych); t(0, Vector2(130, 260) * s, false); await c(5); print("drążek ", g.ekran.wych)
	g.notification(NOTIFICATION_APPLICATION_PAUSED); print("po wyjściu z aplikacji stan ", g.stan); get_tree().quit()
