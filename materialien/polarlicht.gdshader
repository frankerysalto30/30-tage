shader_type sky;
// Nachthimmel mit Sternen und wehenden Lichtvorhaengen
float zufall(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(zufall(i), zufall(i + vec2(1, 0)), f.x), mix(zufall(i + vec2(0, 1)), zufall(i + vec2(1, 1)), f.x), f.y); }
float wolke(vec2 p) { return rauschen(p) * 0.55 + rauschen(p * 2.1 + 7.0) * 0.3 + rauschen(p * 4.3 + 3.0) * 0.15; }
void sky() {
	vec3 r = EYEDIR; float h = max(r.y, 0.0);
	vec3 f = mix(vec3(0.010, 0.022, 0.034), vec3(0.002, 0.004, 0.011), smoothstep(0.0, 0.6, h));
	f += vec3(0.035, 0.075, 0.085) * exp(-max(r.y, 0.0) * 9.0);
	if (!AT_CUBEMAP_PASS && r.y > 0.02) {
		vec2 q = r.xz / (r.y + 0.35) * 70.0; float s = zufall(floor(q)); vec2 m = fract(q) - 0.5;
		f += vec3(0.8, 0.9, 1.0) * step(0.985, s) * smoothstep(0.22, 0.0, length(m)) * (0.35 + 0.35 * sin(TIME * 2.0 + s * 900.0)) * smoothstep(0.02, 0.25, h);
	}
	if (r.y > 0.01) {
		int n = AT_CUBEMAP_PASS ? 8 : 26; float a = 0.0; vec3 l = vec3(0.0);
		for (int i = 0; i < n; i++) {
			float t = float(i) / float(n); vec2 p = r.xz / (r.y + 0.12) * (1.0 + t * 0.75);
			vec2 v = vec2(wolke(p * 0.5 + TIME * 0.010), wolke(p * 0.5 + 19.0 - TIME * 0.013)) - 0.5;
			float w = p.y * 0.42 + p.x * 0.16 + v.x * 2.6 + 0.15 * sin(p.x * 1.1 + TIME * 0.09); float band = pow(1.0 - abs(fract(w) * 2.0 - 1.0), 7.0);
			band *= 0.45 + 0.75 * rauschen(vec2(p.x * 7.0 + v.y * 6.0 + TIME * 0.3, 4.0)); band *= smoothstep(0.30, 0.55, wolke(p * 0.3 + 11.0 + TIME * 0.006) + 0.06);
			vec3 farbe = mix(vec3(0.10, 1.0, 0.45), vec3(0.42, 0.16, 0.95), smoothstep(0.15, 0.95, t));
			l += farbe * band * (1.0 - t * 0.75) / float(n); }
		f += l * 6.5 * smoothstep(0.01, 0.16, h);
	}
	COLOR = f;
}
