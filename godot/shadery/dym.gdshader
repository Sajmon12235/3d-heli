shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
#include "czastki.gdshaderinc"
void fragment() {
	float d = length(obrot + 0.13 * sin(obrot.yx * 5.0 + vec2(1.3, 4.1)));
	float a = 1.0 - smoothstep(0.25, 1.0, d);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * a * (1.0 - wiek * wiek);
}
