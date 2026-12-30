shader_type spatial;
// Pocisk smugowy: biały rdzeń z przodu, kolorowa poświata i gasnący ogon. Zwykłe mieszanie, żeby kolor był czysty także na jasnym piasku.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
void fragment() {
	float bok = 1.0 - abs(UV.x * 2.0 - 1.0);
	float u = UV.y; // 1 to przód
	float czolo = 1.0 - smoothstep(0.93, 1.0, u);
	float ksztalt = smoothstep(0.0, 0.3, bok) * smoothstep(0.0, 0.7, u) * czolo;
	float rdzen = smoothstep(0.5, 0.85, bok) * smoothstep(0.35, 0.7, u) * czolo;
	vec3 brzeg = COLOR.rgb * mix(vec3(0.42, 0.09, 0.1), vec3(1.0), smoothstep(0.18, 0.52, bok)); // ciemniejszy, przygaszony brzeg odcina smugę od jasnego tła
	ALBEDO = mix(brzeg, vec3(1.0, 0.97, 0.82), rdzen * 0.95);
	ALPHA = clamp(ksztalt * COLOR.a, 0.0, 1.0);
}
