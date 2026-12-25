shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// Ein Abdruck im Schnee. INSTANCE_CUSTOM: x = wann getreten, y = 0 Stiefel, 1 Pfote, z = Spiegelung
uniform float jetzt = 0.0;
uniform float haelt = 300.0;   // Sekunden, bis er verweht ist
uniform float hell = 1.0;
varying float frisch; varying float art;
void vertex() { frisch = 1.0 - clamp((jetzt - INSTANCE_CUSTOM.x) / haelt, 0.0, 1.0); art = INSTANCE_CUSTOM.y; if (INSTANCE_CUSTOM.z > 0.5) UV.x = 1.0 - UV.x; }
float oval(vec2 p, vec2 m, vec2 r) { return length((p - m) / r) - 1.0; }
float tiefe(vec2 u) {
	float d;
	if (art < 0.5) { float s = oval(u, vec2(0.52, 0.32), vec2(0.36, 0.27)); float a = oval(u, vec2(0.46, 0.80), vec2(0.27, 0.16)); d = min(s, a); d = min(d, oval(u, vec2(0.48, 0.58), vec2(0.24, 0.2)) + 0.12); }
	else { d = oval(u, vec2(0.5, 0.66), vec2(0.27, 0.2)); for (int i = 0; i < 4; i++) { float f = float(i); d = min(d, oval(u, vec2(0.17 + f * 0.22, 0.32 - 0.12 * step(0.5, f) * step(f, 2.5)), vec2(0.10, 0.14))); } }
	return d;
}
void fragment() {
	float d = tiefe(UV); float rand = 0.05 + (1.0 - frisch) * 0.5; float drin = 1.0 - smoothstep(-0.32, 0.06, d); float wall = smoothstep(-0.05, 0.12, d) * (1.0 - smoothstep(0.12, 0.42, d));
	float e = 0.03; vec2 g = vec2(tiefe(UV + vec2(e, 0.0)) - d, tiefe(UV + vec2(0.0, e)) - d) / e;
	float kante = (1.0 - smoothstep(0.0, 0.34, abs(d + 0.1)));
	NORMAL = normalize(NORMAL + (TANGENT * g.x + BINORMAL * -g.y) * -0.22 * kante * frisch);
	float profil = art < 0.5 ? 0.88 + 0.12 * step(0.5, fract(UV.y * 9.0)) : 1.0;
	ALBEDO = mix(vec3(0.95, 0.97, 1.0), vec3(0.36, 0.44, 0.58) * profil, drin); ROUGHNESS = 0.95; SPECULAR = 0.2;
	EMISSION = mix(vec3(0.24, 0.28, 0.33), vec3(0.05, 0.075, 0.11), drin) * hell;
	vec2 r = min(UV, 1.0 - UV); ALPHA = max(drin * 0.85, wall * 0.35) * smoothstep(0.0, 0.35, frisch) * smoothstep(0.0, 0.05, min(r.x, r.y));
}
