shader_type spatial;
// Podłoże plansz. Kolor bierze z siatki, a rodzaj z alfy (numer / 16): piasek, trawa, asfalt, woda... Szczegóły dokłada z kafelkowego szumu, więc nie potrzeba dużych tekstur.
render_mode specular_disabled, diffuse_lambert;
uniform sampler2D szum : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mapa : filter_linear_mipmap, repeat_disable; // cienie pod obiektami (R), wydeptanie przy drogach (G)
uniform vec3 plaza : source_color = vec3(0.90, 0.80, 0.60);
uniform vec3 droga : source_color = vec3(0.72, 0.56, 0.38);
uniform float czas = 0.0;
uniform bool prosto = false; // słabszy telefon: mniej odczytów szumu
varying vec3 sw;
varying flat float rodzaj;
void vertex() { sw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; rodzaj = floor(COLOR.a * 16.0 + 0.5); }
vec3 lin(vec3 c) { return OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2)); }
float los(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 p = sw.xz; vec3 k = lin(COLOR.rgb);
	vec4 d = texture(szum, p * 0.115); vec4 m = texture(szum, p * 0.0113 + 0.37); vec4 mp = texture(mapa, (p - vec2(-160.0, -450.0)) / vec2(320.0, 540.0));
	float drob = d.r - 0.5; float plam = m.g - 0.5; float cien = mp.r; vec2 u = UV;
	if (rodzaj < 2.5) { // piasek (1) albo trawa (2); UV.x to bliskość plaży
		float brzeg = smoothstep(0.35, 0.65, u.x + plam * 0.7);
		float fale = 0.0; if (!prosto) fale = texture(szum, vec2(p.x * 0.7 + p.y * 0.7, p.y * 0.7 - p.x * 0.7) * 0.034 + plam * 0.06).a - 0.5;
		vec3 piach = k * (1.0 + plam * 0.42) * (1.0 + drob * 0.28 + fale * 0.15 * smoothstep(-0.22, 0.12, plam));
		if (rodzaj > 1.5) {
			float zdzbla = drob; float lata = -plam; if (!prosto) { zdzbla = texture(szum, p * vec2(0.31, 0.12)).r - 0.5; lata = texture(szum, p * 0.03 + 0.7).g - 0.5; }
			vec3 tr = k * (1.0 + plam * 0.5 + lata * 0.25) * (1.0 + zdzbla * 0.75 + drob * 0.3); tr = mix(tr, tr * vec3(1.2, 1.04, 0.74), smoothstep(0.05, 0.36, lata - plam * 0.4) * 0.6);
			piach = mix(tr, lin(vec3(0.0)) + droga * (1.0 + drob * 0.5), smoothstep(0.62, 1.0, mp.g + plam * 0.9 + drob * 0.35) * 0.55);
		} else piach = mix(piach, droga * (1.0 + drob * 0.3), smoothstep(0.5, 1.1, mp.g + plam * 0.8) * 0.4);
		k = mix(piach, plaza * (1.0 + drob * 0.22 + fale * 0.1 + plam * 0.2), brzeg);
		k *= mix(1.0, 0.62, smoothstep(0.86, 1.0, u.x)); // mokry piasek przy wodzie
	} else if (rodzaj < 3.5 || rodzaj == 12.0) { // asfalt drogi (3) i pasa startowego (12)
		float b = abs(u.x * 2.0 - 1.0); if (rodzaj < 3.5 && b > 0.93 + drob * 0.22) discard;
		float latka = step(0.86, los(floor(p / vec2(5.3, 4.1) + plam))) * 0.1; float rysa = 0.0; if (!prosto) rysa = 1.0 - smoothstep(0.0, 0.16, texture(szum, p * 0.055 + 0.2).b);
		k *= 1.0 + drob * 0.42 + plam * 0.4 - latka; k *= 1.0 - rysa * 0.34 * smoothstep(-0.05, 0.12, m.r - 0.47);
		if (rodzaj < 3.5) { k *= 1.0 - 0.16 * exp(-pow((b - 0.52) / 0.17, 2.0)); k = mix(k, droga, smoothstep(0.72, 1.0, b + drob * 0.5) * 0.45); }
	} else if (rodzaj < 5.5) { // droga gruntowa: koleiny i błoto
		float b = abs(u.x * 2.0 - 1.0); if (b > 0.9 + drob * 0.5) discard;
		float kol = exp(-pow((b - 0.46 + plam * 0.12) / 0.13, 2.0)); k *= 1.0 + drob * 0.6 + plam * 0.5; k *= 1.0 - kol * 0.42;
		k = mix(k, k * vec3(0.5, 0.52, 0.5) + vec3(0.02, 0.035, 0.045), smoothstep(0.12, 0.2, plam + kol * 0.12 - 0.02)); k = mix(k, lin(vec3(0.36, 0.49, 0.22)) * (1.0 + drob), smoothstep(0.35, 0.05, b) * smoothstep(-0.02, 0.16, drob + plam * 0.5) * 0.75);
	} else if (rodzaj < 6.5) { // chodniki i podwórka z płyt
		vec2 q = p / vec2(1.25, 1.25); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = abs(fract(q) - 0.5); float fuga = smoothstep(0.455, 0.49, max(f.x, f.y));
		k *= 1.0 + (los(floor(q)) - 0.5) * 0.17 + drob * 0.22 + plam * 0.42; k *= 1.0 - fuga * 0.24;
		float b = abs(u.x * 2.0 - 1.0); if (u.y >= 0.0) { k = mix(k, lin(vec3(0.80, 0.78, 0.73)), step(0.665, b) * step(b, 0.725)); k *= 1.0 - 0.45 * step(0.64, b) * step(b, 0.672); } // krawężnik i rynsztok
	} else if (rodzaj < 7.5) { // betonowe płyty lotniska
		vec2 q = p / 7.0; vec2 f = abs(fract(q) - 0.5); float fuga = smoothstep(0.487, 0.496, max(f.x, f.y)); k *= 1.0 + (los(floor(q)) - 0.5) * 0.1 + drob * 0.2 + plam * 0.36; k *= 1.0 - fuga * 0.4;
		float plama = texture(szum, p * 0.021 + 0.11).g; k *= 1.0 - 0.16 * smoothstep(0.62, 0.84, plama); float rysa = 1.0 - smoothstep(0.0, 0.1, texture(szum, p * 0.04).b); k *= 1.0 - rysa * 0.2 * step(0.5, m.r);
	} else if (rodzaj < 8.5) { // farba na jezdni
		if (d.r + (m.r - 0.5) * 0.5 < 0.26) discard; k *= 0.9 + drob * 0.35;
	} else if (rodzaj < 9.5) { // woda razem z brzegiem: UV.x 0 na środku, 1 na skraju
		float w = u.x + plam * 0.1 + drob * 0.06; if (w > 0.94) discard;
		float gl = smoothstep(0.7, 0.12, w); vec2 nurt = vec2(p.x, p.y) * 0.06; float f1 = texture(szum, nurt + vec2(czas * 0.012, czas * 0.02)).g + texture(szum, nurt * 2.3 - vec2(czas * 0.018, -czas * 0.011)).r - 1.0;
		vec3 wo = mix(lin(vec3(0.34, 0.62, 0.55)), k, gl) * (1.0 + f1 * 0.5) + vec3(0.32, 0.36, 0.34) * smoothstep(0.17, 0.26, f1) * 0.5;
		float piana = smoothstep(0.045, 0.0, abs(w - 0.675 - 0.012 * sin(czas * 1.6 + p.x * 0.8 + p.y * 0.6))); wo = mix(wo, vec3(0.82, 0.88, 0.84), piana * 0.65 * smoothstep(0.35, 0.6, d.r + 0.1));
		vec3 br = droga * (1.0 + drob * 0.6) * mix(0.52, 1.05, smoothstep(0.68, 0.8, w)); k = w < 0.68 ? wo : br; if (w < 0.66) cien *= 0.45;
	} else if (rodzaj < 10.5) { // strzyżony trawnik w pasy
		float zd = texture(szum, p * vec2(0.36, 0.2)).r - 0.5; k *= (1.0 + zd * 0.6 + plam * 0.45) * (0.95 + 0.1 * step(0.5, fract((p.x + p.y) / 5.0)));
	} else if (rodzaj < 11.5) k *= 1.0 + drob * 0.55 + plam * 0.35; // żwirowa alejka
	else if (rodzaj < 13.5) { // pobocze
		float b = abs(u.x * 2.0 - 1.0); if (b > 0.84 + drob * 0.8 + plam * 0.5) discard; k *= 1.0 + drob * 0.45 + plam * 0.4;
	} else { if (d.r > 0.62) discard; } // ślady gumy na pasie
	ALBEDO = k * 0.9 * (1.0 - cien * 0.78); ROUGHNESS = 1.0;
}
