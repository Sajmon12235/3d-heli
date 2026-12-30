// Cząstka porusza się sama w shaderze: kolumny macierzy to prędkość, (rozmiar, wzrost, grawitacja) i (start, długość życia, obrót).
// Procesor zapisuje ją tylko raz, w chwili powstania.
uniform float czas = 0.0;
varying float wiek;
varying vec2 obrot;
void vertex() {
	vec3 v = MODEL_MATRIX[0].xyz, r = MODEL_MATRIX[1].xyz, t = MODEL_MATRIX[2].xyz;
	float s = czas - t.x;
	wiek = clamp(s / max(t.y, 0.001), 0.0, 1.0);
	vec3 p = MODEL_MATRIX[3].xyz + v * s * (1.0 - 0.35 * wiek) - vec3(0.0, r.z * s * s, 0.0);
	p.y = max(p.y, 0.15);
	vec4 e = VIEW_MATRIX * vec4(p, 1.0);
	float w = (s < 0.0 || s > t.y) ? 0.0 : r.x * mix(1.0, r.y, wiek) * min(1.0, wiek * 12.0 + 0.35);
	vec2 q = VERTEX.xy;
	if (t.z < -50.0) { // iskra: wydłużona wzdłuż lotu
		vec2 k = (VIEW_MATRIX * vec4(v - vec3(0.0, 2.0 * r.z * s, 0.0), 0.0)).xy;
		float l = length(k); k = l > 0.01 ? k / l : vec2(0.0, 1.0);
		q = k * q.y * (1.0 + l * 0.22) + vec2(-k.y, k.x) * q.x;
	} else {
		float c = cos(t.z), d = sin(t.z); q = mat2(vec2(c, d), vec2(-d, c)) * q;
	}
	VERTEX = e.xyz + vec3(q * w, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	obrot = UV * 2.0 - 1.0;
}
