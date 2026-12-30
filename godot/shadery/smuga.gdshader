shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 barwa : source_color = vec4(1.0);
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float a = (1.0 - smoothstep(0.0, 1.0, abs(q.x))) * (1.0 - smoothstep(0.4, 1.0, abs(q.y)));
	ALBEDO = COLOR.rgb * barwa.rgb * a * 1.6;
	ALPHA = a;
}
