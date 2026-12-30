shader_type spatial;
// Budynki, skały i rośliny na planszach. Rodzaj powierzchni siedzi w alfie koloru (numer / 16), a wzór liczy się na miejscu: cegły, dachówki, tynk, blacha, okna, liście.
render_mode cull_disabled, specular_disabled, diffuse_lambert;
uniform sampler2D szum : filter_linear_mipmap, repeat_enable;
uniform float czas = 0.0;
uniform float noc = 0.0; // 0 dzień, 1 noc: zapala okna i lampy
uniform vec3 smig = vec3(0.0, -99.0, 0.0); // śmigłowiec nisko nad ziemią rozchyla rośliny
uniform vec3 pyl : source_color = vec3(0.86, 0.70, 0.48); // nalot na półkach skał
varying vec3 lp; varying vec3 ln; varying flat float ziarno; varying flat float rodzaj; varying float sk;
void vertex() {
	lp = VERTEX; ln = NORMAL; vec3 o = MODEL_MATRIX[3].xyz; ziarno = fract(sin(dot(o.xz, vec2(12.98, 78.23))) * 4375.85); rodzaj = floor(COLOR.a * 16.0 + 0.5); sk = length(MODEL_MATRIX[1].xyz);
	if (rodzaj == 7.0 || rodzaj == 14.0) { // wiatr i podmuch wirnika
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float h = max(VERTEX.y, 0.0); float g = min(h * h * 0.02 + h * 0.018, 0.5); if (rodzaj == 14.0) g += UV.y * UV.y * 0.14;
		vec2 r = w.xz - smig.xz; float od = length(r); float moc = (1.0 - smoothstep(3.0, 12.0, od)) * (1.0 - smoothstep(6.0, 16.0, smig.y));
		vec3 dw = vec3(sin(czas * 1.4 + o.x * 0.35 + w.z * 0.2), 0.0, cos(czas * 1.15 + o.z * 0.3)) * g * 0.55; dw.xz += r / max(od, 0.5) * moc * g * (2.6 + sin(czas * 19.0 + w.x * 2.0 + w.z) * 0.9);
		w += dw; VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	}
}
vec3 lin(vec3 c) { return OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2)); }
float los(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec3 k = lin(COLOR.rgb); vec3 a = abs(ln); vec3 q = lp * sk;
	vec2 sc = a.y > 0.72 ? q.xz : (a.x > a.z ? q.zy : q.xy); // rzut na najbliższą ścianę
	vec4 d = texture(szum, sc * 0.16 + ziarno); vec4 m = texture(szum, sc * 0.031 + ziarno * 3.0); float drob = d.r - 0.5; float plam = m.g - 0.5; vec3 e = vec3(0.0);
	float dol = a.y > 0.72 ? 1.0 : mix(0.7, 1.0, smoothstep(0.0, 2.0, q.y)); // ściana ciemnieje przy ziemi
	if (rodzaj == 7.0) { // korona drzewa: kępki liści i postrzępiony brzeg
		vec2 lu = q.xz * 0.34 + vec2(q.y * 0.21, -q.y * 0.27); float l = texture(szum, lu).r - 0.5; float l2 = texture(szum, lu * 0.37 + 0.3).r - 0.5; if (abs(dot(normalize(NORMAL), vec3(0.0, 0.0, 1.0))) < 0.2 + l * 1.1) discard;
		k *= (0.86 + l * 1.25 + l2 * 0.7) * (0.84 + 0.26 * ziarno); k = mix(k, k * vec3(1.2, 1.04, 0.78), smoothstep(0.55, 1.0, ziarno) * 0.5); dol = 1.0;
	} else if (rodzaj == 14.0) { // liść palmy, paproć, trawa: UV.x w poprzek, UV.y wzdłuż
		float b = abs(UV.x * 2.0 - 1.0); float zab = abs(fract(UV.y * 11.0 - b * 1.1) - 0.5) * 2.0; if (b > 0.1 && zab < 0.16 + b * 0.62) discard;
		k *= (0.78 + 0.5 * UV.y) * (0.9 + 0.22 * ziarno) * (1.0 - 0.2 * smoothstep(0.12, 0.0, b)); dol = 1.0;
	} else if (rodzaj == 8.0 || rodzaj == 9.0) { // skała (8 pustynna, 9 omszała)
		float w = q.y * 0.55 + plam * 1.3; float pas = texture(szum, vec2(0.13, w * 0.17)).r - 0.5; k *= 1.0 + pas * 0.9 * (1.0 - a.y) + drob * 0.6 + plam * 0.5; float r = 1.0 - smoothstep(0.0, 0.2, texture(szum, sc * 0.09 + 0.4).b); k *= 1.0 - r * 0.38;
		float gora = smoothstep(0.55, 0.85, ln.y + drob * 0.3); k = mix(k, pyl * (1.0 + drob * 0.6 + plam * 0.7), gora * 0.85); dol = mix(0.72, 1.0, smoothstep(0.0, 1.6, q.y));
	} else if (rodzaj == 1.0) { // cegła
		vec2 c = sc / vec2(0.46, 0.2); c.x += 0.5 * mod(floor(c.y), 2.0); vec2 f = fract(c); float fuga = max(step(f.y, 0.13), step(f.x, 0.06)); k *= (0.86 + 0.3 * los(floor(c))) * (1.0 + plam * 0.5); k = mix(k, lin(vec3(0.72, 0.68, 0.62)), fuga * 0.5);
	} else if (rodzaj == 2.0) { // dachówka: rzędy idą w dół połaci
		vec2 c = (a.x > a.z ? vec2(q.z, q.x) : vec2(q.x, q.z)) / vec2(0.34, 0.36); c.x += 0.5 * mod(floor(c.y), 2.0); vec2 f = fract(c); k *= (0.8 + 0.36 * los(floor(c))) * (1.0 + plam * 0.6) * (0.74 + 0.36 * sin(f.x * 3.1416)); k *= 1.0 - 0.4 * smoothstep(0.2, 0.0, f.y);
	} else if (rodzaj == 3.0) { // tynk z zaciekami
		float zac = texture(szum, vec2(sc.x * 0.21, sc.y * 0.018) + ziarno).r - 0.5; k *= 1.0 + drob * 0.16 + plam * 0.34 + zac * 0.3; float od = smoothstep(0.24, 0.3, plam + drob * 0.1); k = mix(k, k * vec3(0.72, 0.62, 0.54), od * 0.7);
	} else if (rodzaj == 4.0) { // blacha falista
		float f = a.y > 0.72 ? sc.x : sc.x; float s = sin(f * 14.0); k *= 0.9 + s * 0.14 + drob * 0.12; float rdza = smoothstep(0.14, 0.3, plam + drob * 0.25); k = mix(k, lin(vec3(0.46, 0.27, 0.16)) * (1.0 + drob), rdza * 0.5);
	} else if (rodzaj == 5.0) { // beton: szwy szalunku i plamy
		vec2 f = abs(fract(sc / vec2(2.2, 1.3)) - 0.5); float szew = smoothstep(0.47, 0.49, max(f.x, f.y)); float zac = texture(szum, vec2(sc.x * 0.19, sc.y * 0.02)).r - 0.5; k *= 1.0 + drob * 0.3 + plam * 0.5 + zac * 0.35 * (1.0 - step(0.72, a.y)); k *= 1.0 - szew * 0.2;
	} else if (rodzaj == 6.0) { // okno: rama, podział, niebo w szybie, czasem zasłona; nocą światło
		vec2 u = UV; float los1 = los(floor(lp.xz * 1.7 + ln.xz) + floor(lp.y * 1.3) + ziarno * 57.0); vec2 b = abs(u - 0.5) * 2.0; float rama = max(step(0.86, b.x), step(0.88, b.y)); float sz = max(step(abs(u.x - 0.5), 0.028), step(abs(u.y - 0.36), 0.022) * step(0.3, los1));
		vec3 szyba = mix(lin(vec3(0.10, 0.17, 0.22)), lin(vec3(0.55, 0.72, 0.80)), smoothstep(0.1, 1.1, (1.0 - u.y) * 0.75 + u.x * 0.35 + (los1 - 0.5) * 0.5)); szyba = mix(szyba, lin(vec3(0.85, 0.80, 0.70)), step(0.62, los1) * step(u.y, 0.25 + los1 * 0.35) * 0.75);
		szyba *= 1.0 - 0.45 * smoothstep(0.2, 0.0, u.y); float pal = step(1.0 - 0.55 * noc, fract(los1 * 7.3 + ziarno)) * step(0.05, noc); vec3 sw = lin(vec3(1.0, 0.80, 0.46)) * (0.7 + 0.5 * los1); k = mix(szyba, k, max(rama, sz)); e = sw * pal * (1.0 - max(rama, sz)) * 1.1; dol = 1.0;
	} else if (rodzaj == 10.0) { // papa i żwir na płaskim dachu
		vec2 f = abs(fract(q.xz / vec2(2.4, 50.0)) - 0.5); k *= 1.0 + drob * 0.5 + plam * 0.7; k *= 1.0 - 0.22 * smoothstep(0.47, 0.49, f.x); 
	} else if (rodzaj == 11.0) { // deski
		float c = (a.y > 0.72 ? (a.x > a.z ? q.z : q.x) : sc.y) / 0.3; k *= (0.8 + 0.4 * los(vec2(floor(c), ziarno))) * (1.0 + (texture(szum, vec2(sc.x * 0.04, sc.y * 0.4)).r - 0.5) * 0.8); k *= 1.0 - 0.5 * step(fract(c), 0.09);
	} else if (rodzaj == 13.0) { // strzecha
		float zd = texture(szum, vec2(sc.x * 0.9, sc.y * 0.09)).r - 0.5; k *= 1.0 + zd * 1.0 + plam * 0.5; k *= 0.82 + 0.26 * fract(q.y * 2.2 + drob * 0.3);
	} else if (rodzaj == 12.0) { e = k * (0.25 + noc * 1.6); // lampa
	} else k *= 1.0 + plam * 0.16;
	ALBEDO = k * dol * 0.94; EMISSION = e; ROUGHNESS = 1.0;
}
