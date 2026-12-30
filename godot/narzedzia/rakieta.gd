extends "res://narzedzia/wrogowie.gd"
# Rakieta balistyczna z ataku na lotniskowiec: grafika/f_balist.res, dziób w +z. godot --headless --path godot -s narzedzia/rakieta.gd
func _init() -> void:
	var B := "d9dacd"; var O := "66704a"; var C := "b0392a"; var D := "24282a"
	toczone([[3.6, .001, C], [3.2, .13, C], [2.6, .28, C], [1.9, .41, C], [1.86, .42, "e3b23c"], [1.7, .43, "e3b23c"], [1.68, .44, B], [.2, .47, B], [.18, .5, D], [.05, .5, D], [.03, .47, O], [-2.5, .47, O], [-2.75, .54, O], [-3.0, .5, D], [-3.05, .34, D], [-2.8, .001, D]], Vector3.ZERO, 14)
	for i in 4:
		var b := Basis(Vector3.BACK, PI / 4 + i * PI / 2); klocek(b * Vector3(.82, 0, -2.45), Vector3(.8, .07, 1.0), O, b); klocek(b * Vector3(1.16, 0, -2.6), Vector3(.14, .1, .8), C, b); klocek(b * Vector3(.6, 0, 1.2), Vector3(.36, .05, .4), D, b)
		pret(b * Vector3(.49, .1, 1.5), b * Vector3(.49, .1, -2.3), .025, D, 4)
	zapisz("f_balist"); quit()
