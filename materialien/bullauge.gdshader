shader_type spatial;
// Kleines Kabinenfenster: vereist, leuchtet mit dem Tageslicht
global uniform float tageslicht;
void fragment() {
	vec2 m = abs(UV - floor(UV) - 0.5);
	ALBEDO = vec3(0.10, 0.12, 0.15);
	ROUGHNESS = 0.35;
	EMISSION = vec3(0.50, 0.62, 0.78) * (0.55 + 0.5 * max(m.x, m.y)) * 1.1 * tageslicht;
}
