shader_type spatial;
// Przezroczysta szyba (widać załogę): odbicie nieba mocniejsze przy ostrym kącie i błysk słońca
render_mode cull_back, depth_draw_never, specular_schlick_ggx;
uniform vec3 wnetrze : source_color = vec3(0.05, 0.1, 0.12);
uniform vec3 zenit : source_color = vec3(0.24, 0.46, 0.6);
uniform vec3 horyzont : source_color = vec3(0.86, 0.93, 0.95);
uniform vec3 ziemia : source_color = vec3(0.2, 0.2, 0.17);
void fragment() {
	vec3 v = PROJECTION_MATRIX[3][3] > 0.5 ? vec3(0.0, 0.0, 1.0) : VIEW;
	vec3 n = normalize(NORMAL); if (dot(n, v) < 0.0) n = -n;
	vec3 r = normalize((INV_VIEW_MATRIX * vec4(reflect(-v, n), 0.0)).xyz);
	float chmury = smoothstep(0.25, 0.75, 0.5 + 0.3 * sin(r.x * 5.0 + r.z * 3.0) + 0.2 * sin(r.z * 9.0 - r.x * 4.0 + 1.7));
	vec3 niebo = mix(horyzont, zenit, smoothstep(0.0, 0.7, r.y)); niebo = mix(niebo, horyzont, chmury * 0.45 * smoothstep(0.05, 0.4, r.y));
	niebo = mix(ziemia, niebo, smoothstep(-0.12, 0.06, r.y));
	float f = 0.27 + 0.73 * pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 2.6);
	ALBEDO = mix(wnetrze, niebo, clamp(f * 1.5, 0.0, 1.0)); ALPHA = clamp(0.2 + f * 0.75, 0.0, 0.92); ROUGHNESS = 0.12; SPECULAR = 0.7; METALLIC = 0.0;
}
