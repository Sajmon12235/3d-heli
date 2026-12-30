extends Node3D
# Samolot z bliska, z kilku stron: godot --path godot res://testy/podglad.tscn -- katalog
func _ready() -> void:
	var g := Node3D.new(); add_child(g); var m := Widok.material_modeli()
	for n in ["samolot", "samolot_podwozie"]: var w := MeshInstance3D.new(); w.mesh = load("res://grafika/%s.res" % n); w.material_override = m; g.add_child(w)
	for o in [Vector3(6.6, 1.98, 5.5), Vector3(12, 2.5, 1.5)]: for s in [1, -1]: var w := MeshInstance3D.new(); w.mesh = load("res://grafika/samolot_wentylator.res"); w.material_override = m; w.position = Vector3(o.x * s, o.y, o.z - .5); g.add_child(w)
	var z := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(200, 200); z.mesh = pl; var zm := StandardMaterial3D.new(); zm.albedo_color = Color("6a6d6e"); z.material_override = zm; add_child(z)
	var l := DirectionalLight3D.new(); l.shadow_enabled = true; l.light_energy = 1.0; l.shadow_blur = 1.2; l.directional_shadow_max_distance = 120; add_child(l); l.look_at_from_position(Vector3.ZERO, Vector3(-.5, -.78, -.52))
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("8fb0c4"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("aebccb"); e.environment.ambient_light_energy = .7; add_child(e)
	var k := Camera3D.new(); add_child(k); k.projection = Camera3D.PROJECTION_ORTHOGONAL; k.far = 300; k.current = true; var i := 0
	for q in [[Vector3(1, .82, 1), 34, Vector3(0, 4, 0)], [Vector3(-1, .82, -1), 34, Vector3(0, 4, 0)], [Vector3(1, .1, .05), 22, Vector3(0, 5, 0)], [Vector3(.05, .08, 1), 22, Vector3(0, 5, 0)], [Vector3(1, .45, 1.3), 11, Vector3(0, 5, 14)], [Vector3(.6, .3, 1), 11, Vector3(8, 3, 4)], [Vector3(1, .3, -.4), 13, Vector3(0, 8, -18)], [Vector3(.3, 1, .001), 38, Vector3(0, 4, 0)]]:
		k.size = q[1]; k.look_at_from_position(q[2] + q[0].normalized() * 100, q[2]); for n in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/p%d.png" % [OS.get_cmdline_user_args()[0], i]); i += 1
	get_tree().quit()
