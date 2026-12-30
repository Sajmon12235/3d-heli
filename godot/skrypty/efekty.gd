class_name Efekty
extends Node3D
# Dym, ogień, iskry, błyski światła i ślady na ziemi. Dwa bufory cząstek po 600 sztuk, każdy to jedno wywołanie rysowania.
const ILE := 600
var czas := 0.0; var dym: MultiMesh; var ogien: MultiMesh; var slady: MultiMesh; var mat_dym: ShaderMaterial; var mat_ogien: ShaderMaterial; var nd := 0; var no := 0; var ns := 0
var swiatla: Array[OmniLight3D] = []; var nl := 0

func _ready() -> void:
	mat_dym = material("dym"); mat_ogien = material("ogien"); dym = bufor(mat_dym, ILE, 1); ogien = bufor(mat_ogien, ILE, 2)
	var q := PlaneMesh.new(); q.size = Vector2(2, 2); slady = zrob(q, material("slad"), 48, -1); slady.visible_instance_count = 0
	for i in 3: var l := OmniLight3D.new(); l.light_color = Color(1, .6, .28); l.omni_range = 24; l.shadow_enabled = false; l.visible = false; add_child(l); swiatla.append(l)
static func material(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shadery/%s.gdshader" % n); return m
func bufor(m: Material, n: int, kolej: int) -> MultiMesh: var q := QuadMesh.new(); q.size = Vector2.ONE; var b := zrob(q, m, n, kolej); wyzeruj(b); return b
func zrob(siatka: Mesh, m: Material, n: int, kolej: int) -> MultiMesh:
	var b := MultiMesh.new(); b.transform_format = MultiMesh.TRANSFORM_3D; b.use_colors = true; b.mesh = siatka; b.instance_count = n
	var w := MultiMeshInstance3D.new(); w.multimesh = b; w.material_override = m; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.custom_aabb = AABB(Vector3(-300, -50, -600), Vector3(600, 200, 1000)); w.sorting_offset = kolej * 100; m.render_priority = kolej; add_child(w); return b
func wyzeruj(b: MultiMesh) -> void: for i in b.instance_count: b.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3(-99, .1, 0)), Vector3.ZERO)); b.set_instance_color(i, Color.WHITE)

func d(p: Vector3, v: Vector3, rozmiar: float, wzrost: float, t: float, c: Color) -> void:
	dym.set_instance_transform(nd, Transform3D(Basis(v, Vector3(rozmiar, wzrost, 0), Vector3(czas, t, randf() * TAU)), p)); dym.set_instance_color(nd, c); nd = (nd + 1) % ILE
func o(p: Vector3, v: Vector3, rozmiar: float, wzrost: float, t: float, c: Color, iskra := false) -> void:
	ogien.set_instance_transform(no, Transform3D(Basis(v, Vector3(rozmiar, wzrost, 7.0 if iskra else 0.0), Vector3(czas, t, -99.0 if iskra else randf() * TAU)), p)); ogien.set_instance_color(no, c); no = (no + 1) % ILE
static func kula(gora := true) -> Vector3:
	var v := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()
	return Vector3(v.x, absf(v.y), v.z) if gora else v

func wybuch(p: Vector3, k: float) -> void:
	var n := roundi(8 + 9 * k)
	for i in n: var v := kula(); o(p + v * k * .5, v * randf_range(1.5, 6) * k, randf_range(1.6, 3.4) * k, 1.7, randf_range(.25, .6), Color(1, randf_range(.35, .75), .18, .9))
	for i in roundi(n * .7): var v := kula(false); var g := randf_range(.1, .26); d(p + v * k, Vector3(v.x * 2.5, randf_range(1.5, 5), v.z * 2.5) * sqrt(k), randf_range(1.8, 3.4) * k, 2.0, randf_range(.9, 2.2), Color(g, g * .9, g * .85, .75))
	for i in n: var v := kula(); v.y += .3; o(p, v * randf_range(6, 17) * sqrt(k), randf_range(.16, .3), .3, randf_range(.4, .9), Color(1, .8, .4), true)
	var l := swiatla[nl]; nl = (nl + 1) % 3; l.position = p + Vector3.UP * 3; l.omni_range = 16 + 10 * k; l.light_energy = 5; l.visible = true
func dymek(p: Vector3, k: float) -> void: var g := randf_range(.08, .3); d(p, Vector3(randf_range(-.6, .6), randf_range(1, 2.4), randf_range(-.6, .6)), randf_range(1, 1.8) * k, 2.0, randf_range(.7, 1.4), Color(g + .06, g + .05, g + .04, .42))
func kurz(p: Vector3, k: float) -> void: d(p, Vector3(randf_range(-1.5, 1.5), randf_range(.5, 1.6), randf_range(-1.5, 1.5)), randf_range(.9, 1.8) * k, 2.0, randf_range(.5, 1.1), Color(.78, .47, .22, .4))
func pyl(p: Vector3, k: float) -> void: # słupek pyłu i grudki wyrwane przez pocisk
	d(p, Vector3(randf_range(-.4, .4), randf_range(2.6, 4.2), randf_range(-.4, .4)) * k, 1.0 * k, 2.4, randf_range(.4, .7), Color(.8, .6, .4, .5)); d(p, Vector3(randf_range(-1, 1), .5, randf_range(-1, 1)), 1.3 * k, 1.8, randf_range(.5, .9), Color(.72, .5, .3, .32)); o(p, Vector3.ZERO, 1.5 * k, 1, .05, Color(1, .55, .2))
	for i in 2: var v := kula(); v.y += .8; o(p, v * randf_range(3, 6), .13, .6, randf_range(.2, .4), Color(.75, .5, .3), true)
func luska(p: Vector3, k: float) -> void: o(p, Vector3(randf_range(-1.5, 1.5), randf_range(.5, 1.6), randf_range(-1.5, 1.5)), .13 * k, 1, .55, Color(.85, .6, .22), true)
func plusk(p: Vector3, k: float) -> void: d(p, Vector3(randf_range(-1.5, 1.5), randf_range(.8, 2), randf_range(-1.5, 1.5)), randf_range(.7, 1.4) * k, 1.8, randf_range(.4, .8), Color(.8, .95, .95, .45))
func smuga(p: Vector3, k: float) -> void: d(p, Vector3(0, .3, 0), .8 * k, 1.9, .8, Color(.75, .68, .62, .5)); o(p, Vector3.ZERO, 1.1 * k, 1, .09, Color(1, .6, .25))
func iskry(p: Vector3, k: float) -> void: for i in roundi(4 * k + 2): var v := kula(); v.y += .2; o(p, v * randf_range(3, 9), .2, .4, randf_range(.15, .35), Color(1, .8, .4), true)
func blysk(p: Vector3, k: float) -> void: o(p, Vector3.ZERO, 3.2 * k, 1, .06, Color(1, .8, .45))
func slad(p: Vector3, k: float) -> void: slady.set_instance_transform(ns, Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * k * 1.2), Vector3(p.x, .09 + ns * .0012, p.z))); ns = (ns + 1) % 48; slady.visible_instance_count = maxi(slady.visible_instance_count, ns if ns else 48)
func krok(dt: float) -> void:
	czas += dt; mat_dym.set_shader_parameter("czas", czas); mat_ogien.set_shader_parameter("czas", czas)
	for l in swiatla: if l.visible: l.light_energy -= dt * 16; if l.light_energy <= 0: l.visible = false
func czysc() -> void: czas = 0; wyzeruj(dym); wyzeruj(ogien); slady.visible_instance_count = 0; ns = 0
func ognik(p: Vector3, k: float) -> void: o(p, Vector3(randf_range(-.8, .8), randf_range(1.2, 3), randf_range(-.8, .8)), randf_range(1, 2) * k, .6, randf_range(.3, .7), Color(1, randf_range(.35, .65), .15, .8)); dymek(p, k)
func para(p: Vector3, k: float) -> void: d(p, Vector3(randf_range(-1, 1), randf_range(.6, 2), randf_range(-1, 1)), randf_range(.9, 1.8) * k, 2.2, randf_range(.6, 1.3), Color(.95, .92, .88, .4))
