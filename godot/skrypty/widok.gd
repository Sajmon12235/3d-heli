extends Node3D
# Scena: świat, śmigłowiec, wrogowie, kamera. Zasady gry są w zasady.gd, a ekran i dotyk w ekran.gd.
enum Stan { MENU, GRA, PAUZA }
class Model:
	var korzen: Node3D; var kadlub: MeshInstance3D; var wieza: MeshInstance3D; var padl := -1.0; var dym := 0.0

var d := Dane.new(); var g: Zasady; var stan := Stan.MENU; var wybrany := "hawk"; var napisy: Array = []; var baner := ["", ""]; var baner_t := 0.0
var efekty: Efekty; var dzwieki: Dzwieki; var ekran: Ekran; var kamera: Camera3D; var zywe: Node3D; var lina: MeshInstance3D
var smig: Node3D; var smig_id := ""; var przechyl: Node3D; var wirnik: Node3D; var ogon: Node3D; var dzialko: Node3D; var obrot := 0.0
var modele := {}; var rzeczy := {}; var smugi: MultiMesh; var rakiety: MultiMesh; var mat: StandardMaterial3D; var mat_wrak: StandardMaterial3D; var woda: ShaderMaterial
var punkt := Vector3.ZERO; var polowa := 16.0; var dymek_t := 0.0; var fala := 0.0
const KIER := Vector3(.6042, .5196, .6042) # skąd patrzy kamera

func siatka(n: String, rodzic: Node, m: Material = null) -> MeshInstance3D:
	var w := MeshInstance3D.new(); w.mesh = load("res://modele/%s.res" % n); w.material_override = m if m else mat; rodzic.add_child(w); return w
func jest(n: String) -> bool: return ResourceLoader.exists("res://modele/%s.res" % n)

func _ready() -> void:
	mat = StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true; mat.roughness = .85; mat.metallic_specular = .25; mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_wrak = mat.duplicate(); mat_wrak.albedo_color = Color(.17, .12, .1); woda = Efekty.material("woda")
	for i in 20: if jest("world%d" % i): siatka("world%d" % i, self)
	siatka("ship", self); siatka("water", self, woda).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := DirectionalLight3D.new(); s.light_color = Color(1, .87, .68); s.light_energy = .82; s.shadow_enabled = true; s.shadow_opacity = .8; s.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; s.directional_shadow_max_distance = 125; s.shadow_bias = .04; s.shadow_normal_bias = 1.0; s.shadow_blur = 1.2; add_child(s); s.look_at_from_position(Vector3.ZERO, Vector3(.36, -.78, -.52))
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.09, .37, .43); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.86, .78, .8); e.ambient_light_energy = .42; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new(); we.environment = e; add_child(we)
	kamera = Camera3D.new(); kamera.projection = Camera3D.PROJECTION_ORTHOGONAL; kamera.near = .5; kamera.far = 170; add_child(kamera); kamera.look_at_from_position(KIER, Vector3.ZERO)
	zywe = Node3D.new(); add_child(zywe); efekty = Efekty.new(); add_child(efekty); dzwieki = Dzwieki.new(); add_child(dzwieki)
	smugi = efekty.zrob(siatka_smugi(), Efekty.material("smuga"), 160, 3); smugi.visible_instance_count = 0; var mr := mat.duplicate(); rakiety = efekty.zrob(load("res://modele/missile.res"), mr, 50, 0); rakiety.visible_instance_count = 0; rakiety.use_colors
	lina = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .05; c.bottom_radius = .05; c.height = 1; c.radial_segments = 5; lina.mesh = c; var ml := StandardMaterial3D.new(); ml.albedo_color = Color(.1, .07, .06); lina.material_override = ml; lina.visible = false; add_child(lina)
	var u := ConfigFile.new(); if u.load("user://ustawienia.cfg") == OK: wybrany = u.get_value("gra", "smiglowiec", "hawk"); dzwieki.z_muzyka = u.get_value("gra", "muzyka", true); if not u.get_value("gra", "dzwiek", true): dzwieki.przelacz()
	var w := CanvasLayer.new(); add_child(w); ekran = Ekran.new(); ekran.g = self; w.add_child(ekran); punkt = punkt_menu()

func siatka_smugi() -> ArrayMesh: # dwie skrzyżowane wstęgi wzdłuż osi z
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for o in [Vector3.RIGHT, Vector3.UP]: for q in [[-1, -1], [-1, 1], [1, 1], [-1, -1], [1, 1], [1, -1]]: t.set_uv(Vector2(q[0], q[1]) * .5 + Vector2(.5, .5)); t.set_normal(Vector3.UP); t.add_vertex(o * q[0] + Vector3(0, 0, q[1]))
	return t.commit()
func zapisz() -> void: var u := ConfigFile.new(); u.set_value("gra", "smiglowiec", wybrany); u.set_value("gra", "dzwiek", dzwieki.wlaczone); u.set_value("gra", "muzyka", dzwieki.z_muzyka); u.save("user://ustawienia.cfg")
func proporcje() -> float: var v := get_viewport().get_visible_rect().size; return v.x / v.y
func punkt_menu() -> Vector3: return d.ladowisko + Vector3(-.7071, 0, .7071) * proporcje() * 4.6 + Vector3.DOWN * 6.4 # śmigłowiec nad kartami, po prawej

func start() -> void: czysc(); zapisz(); g = Zasady.new(d, wybrany, int(Time.get_unix_time_from_system() * 1000) % 1000003); stan = Stan.GRA; punkt = Vector3(g.x, 4, g.z)
func menu() -> void: czysc(); g = null; stan = Stan.MENU
func startuj() -> void: zapisz(); g.wybierz(wybrany)
func czysc() -> void:
	for n in zywe.get_children(): n.queue_free()
	modele.clear(); rzeczy.clear(); smig = null; smig_id = ""; napisy.clear(); baner_t = 0; efekty.czysc(); lina.visible = false; smugi.visible_instance_count = 0; rakiety.visible_instance_count = 0; dymek_t = 0

func _notification(co: int) -> void:
	if co == NOTIFICATION_WM_GO_BACK_REQUEST: wstecz()
	if co == NOTIFICATION_APPLICATION_PAUSED and stan == Stan.GRA and g and g.faza == Zasady.Faza.GRA: stan = Stan.PAUZA
func wstecz() -> void:
	if stan == Stan.GRA and g.faza == Zasady.Faza.GRA: stan = Stan.PAUZA
	elif stan == Stan.PAUZA: stan = Stan.GRA
	elif stan == Stan.MENU: get_tree().quit()
func _unhandled_key_input(e: InputEvent) -> void: if e.is_action_pressed("ui_cancel"): wstecz()

func _process(dt: float) -> void:
	dt = minf(dt, .1); klatka(dt)
func klatka(dt: float) -> void:
	var gra := stan == Stan.GRA and g.faza == Zasady.Faza.GRA
	if gra:
		ekran.sterowanie(g); var n := maxi(1, ceili(dt * 55))
		for i in n: g.krok(dt / n); zdarzenia()
	var id := g.s.id if g else wybrany; if id != smig_id: zmien_smiglowiec(id)
	var ruch := 0.0 if stan == Stan.PAUZA else dt; fala += ruch; woda.set_shader_parameter("czas", fala)
	if g == null: smig.position = d.ladowisko; smig.rotation = Vector3(0, fala * -.3, 0); krec(.35 * dt); dzwieki.silnik(.05, .7, dt)
	else:
		smig.position = Vector3(g.x, g.y + (0.0 if g.stoi else sin(g.czas * 2) * .12), g.z); smig.rotation = Vector3(0, g.yaw, 0); przechyl.basis = Basis(Vector3.RIGHT, g.pitch) * Basis(Vector3.BACK, g.roll); if dzialko: dzialko.basis = Basis(Vector3.RIGHT, g.dz_pitch) * Basis(Vector3.UP, g.dz_yaw)
		smig.visible = not g.rozbity; krec((.45 if g.martwy > 0 else g.obroty) * ruch); ustaw(ruch); dzwieki.silnik(.3 + .15 * g.obroty if gra and not g.rozbity else 0.0, .75 + .3 * g.obroty * g.s.ton, dt)
	dzwieki.ustaw_muzyke("lobby" if g == null or g.faza > Zasady.Faza.WYBOR else "game", dt)
	efekty.krok(ruch); baner_t -= dt; for i in range(napisy.size() - 1, -1, -1): napisy[i][2] += dt; if napisy[i][2] > 1: napisy.remove_at(i)
	kamera_za(dt); ekran.queue_redraw()

func kamera_za(dt: float) -> void:
	var a := proporcje(); var chce := 9.5; var cel := punkt_menu()
	if g: chce = maxf(32, 27 / a) / 2; var k := minf(1.2, g.wstrzas) ** 2 * 1.1; cel = Vector3(g.x + g.vx * .16, 4 + clampf(g.y - 9, -4, 8) * .5, g.z + g.vz * .16) + Vector3(randf_range(-k, k), randf_range(-k, k), randf_range(-k, k))
	punkt = punkt.lerp(cel, 1 - exp(-9 * dt)); polowa = lerpf(polowa, chce, 1 - exp(-5 * dt)); kamera.size = polowa * 2; kamera.position = punkt + KIER * 72

func zmien_smiglowiec(id: String) -> void:
	if smig: smig.queue_free()
	var c := d.smiglowiec(id); smig_id = id; smig = Node3D.new(); zywe.add_child(smig); przechyl = Node3D.new(); smig.add_child(przechyl); siatka("h_" + id, przechyl); var cz := []
	for i in 3: var n: String = "h_" + id + ["_r", "_t", "_g"][i]; cz.append(null); if jest(n): cz[i] = siatka(n, przechyl); cz[i].position = c.osie[i]
	wirnik = cz[0]; ogon = cz[1]; dzialko = cz[2]
func krec(o: float) -> void: obrot += o; wirnik.rotation.y = obrot * 31; ogon.rotation.x = obrot * 40

func zdarzenia() -> void:
	for e in g.zdarzenia:
		var p: Vector3 = e[1]; var k: float = e[2]; var q := Vector2(p.x - g.x, p.z - g.z).length(); var b := clampf(1 - q / 90, 0, 1)
		match e[0]:
			Zasady.Fx.WYBUCH: if q < 90: efekty.wybuch(p, k); dzwieki.graj("boom", minf(.85, .4 * k + .2) * b, .75 if k > 1.5 else 1.4 if k < .7 else 1.0)
			Zasady.Fx.KURZ: efekty.kurz(p, k)
			Zasady.Fx.PLUSK: efekty.plusk(p, k)
			Zasady.Fx.DYM: efekty.dymek(p, k)
			Zasady.Fx.ISKRY: efekty.iskry(p, k)
			Zasady.Fx.BLYSK: efekty.blysk(p, k)
			Zasady.Fx.SLAD: efekty.slad(p, k)
			Zasady.Fx.STRZAL: dzwieki.graj("cannon" if k > 0 else "gun", .2)
			Zasady.Fx.RAKIETA: dzwieki.graj("rocket", .4 * b * minf(1, k))
			Zasady.Fx.CZOLG: dzwieki.graj("shell", .4 * b)
			Zasady.Fx.WROG: dzwieki.graj("foe", .16 * b)
			Zasady.Fx.PING: dzwieki.graj("ping", .18, .7 if k > 1 else 1.0)
			Zasady.Fx.DOBRZE: dzwieki.graj("good", .4)
			Zasady.Fx.KLIK: dzwieki.graj("click", .3)
			Zasady.Fx.NAPIS: napisy.append([p, e[3], 0.0])
			Zasady.Fx.BANER: baner = [e[3], e[4]]; baner_t = 3.2
	g.zdarzenia.clear()

func model(w: Zasady.Wrog) -> Model:
	if modele.has(w.id): return modele[w.id]
	var m := Model.new(); m.korzen = Node3D.new(); zywe.add_child(m.korzen); m.kadlub = siatka("f_" + w.k.id, m.korzen); if jest("f_%s_t" % w.k.id): m.wieza = siatka("f_%s_t" % w.k.id, m.korzen); m.wieza.position = w.k.wieza
	modele[w.id] = m; return m

func ustaw(dt: float) -> void:
	for w in g.wrogowie:
		var m := model(w); m.korzen.visible = absf(w.x - g.x) + absf(w.z - g.z) < 105; if not m.korzen.visible: continue
		m.korzen.position = Vector3(w.x, 0, w.z); m.korzen.rotation.y = w.yaw; m.korzen.scale = Vector3.ONE * w.k.skala * (1.05 if w.trafiony > 0 else 1.0); if m.wieza: m.wieza.rotation.y = w.wieza
	for w in g.wraki:
		var m := model(w)
		if m.padl < 0:
			m.padl = g.czas; m.korzen.scale = Vector3.ONE * w.k.skala
			if w.uwolniony: m.kadlub.mesh = load("res://modele/camp_open.res")
			else:
				m.kadlub.material_override = mat_wrak; if m.wieza: m.wieza.material_override = mat_wrak; m.wieza.rotation.z = randf_range(-.5, .5); m.wieza.position.y -= .15
				if w.k.staly and w.k.id != "aa" and w.k.id != "flak": m.korzen.scale.y = .42
		var wiek: float = g.czas - m.padl; m.korzen.visible = (w.k.staly or wiek < 14) and absf(w.x - g.x) + absf(w.z - g.z) < 105
		if m.korzen.visible and not w.uwolniony and dt > 0 and wiek < (24 if w.k.staly else 9) and g.czas > m.dym: m.dym = g.czas + .13; efekty.dymek(Vector3(w.x + randf_range(-.6, .6), 1.2, w.z + randf_range(-.6, .6)), 1.6 if w.k.staly else 1.1)
	var sa := {}
	for i in g.rzeczy:
		sa[i.id] = 1; if not rzeczy.has(i.id): rzeczy[i.id] = siatka("i_" + i.rodzaj, zywe)
		rzeczy[i.id].position = Vector3(i.x, i.y, i.z); if i != g.lina: rzeczy[i.id].rotation.y = g.czas * .6
	for k in rzeczy.keys(): if not sa.has(k): rzeczy[k].queue_free(); rzeczy.erase(k)
	var ns := 0; var nr := 0; var puff := dt > 0 and g.czas > dymek_t; if puff: dymek_t = g.czas + .022
	for q in g.pociski:
		var kier := q.v.normalized(); var b := Basis.looking_at(-kier, Vector3.UP if absf(kier.y) < .99 else Vector3.RIGHT)
		if q.rodzaj in [Zasady.P.LEKKA, Zasady.P.CIEZKA, Zasady.P.PRZECIWLOTNICZA, Zasady.P.NABRZEZNA]:
			if nr < 50: rakiety.set_instance_transform(nr, Transform3D(b, q.p)); rakiety.set_instance_color(nr, Color.WHITE); nr += 1
			if puff: efekty.smuga(q.p, .8 if q.rodzaj == Zasady.P.LEKKA else 1.2)
		elif ns < 160:
			var r := Vector3(.3, .3, 2.2); var c := Color(1, .9, .55)
			if q.rodzaj == Zasady.P.SERIA: r = Vector3(.5, .5, 1.3); c = Color(1, .28, .14)
			elif q.rodzaj == Zasady.P.CZOLGOWY: r = Vector3(.9, .9, 1.6); c = Color(1, .7, .2)
			elif q.duzy: r = Vector3(.5, .5, 2.2)
			smugi.set_instance_transform(ns, Transform3D(b.scaled_local(r), q.p)); smugi.set_instance_color(ns, c); ns += 1
	smugi.visible_instance_count = ns; rakiety.visible_instance_count = nr
	if puff: for f in g.flary: efekty.blysk(f.p, .7); efekty.smuga(f.p, .7)
	lina.visible = g.lina != null
	if g.lina: var a := Vector3(g.x, g.y - .6, g.z); var b := Vector3(g.lina.x, g.lina.y + 1, g.lina.z); lina.position = (a + b) / 2; var v := a - b; lina.basis = Basis(Quaternion(Vector3.UP, v.normalized())).scaled_local(Vector3(1, maxf(.2, v.length()), 1))
