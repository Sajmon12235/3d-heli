shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float d = length(q + 0.12 * sin(q.yx * 6.0));
	ALBEDO = vec3(0.045, 0.02, 0.012);
	ALPHA = 0.62 * (1.0 - smoothstep(0.35, 1.0, d));
}
