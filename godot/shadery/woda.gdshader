shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform float czas = 0.0;
void vertex() {
	vec3 p = VERTEX;
	float a = p.x * 0.35 + czas * 1.3, b = p.z * 0.45 + czas * 1.1, c = (p.x - p.z) * 0.8 + czas * 2.0;
	VERTEX.y += sin(a) * 0.12 + sin(b) * 0.12 + sin(c) * 0.05;
	NORMAL = normalize(vec3(-(cos(a) * 0.12 + cos(c) * 0.10), 1.0, -(cos(b) * 0.14 - cos(c) * 0.10)));
}
void fragment() {
	ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	ROUGHNESS = 0.28;
	SPECULAR = 0.55;
}
