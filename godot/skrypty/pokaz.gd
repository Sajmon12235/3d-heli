class_name Pokaz
extends SubViewport
# Pięć obracających się śmigłowców w jednym obrazie, po jednym na kartę
const SZ := 230; const WY := 118; var d: Dane; var lista: Array = []; var t := 0.0
func _ready() -> void:
	size = Vector2i(SZ * 5, WY); transparent_bg = true; own_world_3d = true; render_target_update_mode = SubViewport.UPDATE_ALWAYS; msaa_3d = Viewport.MSAA_2X
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 6.0; add_child(c); c.look_at_from_position(Vector3(10, 7, 10) * 3, Vector3(0, .4, 0)); c.far = 90
	var s := DirectionalLight3D.new(); s.light_energy = 1.2; add_child(s); s.look_at_from_position(Vector3.ZERO, Vector3(3, -6, -4)); var e := Environment.new(); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(1, .93, .87); e.ambient_light_energy = .75; e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); c.environment = e
	var m := Widok.material_modeli(); var krok_x := 6.0 * SZ / WY
	for i in 5: var o := Node3D.new(); add_child(o); o.position = c.global_basis.x * (i - 2) * krok_x; var k := Node3D.new(); k.position.z = 1.3; o.add_child(k); var id := d.smiglowce[i].id; lista.append([o, Widok.zbuduj(d, id, k, m)]); o.scale = Vector3.ONE * (.95 if id == "light" else .8)
func krok(dt: float) -> void: t += dt; for l in lista: l[0].rotation.y = t * .8; l[1][1].rotation.y = t * 13; l[1][2].rotation.x = t * 17
