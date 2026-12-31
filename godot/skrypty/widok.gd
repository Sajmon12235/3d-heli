class_name Widok
extends Node3D
# Scena i przebieg gry: świat, śmigłowiec, wrogowie, kamera, lobby. Zasady są w zasady.gd, ekran i dotyk w ekran.gd.
enum Stan { LOGO, MENU, GRA, PAUZA, MAPA, ATAK, KONIEC }
class Model:
	var korzen: Node3D
	var kadlub: MeshInstance3D
	var wieza: MeshInstance3D
	var czesci: Array = []
	var plomien: Node3D
	var padl := false

var d := Dane.new(); var sklep: Node; var pr: Profil; var g: Zasady; var stan := Stan.LOGO; var napisy: Array = []; var baner := ["", ""]; var baner_t := 0.0; var dymek := ""; var dymek_t := 0.0; var rekordowo := false
var efekty: Efekty; var dzwieki: Dzwieki; var ekran: Ekran; var kamera: Camera3D; var zywe: Node3D; var swiat: Node3D; var swiat_nr := -1; var slonce: DirectionalLight3D; var otoczenie: Environment; var pora := "day"
var smig: Node3D; var smig_id := ""; var przechyl: Node3D; var wirnik: Node3D; var ogon: Node3D; var dzialko: Node3D; var podwozie: Node3D; var obrot := 0.0; var lina: MeshInstance3D
var modele := {}; var rzeczy := {}; var smugi: MultiMesh; var rakiety: MultiMesh; var mat: StandardMaterial3D; var mat_wrak: StandardMaterial3D; var woda: ShaderMaterial; var ciws: Array = []; var radar_o: Node3D; var wlaz: Node3D; var drzwi: Array = []; var samolot: Node3D; var laser: Array = []; var celownik: MeshInstance3D
var punkt := Vector3.ZERO; var polowa := 16.0; var puff_t := 0.0; var fala := 0.0; var noc := 0.0; var logo_t := 0.0; var wejscie := -1.0; var etap := 0; var poprz := Vector3.ZERO; var slychac := [false, false]; var pokaz: Pokaz; var wolno := 0.0; var klatek := 0; var fps := 0; var skala := 1.0
const KIER := Vector3(.6042, .5196, .6042); const ZOOM := [1.0, 1.32, 1.68]

static func plik(n: String) -> String: var g := "res://grafika/%s.res" % n; return g if ResourceLoader.exists(g) else "res://modele/%s.res" % n # nowe modele mają pierwszeństwo
func siatka(n: String, rodzic: Node, m: Material = null) -> MeshInstance3D: var w := MeshInstance3D.new(); w.mesh = load(plik(n)); w.material_override = m if m else m_bryla if n in BUDOWLE else mat; rodzic.add_child(w); szyby(n, w); return w
const BUDOWLE := ["f_bunker", "f_camp", "camp_open", "f_depot", "f_dump", "f_gen", "f_lab", "f_prison", "f_radar", "f_radar_t", "f_fgun", "f_frak", "f_fort", "f_gar", "f_barr", "wlaz1", "wlaz2", "drzwi1", "drzwi2", "lid"]
# samolot z Air Force Down: kadłub, cztery obracające się wentylatory, chowane podwozie i światła
const SILNIKI := [Vector3(6.6, 1.98, 5), Vector3(-6.6, 1.98, 5), Vector3(12, 2.5, 1), Vector3(-12, 2.5, 1)]; const LAMPY := [[Vector3(17.8, 4.5, -6.6), "39ff6a"], [Vector3(-17.8, 4.5, -6.6), "ff3a2a"], [Vector3(0, 7.0, -5.5), "ff3a2a"], [Vector3(0, 1.45, 0), "ff3a2a"], [Vector3(0, 5.95, -25.3), "ffffff"]]
var s_wiatraki: Array = []; var s_podwozie: Node3D; var s_lampy: Array = []; var s_obrot := 0.0
func grafika_z(n: String, r: Node) -> MeshInstance3D: var w := MeshInstance3D.new(); w.mesh = load("res://grafika/%s.res" % n); w.material_override = mat; r.add_child(w); szyby(n, w); return w
static var szklo: ShaderMaterial; static var szklo_p: ShaderMaterial; static var szklo_b: ShaderMaterial
static func szyby(n: String, r: Node) -> void: # szkło leży w osobnej siatce <nazwa>_s
	if not ResourceLoader.exists("res://grafika/%s_s.res" % n): return
	if szklo == null: szklo = ShaderMaterial.new(); szklo.shader = load("res://shadery/szklo.gdshader"); szklo_p = ShaderMaterial.new(); szklo_p.shader = load("res://shadery/szklo_p.gdshader"); szklo_b = szklo.duplicate(); szklo_b.set_shader_parameter("wnetrze", Color(.035, .037, .04)); szklo_b.set_shader_parameter("zenit", Color(.2, .22, .25)); szklo_b.set_shader_parameter("horyzont", Color(.66, .68, .68)) # ciemna, przydymiona kabina F-35
	var w := MeshInstance3D.new(); w.mesh = load("res://grafika/%s_s.res" % n); w.material_override = szklo_p if n == "h_light" else szklo_b if n == "f_f35" else szklo; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.add_child(w)
func nowy_samolot() -> Node3D:
	var k := grafika_z("samolot", zywe); s_podwozie = grafika_z("samolot_podwozie", k); s_wiatraki = []; s_lampy = []
	for o in SILNIKI: var w := grafika_z("samolot_wentylator", k); w.position = o; s_wiatraki.append(w)
	for o in LAMPY:
		var w := MeshInstance3D.new(); var q := SphereMesh.new(); q.radius = .16; q.height = .32; q.radial_segments = 8; q.rings = 4; w.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(o[1]); w.material_override = m; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.position = o[0]; k.add_child(w); s_lampy.append(w)
	return k
func ozyw_samolot(p: Zasady.Samolot, dt: float) -> void:
	var zly := p.st == 6; s_obrot = lerpf(s_obrot, 0.0 if zly or p.st == 0 else 34.0 if p.st >= 3 else 16.0, minf(1, dt * .7)); for w in s_wiatraki: w.rotation.z += s_obrot * dt
	var u := smoothstep(4.0, 11.0, p.y); s_podwozie.position.y = u * 2.3; s_podwozie.scale = Vector3(1 - u * .35, 1 - u * .55, 1); s_podwozie.visible = u < .98
	for i in s_lampy.size(): s_lampy[i].visible = not zly and (i < 2 or fmod(g.czas + i * .5, 1.2) < .14)
	if g.pulapka(): samolot.rotation.z = sin(g.czas * 9) * .008 + sin(g.czas * 2.3) * .012; samolot.position.y += absf(sin(g.czas * 1.7)) * .18 # szarpie się na linach
	rysuj_liny(p); var m := mat_wrak if zly else mat; if samolot.material_override != m: samolot.material_override = m; s_podwozie.material_override = m; for w in s_wiatraki: w.material_override = m
var liny: Array = [] # po dwie stalowe liny od każdej wieżyczki do kadłuba
func rysuj_liny(p: Zasady.Samolot) -> void:
	if liny.is_empty(): for i in 8: var w := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .19; c.bottom_radius = .19; c.height = 1; c.radial_segments = 6; c.rings = 1; w.mesh = c; var ml := StandardMaterial3D.new(); ml.albedo_color = Color(.62, .5, .26); ml.roughness = .7; w.material_override = ml; add_child(w); liny.append(w)
	var i := 0
	for w in g.wrogowie:
		if w.k.id != "lapacz" or w.up < 1 or i > 7: continue
		var s := signf(w.x - p.x); var a := Vector3(w.x - s * .9, 4.1, w.z)
		for j in 2: var b := samolot.position + Vector3(s * 2.5, 4.6 + j * 1.2, (w.z - p.z) * (.62 + j * .22)); b = a.lerp(b, w.c1) + Vector3(0, sin(w.c1 * PI) * 2.5, 0); var v := b - a; var l: MeshInstance3D = liny[i]; i += 1; l.visible = true; l.position = (a + b) / 2; l.basis = Basis(Quaternion(Vector3.UP, v.normalized())).scaled_local(Vector3(1, maxf(.1, v.length()), 1))
	while i < 8: liny[i].visible = false; i += 1
static func jest(n: String) -> bool: return ResourceLoader.exists(plik(n))
static func material_modeli() -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = .85; m.metallic_specular = .25; m.cull_mode = BaseMaterial3D.CULL_DISABLED; return m

func _ready() -> void:
	pr = Profil.new(d); sklep = preload("res://skrypty/sklep.gd").new(); add_child(sklep); pr.sklep = sklep; if sklep.aktywny: pr.opcje.dev = 0; pr.bez_dev()
	preload("res://skrypty/jezyk.gd").ustaw(pr.opcje.jezyk); mat = material_modeli(); mat_wrak = mat.duplicate(); mat_wrak.albedo_color = Color(.17, .12, .1); woda = Efekty.material("woda"); m_bryla = Efekty.material("bryla"); m_bryla.set_shader_parameter("szum", load("res://grafika/szum.png"))
	grafika_z("okret", self); siatka("water", self, woda).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; radar_o = grafika_z("okret_radar", self); radar_o.position = d.radar_okretu
	for o in d.dzialka: var h := grafika_z("okret_dzialko", self); h.position = o[2]; h.scale = Vector3.ONE * .74; var q := grafika_z("okret_dzialko_l", h); q.position = Vector3(0, 1.05, .25); ciws.append([h, q])
	slonce = DirectionalLight3D.new(); slonce.shadow_opacity = .8; slonce.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; slonce.shadow_bias = .04; slonce.shadow_normal_bias = 1.0; slonce.shadow_blur = 1.2; add_child(slonce); slonce.look_at_from_position(Vector3.ZERO, Vector3(.36, -.78, -.52))
	otoczenie = Environment.new(); otoczenie.background_mode = Environment.BG_COLOR; otoczenie.background_color = Color(.07, .33, .39); otoczenie.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; otoczenie.tonemap_mode = Environment.TONE_MAPPER_LINEAR; var e := WorldEnvironment.new(); e.environment = otoczenie; add_child(e); swiatlo("day", 1)
	kamera = Camera3D.new(); kamera.projection = Camera3D.PROJECTION_ORTHOGONAL; kamera.near = .5; kamera.far = 230; add_child(kamera); kamera.look_at_from_position(KIER, Vector3.ZERO)
	zywe = Node3D.new(); add_child(zywe); efekty = Efekty.new(); add_child(efekty); dzwieki = Dzwieki.new(); add_child(dzwieki); dzwieki.ustaw(pr.opcje)
	smugi = efekty.zrob(siatka_smugi(), Efekty.material("pocisk"), 260, 3); smugi.visible_instance_count = 0; rakiety = efekty.zrob(load("res://modele/missile.res"), mat.duplicate(), 80, 0); rakiety.visible_instance_count = 0
	lina = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .05; c.bottom_radius = .05; c.height = 1; c.radial_segments = 5; lina.mesh = c; var ml := StandardMaterial3D.new(); ml.albedo_color = Color(.1, .07, .06); lina.material_override = ml; lina.visible = false; add_child(lina)
	for k in 2: var w := MeshInstance3D.new(); w.mesh = siatka_smugi(); var m := Efekty.material("smuga"); m.render_priority = 4; w.material_override = m; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.visible = false; add_child(w); laser.append(w); m.set_shader_parameter("barwa", Color(1, .22, .12) if k == 0 else Color(1, .85, .75))
	var mc := mat.duplicate(); mc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mc.no_depth_test = true; mc.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mc.render_priority = 10; celownik = siatka("celownik", self, mc); celownik.visible = false
	var w := CanvasLayer.new(); add_child(w); ekran = Ekran.new(); ekran.g = self; w.add_child(ekran); grafika(); pokaz_swiat(0); punkt = punkt_menu(); zmien_smiglowiec(pr.stat.smiglowiec); smig.visible = false

func siatka_smugi() -> ArrayMesh: # dwie skrzyżowane wstęgi wzdłuż osi z
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for o in [Vector3.RIGHT, Vector3.UP]: for q in [[-1, -1], [-1, 1], [1, 1], [-1, -1], [1, 1], [1, -1]]: t.set_color(Color.WHITE); t.set_uv(Vector2(q[0], q[1]) * .5 + Vector2(.5, .5)); t.set_normal(Vector3.UP); t.add_vertex(o * q[0] + Vector3(0, 0, q[1]))
	return t.commit()
func pokaz_swiat(nr: int) -> void:
	if nr == swiat_nr: return
	if swiat: swiat.queue_free()
	swiat = Node3D.new(); add_child(swiat); swiat_nr = nr; teren(nr); sceneria(nr)
# podłoże z własnym materiałem i zabudowa rozstawiona z listy: każdy rodzaj modelu w kwadratach po 55 jednostek, żeby rysować tylko to, co widać
const ODMIANY := {"palm": 3, "tree": 3, "jtree": 2, "bush": 2, "fern": 2, "stone": 3, "jstone": 2, "house": 2}; const PLAZE := ["dcc08a", "dcc692", "d8c89c", "d8c89c"]; const DROGI := ["c39a66", "8b6b48", "a89c80", "a89c80"]; const PYLY := ["ddb27a", "7f9a4c", "b9b8ac", "b9b8ac"]
var m_teren: ShaderMaterial; var m_bryla: ShaderMaterial
func teren(nr: int) -> void:
	if m_teren == null: m_teren = Efekty.material("teren"); m_teren.set_shader_parameter("szum", load("res://grafika/szum.png"))
	m_teren.set_shader_parameter("mapa", load("res://grafika/mapa%d.png" % nr)); m_teren.set_shader_parameter("plaza", Color(PLAZE[nr])); m_teren.set_shader_parameter("droga", Color(DROGI[nr])); m_bryla.set_shader_parameter("pyl", Color(PYLY[nr]))
	var t: Node3D = load("res://grafika/teren%d.scn" % nr).instantiate(); swiat.add_child(t); prosty_teren(); for q in t.get_children(): q.material_override = m_teren; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func sceneria(nr: int) -> void:
	var gr := {}
	for l in FileAccess.get_file_as_string("res://dane/swiat%d.txt" % nr).split("\n", false):
		var q := l.split(" "); var n := q[0]; var x := q[1].to_float(); var z := q[2].to_float(); var sk := q[3].to_float(); var kat := q[4].to_float(); var h := int(absf(x * 7.3 + z * 13.7)); var b: Basis
		if n == "mesa": # skała o najbliższych proporcjach, lekko rozciągnięta do dokładnej wysokości
			var asp := kat / sk; var nrs: Array = [[.6, 0], [.72, 1], [.72, 4], [.85, 2], [.85, 5], [1.0, 3]]; nrs.sort_custom(func(a, c): return absf(a[0] - asp) + (h * a[1] % 5) * .02 < absf(c[0] - asp) + (h * c[1] % 5) * .02); n = "mesa%s%d" % ["B" if nr == 1 else "A", nrs[0][1]]; b = Basis(Vector3.UP, h * .7).scaled(Vector3(sk, sk * asp / nrs[0][0], sk))
		else:
			if ODMIANY.has(n) and h % ODMIANY[n]: n += str(h % ODMIANY[n] + 1)
			b = Basis(Vector3.UP, kat).scaled(Vector3.ONE * sk)
		var kl := [n, floori(x / 55), floori(z / 55)]; if not gr.has(kl): gr[kl] = []
		gr[kl].append(Transform3D(b, Vector3(x, 0, z)))
	for kl in gr:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = load("res://grafika/s_%s.res" % kl[0]); mm.instance_count = gr[kl].size(); for i in gr[kl].size(): mm.set_instance_transform(i, gr[kl][i])
		var w := MultiMeshInstance3D.new(); w.multimesh = mm; w.material_override = m_bryla; if kl[0] in ["grass", "lw", "lb"]: w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		swiat.add_child(w)
func swiatlo(n: String, k: float) -> void:
	noc = lerpf(noc, {"dusk": .55, "night": 1.0}.get(n, 0.0), k); if m_bryla: m_bryla.set_shader_parameter("noc", noc)
	pora = n; var o: Array = d.swiatla[n]; var ot: Color = o[2].srgb_to_linear().lerp(o[3].srgb_to_linear(), .42).linear_to_srgb()
	slonce.light_color = slonce.light_color.lerp(o[0], k); slonce.light_energy = lerpf(slonce.light_energy, o[1] / PI * .93, k); otoczenie.ambient_light_color = otoczenie.ambient_light_color.lerp(ot, k); otoczenie.ambient_light_energy = lerpf(otoczenie.ambient_light_energy, o[4] / PI * .95, k)
func grafika() -> void:
	var v := get_viewport(); var j: String = pr.opcje.grafika; skala = .72 if j == "low" else 1.0; v.scaling_3d_scale = skala; v.msaa_3d = Viewport.MSAA_4X if j == "high" else Viewport.MSAA_DISABLED if j in ["low", "mid"] else Viewport.MSAA_2X
	slonce.shadow_enabled = pr.opcje.cienie == 1; Engine.max_fps = 60; prosty_teren()
func prosty_teren() -> void: if m_teren: m_teren.set_shader_parameter("prosto", skala < 1)
func proporcje() -> float: var v := get_viewport().get_visible_rect().size; return v.x / maxf(1, v.y)
func punkt_menu() -> Vector3: var q := proporcje() * 4.2; return d.ladowisko + Vector3(-q, -d.ladowisko.y + 3, q - .6)

# ---------- przebieg gry ----------
func czysc() -> void:
	for n in zywe.get_children(): n.queue_free()
	modele.clear(); rzeczy.clear(); smig = null; smig_id = ""; napisy.clear(); baner_t = 0; efekty.czysc(); lina.visible = false; smugi.visible_instance_count = 0; rakiety.visible_instance_count = 0; puff_t = 0; wlaz = null; samolot = null; celownik.visible = false; for l in laser: l.visible = false
	for l in liny: l.visible = false
func zacznij(nr: int, zapis = null) -> void: # nr -1 to tryb Fale
	if not sklep.wolno(nr): ekran.pelna(nr); return
	czysc(); pokaz_swiat(maxi(0, nr)); g = Zasady.new(d, pr, nr, int(Time.get_unix_time_from_system() * 1000) % 1000003, zapis); stan = Stan.GRA; wejscie = 1e9; punkt = Vector3(g.x, 4, g.z); ekran.zamknij()
	if g.pl.ma_wlaz and nr >= 0:
		wlaz = siatka("wlaz%d" % nr, zywe); wlaz.position = Vector3(g.pl.wlaz.x, 0, g.pl.wlaz.y); drzwi = []; for i in 2: var q := siatka("drzwi%d" % nr, wlaz); q.position = g.pl.drzwi[i]; q.rotation.y = PI * i; drzwi.append(q)
	if g.samolot: samolot = nowy_samolot()
	swiatlo("day" if nr < 0 else "noon", 1); zdarzenia()
	if zapis: if g.stoi: banerek(tr("Zapis %d") % (pr.slot + 1), "Leć dalej")
	if zapis: if not g.stoi: stan = Stan.PAUZA
func banerek(a: String, b := "") -> void: baner = [a, b]; baner_t = 3.2
func komunikat(t: String) -> void: dymek = tr(t); dymek_t = 1.6
func zapisz_misje(i := -1) -> bool:
	if g == null or not g.moze_zapisac(): return false
	if i < 0: i = pr.slot
	var b := g.zapis(); if pr.sloty[i] == null: pr.sloty[i] = {}
	pr.slot = i; pr.sloty[i].bieg = b; var ok := pr.zapisz(); komunikat("Zapisano grę" if ok else "Nie udało się zapisać"); return ok
func auto_zapis() -> void: if pr.opcje.zapis == "auto": zapisz_misje()
func pauza() -> void: if stan == Stan.GRA and g.faza <= Zasady.Faza.WYBOR: auto_zapis(); g.bank(); pr.zapisz(); stan = Stan.PAUZA if g.faza == Zasady.Faza.GRA else stan
func rekord() -> void: rekordowo = g != null and not g.kampania and g.punkty > pr.rekord; if rekordowo: pr.rekord = g.punkty
func menu() -> void:
	if g: g.bank(); rekord(); pr.zapisz()
	czysc(); g = null; stan = Stan.MENU; pokaz_swiat(0); swiatlo("day", 1); ekran.zamknij()
func koniec() -> void: # wygrana albo porażka: misja w toku znika z zapisu
	stan = Stan.KONIEC; g.bank(); rekord(); if g.kampania and pr.sloty[pr.slot] and (g.faza == Zasady.Faza.WYGRANA or pr.opcje.zapis == "auto"): pr.sloty[pr.slot].bieg = null
	pr.zapisz()
func wczytaj(i: int) -> void:
	var q = pr.sloty[i]; if q == null: return
	pr.slot = i; var b = pr.bieg(i); pr.uzyj(b if b else q)
	if b: zacznij(int(b.misja), b)
	else: menu(); pr.zapisz(); ekran.mapa(mini(pr.ukonczone, 3))
func nowa_gra(i: int) -> void: pr.nowa(i); menu(); ekran.mapa(0)
func atak() -> void:
	if stan != Stan.GRA or g.faza != Zasady.Faza.GRA: return
	g.bank()
	if not g.atak_gotowy():
		if g.martwy <= 0: banerek("Okręt przeładowuje" if g.cd_ataku > 0 else "Za mało punktów", tr("Gotowy za %d s") % ceili(g.cd_ataku) if g.cd_ataku > 0 else tr("Atak kosztuje %s pkt, masz %s") % [Profil.nf(Zasady.ATAK), Profil.nf(pr.stat.pkt)])
		dzwieki.graj("click", .25, .7); return
	stan = Stan.ATAK; dzwieki.graj("ping", .18); var c: Zasady.Wrog = g.namiar if g.namiar and not g.namiar.k.lata else null; var bd := 45.0
	if c == null: for w in g.wrogowie: if not w.k.lata and g.widac(w): var q := Vector2(w.x - g.x, w.z - g.z).length(); if q < bd: bd = q; c = w
	g.wskaz_atak(c.x if c else g.x, c.z if c else g.z)
func wskaz(p: Vector2) -> void: # palec na ekranie -> miejsce na ziemi
	var o := kamera.project_ray_origin(p); var k := kamera.project_ray_normal(p); var q := o + k * ((1 - o.y) / k.y); g.wskaz_atak(clampf(q.x, -128, 128), clampf(q.z, -410, 166))
func odpal() -> void: if not g.atak_za_slaby(): g.odpal_atak(); pr.zapisz(); stan = Stan.GRA
func wibruj(ms: float) -> void: if pr.opcje.wibracje and OS.has_feature("mobile"): Input.vibrate_handheld(int(ms))

func _notification(co: int) -> void:
	if co == NOTIFICATION_WM_GO_BACK_REQUEST: wstecz()
	if co == NOTIFICATION_APPLICATION_PAUSED or co == NOTIFICATION_WM_CLOSE_REQUEST: if pr: pauza(); pr.zapisz()
	if co == NOTIFICATION_APPLICATION_RESUMED and ekran: ekran.akt.sprawdz(20)
func wstecz() -> void:
	if ekran.wstecz(): return
	match stan:
		Stan.LOGO: logo_t = 99
		Stan.GRA: if g.faza == Zasady.Faza.WYBOR: g.wybierz()
		else: pauza()
		Stan.PAUZA, Stan.MAPA, Stan.ATAK: stan = Stan.GRA
		Stan.KONIEC: menu()
		Stan.MENU: pr.zapisz(); get_tree().quit()

func _process(dt: float) -> void:
	klatek += 1; wolno += dt
	if klatek >= 70:
		fps = roundi(klatek / wolno); if pr.opcje.grafika == "auto" and stan == Stan.GRA and fps < 40: # słabszy telefon: najpierw niższa rozdzielczość 3D, potem bez wygładzania i cieni
			if skala > .72: skala = maxf(.7, skala - .15); get_viewport().scaling_3d_scale = skala; get_viewport().msaa_3d = Viewport.MSAA_DISABLED; prosty_teren()
			elif fps < 24: slonce.shadow_enabled = false
		klatek = 0; wolno = 0
	klatka(minf(dt, .1))

func klatka(dt: float) -> void:
	if stan == Stan.LOGO: logo_t += dt; if logo_t > 4.6: stan = Stan.MENU; wejscie = 0; ekran.akt.sprawdz(0)
	var gra := stan == Stan.GRA and g != null and g.faza == Zasady.Faza.GRA
	if gra:
		ekran.sterowanie(g); var n := maxi(1, ceili(dt * 55))
		for i in n: g.krok(dt / n); zdarzenia()
		if g.faza >= Zasady.Faza.WYGRANA: koniec()
		if g.faza == Zasady.Faza.WYBOR: auto_zapis()
		if g.faza != Zasady.Faza.WYGRANA and g.faza != Zasady.Faza.PRZEGRANA: g.czas = g.czas
	var id: String = pr.stat.smiglowiec if g == null else g.s.id; if id != smig_id: zmien_smiglowiec(id)
	var rusza := stan in [Stan.GRA, Stan.KONIEC, Stan.MENU, Stan.LOGO]; var ruch := dt if rusza else 0.0; fala += ruch; m_bryla.set_shader_parameter("czas", fala); m_bryla.set_shader_parameter("smig", smig.global_position if smig and smig.visible else Vector3(0, -99, 0)); if m_teren: m_teren.set_shader_parameter("czas", fala)
	woda.set_shader_parameter("czas", fala); radar_o.rotation.y += ruch * 1.4; swiatlo(pora, 1 - exp(-ruch * .25))
	if g == null: lobby(dt)
	else:
		smig.position = Vector3(g.x, g.y + (0.0 if g.stoi else sin(g.czas * 2) * .12), g.z); smig.rotation = Vector3(0, g.yaw, 0); przechyl.basis = Basis(Vector3.RIGHT, g.pitch) * Basis(Vector3.BACK, g.roll); if dzialko: dzialko.basis = Basis(Vector3.RIGHT, g.dz_pitch) * Basis(Vector3.UP, g.dz_yaw)
		smig.visible = not g.rozbity; krec((.45 if g.martwy > 0 else g.obroty) * ruch); ustaw(ruch); dzwieki.silnik(.35 + .65 * g.obroty if gra and not g.rozbity else 0.0, (.55 + .45 * g.obroty) * g.s.ton * (1 + minf(1, Vector2(g.vx, g.vz).length() / g.s.predkosc) * .06), dt)
	var w_lobby := g == null or stan == Stan.KONIEC; dzwieki.ustaw_muzyke("" if stan == Stan.LOGO or w_lobby and wejscie < 3.7 and g == null else "lobby" if w_lobby else "game", stan in [Stan.PAUZA, Stan.MAPA], dt)
	efekty.krok(ruch); if rusza: baner_t -= dt; for i in range(napisy.size() - 1, -1, -1): napisy[i][2] += dt; if napisy[i][2] > 1: napisy.remove_at(i)
	dymek_t -= dt; kamera_za(dt); pokazy(dt); ekran.queue_redraw()

func lobby(dt: float) -> void: # przylot z lewej łukiem nad wodą, potem tytuł, na końcu wysuwa się menu
	var L := d.ladowisko; var t := wejscie - .5; smig.visible = stan == Stan.MENU; if stan != Stan.MENU: dzwieki.silnik(0, .8, dt); return
	wejscie += dt; var u := clampf(t / 3.3, 0, 1); var k := pow(1 - u, 2.1); var w := clampf((t - 2.3) / 1.9, 0, 1); var e := w * w * (3 - 2 * w); var luk := 13 * k * sin(u * PI * .9 + .5); var p := Vector3(L.x - 46 * k - luk * .7, L.y + 7.5 * (1 - e), L.z + 46 * k - luk * .7); var obr := 1 - .7 * clampf((t - 4.4) / 1.2, 0, 1)
	var v := (p - poprz) / maxf(dt, .001) if t > 0 and t < 5.7 else Vector3.ZERO; poprz = p; var yaw := PI * .75 + .5 * k; smig.position = p; smig.rotation = Vector3(0, yaw, 0); var sn := sin(yaw); var cs := cos(yaw); przechyl.rotation.x = Zasady.damp(przechyl.rotation.x, clampf((v.x * sn + v.z * cs) * .012, -.3, .3), 5, dt); przechyl.rotation.z = Zasady.damp(przechyl.rotation.z, clampf(-(v.x * cs - v.z * sn) * .015, -.35, .35), 5, dt); krec(obr * dt)
	if w > .35 and w < 1 and randf() < dt * 46: var a := randf() * TAU; efekty.para(Vector3(p.x + cos(a) * 2.5, L.y + .2, p.z + sin(a) * 2.5), .6)
	var dal := Vector2(p.x - L.x, p.z - L.z).length(); dzwieki.silnik(1.2 * pow(clampf(1 - dal / 78, 0, 1), 1.4) * 1.15 * clampf((obr - .3) / .35, 0, 1), (.55 + .45 * obr) * d.smiglowiec(smig_id).ton * (1 + .13 * minf(1, dal / 40)), dt)
	if w >= 1 and not slychac[0]: slychac[0] = true; dzwieki.graj("siada", .4)
	if t > 3.7 and not slychac[1]: slychac[1] = true; dzwieki.graj("tytul", .35)
func pomin_wejscie() -> void: if wejscie < 6.3: wejscie = maxf(wejscie, 6.3); slychac = [true, true]

func kamera_za(dt: float) -> void:
	var a := proporcje(); var chce := maxf(32, 27 / a) / 2; var cel := punkt_menu()
	if g: chce *= ZOOM[clampi(pr.opcje.widok, 1, 3) - 1]; var k: float = minf(1.2, g.wstrzas) ** 2 * 1.1 * pr.opcje.wstrzas * (0.0 if stan == Stan.PAUZA else 1.0); cel = Vector3(g.x + g.vx * .16, 4 + clampf(g.y - 9, -4, 8) * .5, g.z + g.vz * .16) + Vector3(randf_range(-k, k), randf_range(-k, k), randf_range(-k, k))
	punkt = punkt.lerp(cel, 1 - exp(-9 * dt)); polowa = lerpf(polowa, chce, 1 - exp(-9 * dt)); kamera.size = polowa * 2; var odl := 60 + polowa * 1.7; kamera.position = punkt + KIER * odl; slonce.directional_shadow_max_distance = odl + polowa * 2.1 + 6

func zmien_smiglowiec(id: String) -> void:
	if smig: smig.queue_free()
	smig_id = id; smig = Node3D.new(); zywe.add_child(smig); var o := zbuduj(d, id, smig, mat); przechyl = o[0]; wirnik = o[1]; ogon = o[2]; dzialko = o[3]; podwozie = przechyl.get_node_or_null("Podwozie")
static func zbuduj(dane: Dane, id: String, rodzic: Node3D, m: Material) -> Array:
	var c := dane.smiglowiec(id); var p := Node3D.new(); rodzic.add_child(p); var r := [p]; var k := MeshInstance3D.new(); k.mesh = load("res://grafika/h_%s.res" % id); k.material_override = m; p.add_child(k); szyby("h_" + id, k)
	if ResourceLoader.exists("res://grafika/h_%s_p.res" % id): var pw := MeshInstance3D.new(); pw.name = "Podwozie"; pw.mesh = load("res://grafika/h_%s_p.res" % id); pw.material_override = m; p.add_child(pw) # chowane w locie
	for i in 3:
		var n: String = "h_" + id + ["_r", "_t", "_g"][i]; if not ResourceLoader.exists("res://grafika/%s.res" % n): r.append(null); continue
		var q := MeshInstance3D.new(); q.mesh = load("res://grafika/%s.res" % n); q.material_override = m; q.position = c.osie[i]; p.add_child(q); r.append(q)
	return r
func krec(o: float) -> void:
	if podwozie: var u := smoothstep(6.2, 8.6, smig.position.y); podwozie.position.y = u * .45; podwozie.scale = Vector3(1 - u * .3, 1 - u * .3, 1); podwozie.visible = u < .98 # pokład lądowiska jest na 5.36
	obrot += o; wirnik.rotation.y = obrot * 31; ogon.rotation.x = obrot * 40
func pokazy(dt: float) -> void: # miniatury śmigłowców na kartach wyboru
	var on := g != null and stan == Stan.GRA and g.faza == Zasady.Faza.WYBOR
	if on and pokaz == null: pokaz = Pokaz.new(); pokaz.d = d; add_child(pokaz)
	elif not on and pokaz: pokaz.queue_free(); pokaz = null
	if pokaz: pokaz.krok(dt)

func zdarzenia() -> void:
	for e in g.zdarzenia:
		var p: Vector3 = e[1]; var k: float = e[2]; var q := Vector2(p.x - g.x, p.z - g.z).length(); var b := clampf(1 - q / 90, 0, 1)
		match e[0]:
			Zasady.Fx.WYBUCH: if q < 90: efekty.wybuch(p, k); dzwieki.graj(e[3] if e[3] else "boom", (.31 if e[3] else minf(.425, .2 * k + .1)) * b, 1.0 if e[3] else .75 if k > 1.5 else 1.4 if k < .7 else 1.0); g.wstrzas = maxf(g.wstrzas, clampf(k * .75 - q * .012, 0, 1.2))
			Zasady.Fx.KURZ: if q < 80: efekty.kurz(p, k)
			Zasady.Fx.PLUSK: efekty.plusk(p, k)
			Zasady.Fx.PYL: if q < 80: efekty.pyl(p, k)
			Zasady.Fx.LUSKA: efekty.luska(p, k)
			Zasady.Fx.SMUGA: if q < 90: efekty.smuga(p, k)
			Zasady.Fx.DYM: if q < 80: efekty.dymek(p, k)
			Zasady.Fx.OGIEN: if q < 80: efekty.ognik(p, k)
			Zasady.Fx.PARA: if q < 80: efekty.para(p, k)
			Zasady.Fx.ISKRY: efekty.iskry(p, k)
			Zasady.Fx.BLYSK: efekty.blysk(p, k)
			Zasady.Fx.SLAD: efekty.slad(p, k)
			Zasady.Fx.STRZAL: dzwieki.graj("cannon" if k > 0 else "gun", .2)
			Zasady.Fx.RAKIETA: dzwieki.graj("rocket", .4 * b * minf(1, k))
			Zasady.Fx.SALWA: dzwieki.graj("rocket", .25 * b, 1.3)
			Zasady.Fx.CZOLG: dzwieki.graj("shell", .4 * b)
			Zasady.Fx.WROG: dzwieki.graj("foe", .16 * b)
			Zasady.Fx.DZIALKO: dzwieki.graj("ciws", .14 * b)
			Zasady.Fx.PING: dzwieki.graj("ping", .18, .7 if k > 1 else 1.0)
			Zasady.Fx.DOBRZE: dzwieki.graj("good", .4)
			Zasady.Fx.KLIK: dzwieki.graj("click", .35 if k > 1 else .15)
			Zasady.Fx.ALARM: dzwieki.graj("alarm", .3)
			Zasady.Fx.LASER_LADUJ: dzwieki.graj("laser_l", .3)
			Zasady.Fx.LASER: dzwieki.graj("laser", .4)
			Zasady.Fx.SILNIK: dzwieki.graj("odrzut", (.45 if k > 1 else .2) * b, 1.2 if k > 1 else .8)
			Zasady.Fx.SWIATLO: swiatlo(e[3], 1) if k > 0 else swiatlo(e[3], 0)
			Zasady.Fx.ZAPIS: auto_zapis()
			Zasady.Fx.WIBRUJ: wibruj(k)
			Zasady.Fx.NAPIS: napisy.append([p, e[3], 0.0])
			Zasady.Fx.BANER: banerek(e[3], e[4])
	g.zdarzenia.clear()

# ---------- obiekty na scenie ----------
var m_plomien: Array = [] # osłona i rdzeń płomienia z dyszy F-35
func nowy_plomien(r: Node3D) -> Node3D: # wzdłuż osi obróconej dyszy z narzedzia/f35.gd
	var o := Basis(Vector3.RIGHT, -1.36); var k := Node3D.new(); r.add_child(k); k.position = Vector3(0, -.55, -7.25) + o * Vector3(0, 0, -.85); k.basis = Basis(Quaternion(Vector3.DOWN, o * Vector3.FORWARD))
	if m_plomien.is_empty(): for i in 2: var t := Efekty.material("plomien"); t.set_shader_parameter("rdzen", float(i)); t.render_priority = 5 + i; m_plomien.append(t)
	for i in 2: var w := MeshInstance3D.new(); var c := CylinderMesh.new(); c.height = [5.6, 3.8][i]; c.top_radius = [.64, .42][i]; c.bottom_radius = [.2, .06][i]; c.radial_segments = 16; c.rings = 10; c.cap_top = false; c.cap_bottom = false; w.mesh = c; w.position.y = -c.height / 2; w.material_override = m_plomien[i]; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; k.add_child(w)
	return k
func model(w: Zasady.Wrog) -> Model:
	if modele.has(w.id): return modele[w.id]
	var m := Model.new(); m.korzen = Node3D.new(); zywe.add_child(m.korzen); m.kadlub = siatka("f_" + w.k.id, m.korzen); if jest("f_%s_t" % w.k.id): m.wieza = siatka("f_%s_t" % w.k.id, m.korzen); m.wieza.position = w.k.wieza
	if w.k.klapa: for i in 2: var q := siatka("lid", m.korzen); q.position.y = 1.46; q.rotation.y = PI * i; m.czesci.append(q)
	if w.k.id == "f35": m.plomien = nowy_plomien(m.korzen)
	if w.k.kolos: for r in Zasady.WIRNIKI: var q := siatka("rotor4", m.korzen); q.position = Vector3(r.x, 1.15, r.y); m.czesci.append(q)
	if w.k.behemot: for r in [[3.7, 4, "subgun"], [-3.7, 4, "subgun"], [3.7, -3.9, "subpod"], [-3.7, -3.9, "subpod"]]: var q := siatka(r[2], m.korzen); q.position = Vector3(r[0], 2.75, r[1]); m.czesci.append(q)
	modele[w.id] = m; return m
func w_zasiegu(a: float, b: float) -> bool: return absf(a - g.x) + absf(b - g.z) < 105 * maxf(1, polowa / 16)

func ustaw(dt: float) -> void:
	for i in 4: var m: Zasady.Dzialko = g.dzialka[i]; ciws[i][0].rotation.y = PI / 2 + m.yaw; ciws[i][1].rotation.x = m.pitch
	var sw := {}; for l in laser: l.visible = false
	for t in m_plomien: t.set_shader_parameter("czas", fmod(g.czas, 200.0))
	for w in g.wrogowie:
		sw[w.id] = 1; var m := model(w); m.korzen.visible = w_zasiegu(w.x, w.z) and not ((w.k.kolos or w.k.behemot) and w.up <= 0); if not m.korzen.visible: continue
		m.korzen.position = Vector3(w.x, w.y, w.z); m.korzen.rotation = Vector3(w.pitch, w.yaw, w.roll); m.korzen.scale = Vector3.ONE * w.k.skala; if m.wieza: m.wieza.rotation.y = w.wieza
		if w.k.klapa: for i in 2: m.czesci[i].position.x = (-1 if i else 1) * minf(1, w.up * 2) * 1.5
		if w.k.klapa: m.wieza.visible = w.up > .15; m.wieza.position.y = w.k.wieza.y - 2.5 * (1 - clampf((w.up - .3) / .7, 0, 1))
		if w.k.kolos: for i in 4: m.czesci[i].visible = i > 3 - w.wirniki; m.czesci[i].rotation.y = w.wieza * (1 if i & 1 else -1)
		if w.k.behemot:
			for q in m.czesci: q.rotation.y = w.podwieza
			if w.wiazka: for i in 2: var l: MeshInstance3D = laser[i]; var gr := (.05 + .03 * sin(g.czas * 40) if w.wiazka == 1 else .55 + .12 * sin(g.czas * 50)) * (2.6 if i == 0 else 1.1); l.visible = true; l.transform = Transform3D(Basis.looking_at(-w.ld, Vector3.UP).scaled_local(Vector3(gr, gr, 40)), w.lufa + w.ld * 32)
	for w in g.wraki:
		sw[w.id] = 1; var m := model(w)
		if not m.padl:
			m.padl = true; if m.plomien: m.plomien.visible = false
			m.korzen.scale = Vector3.ONE * w.k.skala; if w.uwolniony: m.kadlub.mesh = load(plik("camp_open"))
			else:
				if w.k.id != "lodz": for q in [m.kadlub, m.wieza] + m.czesci: if q: q.material_override = mat_wrak; for c in q.get_children(): c.material_override = mat_wrak
				if m.wieza and not w.k.lata: m.wieza.rotation.z = randf_range(-.5, .5); m.wieza.position.y -= .15
				if w.k.staly and w.k.id != "aa" and w.k.id != "flak": m.korzen.scale.y = .42
		m.korzen.visible = w_zasiegu(w.x, w.z); m.korzen.position = Vector3(w.x, w.y, w.z); if not w.k.staly or w.spada: m.korzen.rotation = Vector3(w.pitch, w.yaw, w.roll)
		else: m.korzen.rotation.y = w.yaw
	for k in modele.keys(): if not sw.has(k): modele[k].korzen.queue_free(); modele.erase(k)
	if wlaz: for q in drzwi: q.scale.x = maxf(.04, 1 - g.wlaz * .96)
	if samolot: var p := g.samolot; samolot.visible = p.st != 7; samolot.position = Vector3(p.x, p.y, p.z); samolot.rotation = Vector3(-p.pitch, p.yaw, 0); ozyw_samolot(p, dt)
	var sa := {}
	for i in g.rzeczy:
		sa[i.id] = 1; if not rzeczy.has(i.id): rzeczy[i.id] = siatka("i_" + i.rodzaj, zywe)
		var q: Node3D = rzeczy[i.id]; q.visible = w_zasiegu(i.x, i.z); q.position = Vector3(i.x, i.y, i.z); if i != g.lina: q.rotation.y = g.czas * .6
	for k in rzeczy.keys(): if not sa.has(k): rzeczy[k].queue_free(); rzeczy.erase(k)
	var ns := 0; var nr := 0; var puff := dt > 0 and g.czas > puff_t; if puff: puff_t = g.czas + .022
	for q in g.pociski:
		if q.czekaj > 0: continue
		var kier := q.v.normalized(); var b := Basis.looking_at(-kier, Vector3.UP if absf(kier.y) < .99 else Vector3.RIGHT)
		if q.rodzaj in [Zasady.P.LEKKA, Zasady.P.CIEZKA, Zasady.P.SALWOWA, Zasady.P.PRZECIWLOTNICZA, Zasady.P.NABRZEZNA, Zasady.P.OKRETOWA]:
			if nr < 80: rakiety.set_instance_transform(nr, Transform3D(b, q.p)); rakiety.set_instance_color(nr, Color.WHITE); nr += 1
			if puff and absf(q.p.x - g.x) + absf(q.p.z - g.z) < 90: efekty.smuga(q.p, .7 if q.rodzaj == Zasady.P.LEKKA or q.rodzaj == Zasady.P.SALWOWA else 1.2)
		elif ns < 260:
			# długość smugi zależy od prędkości; nasze pociski świecą na czerwono, wroga na bursztynowo
			var dl := q.v.length() * .021; var r := Vector3(.17, .17, dl * .65); var c := Color(1, .1, .03)
			if q.rodzaj == Zasady.P.SERIA: r = Vector3(.21, .21, dl * .85); c = Color(1, .58, .02)
			elif q.rodzaj == Zasady.P.CZOLGOWY: r = Vector3(.34, .34, dl * .95); c = Color(1, .5, .02)
			elif q.duzy: r = Vector3(.25, .25, dl * .75); c = Color(1, .12, .03)
			elif not q.smugowy: r = Vector3(.07, .07, dl * .65); c = Color(.35, .2, .12, .6)
			if q.odbity: r *= Vector3(.7, .7, 1.2); c.a = minf(1, q.t * 3)
			smugi.set_instance_transform(ns, Transform3D(b.scaled_local(r), q.p)); smugi.set_instance_color(ns, c); ns += 1
	smugi.visible_instance_count = ns; rakiety.visible_instance_count = nr; if puff: for f in g.flary: efekty.blysk(f.p, .7); efekty.smuga(f.p, .7)
	lina.visible = g.lina != null; if g.lina: var a := Vector3(g.x, g.y - .6, g.z); var b := Vector3(g.lina.x, g.lina.y + 1, g.lina.z); var v := a - b; lina.position = (a + b) / 2; lina.basis = Basis(Quaternion(Vector3.UP, v.normalized())).scaled_local(Vector3(1, maxf(.2, v.length()), 1))
	celownik.visible = stan == Stan.ATAK; celownik.position = Vector3(g.a_x, .6, g.a_z)
