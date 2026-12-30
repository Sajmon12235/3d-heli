class_name Dzwieki
extends Node
var klipy := {}; var kanaly: Array[AudioStreamPlayer] = []; var nast := 0; var wirnik: AudioStreamPlayer; var muzyka: AudioStreamPlayer; var utwor := ""; var ostatnio := {}; var wlaczone := true; var z_muzyka := true
func _ready() -> void:
	for n in ["boom", "cannon0", "cannon1", "cannon2", "click", "foe", "good", "gun", "ping", "rocket", "shell"]: klipy[n] = load("res://dzwieki/%s.wav" % n)
	for i in 14: var a := AudioStreamPlayer.new(); add_child(a); kanaly.append(a)
	var r: AudioStreamWAV = load("res://dzwieki/rotor.wav").duplicate(); r.loop_mode = AudioStreamWAV.LOOP_FORWARD; r.loop_begin = 0; r.loop_end = int(r.get_length() * r.mix_rate)
	wirnik = AudioStreamPlayer.new(); wirnik.stream = r; wirnik.volume_linear = 0; add_child(wirnik); wirnik.play(); muzyka = AudioStreamPlayer.new(); add_child(muzyka)
func graj(n: String, glos: float, ton := 1.0) -> void:
	var t := Time.get_ticks_msec(); if glos < .01 or t - ostatnio.get(n, -99) < 28: return
	ostatnio[n] = t; if n == "cannon": n += str(randi() % 3)
	var a := kanaly[nast]; nast = (nast + 1) % kanaly.size(); a.stream = klipy[n]; a.volume_linear = glos; a.pitch_scale = ton * randf_range(.96, 1.04); a.play()
func silnik(glos: float, ton: float, dt: float) -> void: wirnik.volume_linear = move_toward(wirnik.volume_linear, glos, dt); wirnik.pitch_scale = lerpf(wirnik.pitch_scale, ton, minf(1, dt * 5))
func ustaw_muzyke(n: String, dt: float) -> void:
	if utwor != n: muzyka.volume_linear = move_toward(muzyka.volume_linear, 0, dt * .5); if muzyka.volume_linear <= .001 or not muzyka.playing: utwor = n; var o: AudioStreamOggVorbis = load("res://dzwieki/muzyka_%s.ogg" % n); o.loop = true; muzyka.stream = o; muzyka.volume_linear = 0; muzyka.play()
	else: muzyka.volume_linear = move_toward(muzyka.volume_linear, .1 if z_muzyka else 0.0, dt * .1) # standardowo cicho, jak 2 z 10 w Heli Attack
func przelacz() -> void: wlaczone = not wlaczone; AudioServer.set_bus_mute(0, not wlaczone)
