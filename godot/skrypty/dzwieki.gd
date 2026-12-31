class_name Dzwieki
extends Node
const WARIANTY := {"cannon": 3, "wybuch": 3, "wybuch_d": 2, "wybuch_p": 2}
var klipy := {}; var kanaly: Array[AudioStreamPlayer] = []; var dlugie: Array[AudioStreamPlayer] = []; var wirnik: AudioStreamPlayer; var muzyka: AudioStreamPlayer; var utwor := ""; var ostatnio := {}; var o: Dictionary
func _ready() -> void:
	for n in ["boom", "cannon0", "cannon1", "cannon2", "click", "foe", "good", "gun", "ping", "rocket", "shell", "alarm", "laser_l", "laser", "odrzut", "ciws", "siada", "tytul", "wybuch0", "wybuch1", "wybuch2", "wybuch_d0", "wybuch_d1", "wybuch_p0", "wybuch_p1"]: klipy[n] = load("res://dzwieki/%s.wav" % n)
	var og := AudioEffectHardLimiter.new(); og.ceiling_db = -1.0; AudioServer.add_bus_effect(0, og) # kilka wybuchów naraz nie przesterowuje głośnika
	for i in 28: var a := AudioStreamPlayer.new(); add_child(a); (kanaly if i < 18 else dlugie).append(a) # wybuchy mają osobne kanały, żeby strzały ich nie ucinały
	var r: AudioStreamWAV = load("res://dzwieki/rotor.wav").duplicate(); r.loop_mode = AudioStreamWAV.LOOP_FORWARD; r.loop_begin = 0; r.loop_end = int(r.get_length() * r.mix_rate)
	wirnik = AudioStreamPlayer.new(); wirnik.stream = r; wirnik.volume_linear = 0; add_child(wirnik); wirnik.play(); muzyka = AudioStreamPlayer.new(); add_child(muzyka)
static func gl(v: int) -> float: return pow(v / 10.0, 1.5)
func ustaw(opcje: Dictionary) -> void: o = opcje; AudioServer.set_bus_mute(0, o.wycisz == 1 or o.ogolna == 0); AudioServer.set_bus_volume_db(0, linear_to_db(maxf(.001, gl(o.ogolna) * 1.4)))
func graj(n: String, glos: float, ton := 1.0) -> void:
	glos *= gl(o.strzaly); var t := Time.get_ticks_msec(); if glos < .008 or t - ostatnio.get(n, -99) < 28: return
	ostatnio[n] = t; if WARIANTY.has(n): n += str(randi() % WARIANTY[n])
	var a := wolny(dlugie if n.begins_with("wybuch") or n == "boom" else kanaly); a.stream = klipy[n]; a.volume_linear = glos; a.pitch_scale = ton * randf_range(.96, 1.04); a.play()
func wolny(l: Array[AudioStreamPlayer]) -> AudioStreamPlayer: # wolny kanał, a gdy wszystkie grają, ten najbliżej końca: ucięty dźwięk trzeszczy
	var naj := l[0]; var m := 1e9
	for a in l:
		if not a.playing: return a
		var z := a.stream.get_length() - a.get_playback_position(); if z < m: m = z; naj = a
	return naj
func silnik(glos: float, ton: float, dt: float) -> void: wirnik.volume_linear = move_toward(wirnik.volume_linear, glos * 1.3 * gl(o.silnik), dt); wirnik.pitch_scale = maxf(.05, lerpf(wirnik.pitch_scale, ton, minf(1, dt * 5)))
func ustaw_muzyke(n: String, przycisz: bool, dt: float) -> void:
	var cel := .85 * gl(o.muzyka) * (.45 if przycisz else 1.0)
	if utwor != n:
		muzyka.volume_linear = move_toward(muzyka.volume_linear, 0, dt * .4); if muzyka.volume_linear > .001 and muzyka.playing: return
		utwor = n; if n == "": muzyka.stop(); return
		var s: AudioStreamOggVorbis = load("res://dzwieki/muzyka_%s.ogg" % n); s.loop = true; muzyka.stream = s; muzyka.volume_linear = 0; muzyka.play()
	else: muzyka.volume_linear = move_toward(muzyka.volume_linear, cel, dt * maxf(.1, cel) * 1.5)
