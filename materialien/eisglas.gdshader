shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// Fensterscheibe, am Rand und unten zugefroren
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
global uniform float tageslicht;
uniform float eis = 0.5;
uniform vec2 mass = vec2(2.5, 3.0);
uniform float reif = 0.0;
varying vec3 welt;
void vertex() { welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 m = UV * mass;
	float rand_ = min(min(m.x, mass.x - m.x), min(m.y, mass.y - m.y));
	float unten = UV.y;
	vec3 r = texture(rauschen, welt.xy / 2.3).rgb; float fein = texture(rauschen, welt.xy / 0.7).b;
	float v = (1.0 - smoothstep(0.0, 0.55, rand_)) * 0.55 + unten * unten * 0.35 + (r.r - 0.5) * 0.9 + (fein - 0.5) * 0.7 + eis + reif - 0.35;
	float a = smoothstep(0.14, 0.77, v + 0.16 * (1.0 - smoothstep(0.0, 0.16, rand_)));
	ALBEDO = vec3(0.74, 0.82, 0.90);
	ALPHA = mix(0.07, 0.88, a);
	ROUGHNESS = mix(0.05, 0.7, a);
	EMISSION = vec3(0.42, 0.55, 0.70) * a * 0.30 * tageslicht; // Tageslicht scheint durchs Eis
	SPECULAR = 0.5;
}
