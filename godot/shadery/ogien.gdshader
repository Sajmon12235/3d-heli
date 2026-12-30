shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
#include "czastki.gdshaderinc"
void fragment() {
	float a = 1.0 - smoothstep(0.0, 1.0, length(obrot));
	ALBEDO = mix(COLOR.rgb, vec3(1.0, 0.95, 0.75), a * a * 0.6 * (1.0 - wiek)) * a;
	ALPHA = COLOR.a * (1.0 - wiek) * (1.0 - wiek * 0.5);
}
