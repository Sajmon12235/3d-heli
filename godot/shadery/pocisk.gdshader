shader_type spatial;
// Pocisk smugowy: biały rdzeń z przodu, kolorowa poświata i gasnący ogon. Zwykłe mieszanie, żeby kolor był czysty także na jasnym piasku.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
void fragment() {
	float bok = 1.0 - abs(UV.x * 2.0 - 1.0);
	float u = UV.y; // 1 to przód
	float czolo = 1.0 - smoothstep(0.93, 1.0, u);
	float ksztalt = smoothstep(0.0, 0.55, bok) * smoothstep(0.0, 0.8, u) * czolo;
	float rdzen = smoothstep(0.55, 0.95, bok) * smoothstep(0.45, 0.8, u) * czolo;
	ALBEDO = mix(COLOR.rgb, vec3(1.0, 0.97, 0.88), rdzen * 0.9);
	ALPHA = clamp(ksztalt * COLOR.a, 0.0, 1.0);
}
