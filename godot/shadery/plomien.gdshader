shader_type spatial;
// Płomień z dyszy: UV.y biegnie od dyszy (0) do czubka (1), brzegi miękkie, rdzeń z jaśniejszymi pierścieniami
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
uniform float czas = 0.0;
uniform float rdzen = 0.0;
void vertex() {
	float u = UV.y * 2.0; float m = sin(czas * 47.0 + u * 9.0) * 0.5 + sin(czas * 31.0 - u * 15.0) * 0.5;
	VERTEX.xz *= 1.0 + m * 0.1 * u; VERTEX.y += (0.5 + 0.5 * sin(czas * 39.0)) * u * u * 0.6;
	VERTEX.x += sin(czas * 23.0 + u * 6.0) * 0.07 * u;
}
void fragment() {
	vec3 v = PROJECTION_MATRIX[3][3] > 0.5 ? vec3(0.0, 0.0, 1.0) : VIEW;
	float srodek = clamp(dot(normalize(NORMAL), v), 0.0, 1.0); float u = UV.y * 2.0; // bok walca zajmuje w UV połowę wysokości
	float smugi = 0.85 + 0.15 * sin(u * 26.0 - czas * 60.0);
	vec3 zar = mix(vec3(1.0, 0.72, 0.25), vec3(1.0, 0.26, 0.04), smoothstep(0.0, 0.75, u));
	float a = pow(srodek, 0.9) * (1.0 - smoothstep(0.35, 1.0, u)) * smugi * 1.25;
	float p = 0.6 + 0.4 * cos(u * 22.0 - 0.6); vec3 jasny = mix(vec3(0.75, 0.86, 1.0), vec3(1.0, 0.9, 0.55), smoothstep(0.0, 0.5, u));
	float b = pow(srodek, 1.3) * (1.0 - smoothstep(0.4, 1.0, u)) * p * 1.2;
	vec3 k = mix(zar, jasny, rdzen);
	ALBEDO = OUTPUT_IS_SRGB ? k : pow(k, vec3(2.2)); ALPHA = clamp(mix(a, b, rdzen), 0.0, 1.0);
}
