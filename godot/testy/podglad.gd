extends Node3D
# Modele z bliska, z kilku stron: godot --path godot res://testy/podglad.tscn -- katalog samolot|smiglowce|okret|wrogowie
var m := Widok.material_modeli(); var k := Camera3D.new(); var kat := ""; var nr := 0
func siatka(n: String, r: Node, p := Vector3.ZERO) -> MeshInstance3D: var w := MeshInstance3D.new(); w.mesh = load("res://grafika/%s.res" % n); w.material_override = m; w.position = p; r.add_child(w); Widok.szyby(n, w); return w
func zdj(kier: Vector3, rozm: float, cel: Vector3) -> void:
	k.size = rozm; k.look_at_from_position(cel + kier.normalized() * 100, cel); for n in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/p%d.png" % [kat, nr]); nr += 1
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); kat = a[0]; var co := a[1] if a.size() > 1 else "smiglowce"; var z := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(300, 300); z.mesh = pl; var zm := StandardMaterial3D.new(); zm.albedo_color = Color("8f8672") if co == "smiglowce" else Color("3f7f86") if co == "okret" else Color("6a6d6e"); z.material_override = zm; add_child(z)
	var l := DirectionalLight3D.new(); l.shadow_enabled = true; l.light_energy = .8; l.shadow_blur = 1.2; l.directional_shadow_max_distance = 160; add_child(l); l.look_at_from_position(Vector3.ZERO, Vector3(.36, -.78, -.52))
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("8fb0c4"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("c9c6c4"); e.environment.ambient_light_energy = .55; add_child(e)
	add_child(k); k.projection = Camera3D.PROJECTION_ORTHOGONAL; k.far = 300; k.current = true
	if co == "samolot":
		siatka("samolot", self); siatka("samolot_podwozie", self); for o in Widok.SILNIKI: siatka("samolot_wentylator", self, o)
		for q in [[Vector3(1, .82, 1), 34, Vector3(0, 4, 0)], [Vector3(-1, .82, -1), 34, Vector3(0, 4, 0)], [Vector3(1, .1, .05), 22, Vector3(0, 5, 0)], [Vector3(.05, .08, 1), 22, Vector3(0, 5, 0)], [Vector3(1, .45, 1.3), 11, Vector3(0, 5, 14)], [Vector3(.6, .3, 1), 11, Vector3(8, 3, 4)], [Vector3(1, .3, -.4), 13, Vector3(0, 8, -18)], [Vector3(.3, 1, .001), 38, Vector3(0, 4, 0)]]: await zdj(q[0], q[1], q[2])
	elif co == "wrogowie":
		var d := Dane.new(); z.visible = false; e.environment.background_color = Color("c9b58c")
		for id in ["truck", "tanker", "jeep", "tank", "boss", "sam", "zsu", "grad", "tos", "shore", "aa", "hind", "mega", "titan", "fgun", "frak"]:
			var o := Node3D.new(); add_child(o); if ResourceLoader.exists("res://grafika/f_%s.res" % id): siatka("f_" + id, o)
			if ResourceLoader.exists("res://grafika/f_%s_t.res" % id): siatka("f_%s_t" % id, o, d.rodzaje[id].wieza)
			if id == "mega": for r in Zasady.WIRNIKI: siatka("rotor4", o, Vector3(r.x, 1.15, r.y))
			if id == "titan": for r in [[3.7, 4, "subgun"], [-3.7, 4, "subgun"], [3.7, -3.9, "subpod"], [-3.7, -3.9, "subpod"]]: siatka(r[2], o, Vector3(r[0], 2.75, r[1]))
			await zdj(Vector3(1, .82, 1), {"mega": 15.5, "titan": 13.0, "hind": 7.5, "jeep": 3.6}.get(id, 5.2), Vector3(0, 2.6 if id == "titan" else 1.2, 0)); o.free()
	elif co == "okret":
		var s := siatka("okret", self); s.position = Vector3(-4, 0, -152)
		for q in [[Vector3(1, .82, 1), 34, Vector3(2, 4, 0)], [Vector3(-1, .82, 1), 34, Vector3(0, 4, 0)], [Vector3(1, .82, 1), 14, Vector3(3, 7, -4)], [Vector3(1, .82, 1), 14, Vector3(18, 4, 2)], [Vector3(.2, .3, 1), 22, Vector3(3, 6, 0)], [Vector3(-.6, .8, -1), 26, Vector3(2, 5, 0)], [Vector3(-1, .6, 1), 14, Vector3(-18, 4, 0)], [Vector3(.001, 1, .01), 30, Vector3(3, 5, 0)]]: await zdj(q[0], q[1], q[2])
	else:
		var d := Dane.new(); for i in 5: var id: String = d.smiglowce[i].id; var o := Node3D.new(); o.position = Vector3(i * 60, 1.13, 0); add_child(o); Widok.zbuduj(d, id, o, m)
		for i in 5: for q in [[Vector3(1, .82, 1), 7.2, Vector3(0, 1.4, -1)], [Vector3(-1, .3, .35), 5.6, Vector3(0, 1.6, -1.2)], [Vector3(.8, .3, 1.3), 4, Vector3(0, 1.3, .9)]]: await zdj(q[0], q[1], q[2] + Vector3(i * 60, 0, 0))
	get_tree().quit()
