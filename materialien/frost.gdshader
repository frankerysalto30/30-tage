shader_type canvas_item;
// Eis am Bildschirmrand, wenn die Figur auskuehlt
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
uniform float staerke = 0.0;
uniform float schaden = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p * vec2(0.86, 0.95));
	float n = texture(rauschen, UV * vec2(3.2, 1.8)).b * 0.6 + texture(rauschen, UV * vec2(1.3, 0.75)).r * 0.6;
	float a = smoothstep(1.55 - staerke * 0.75, 1.75 - staerke * 0.45, r + (n - 0.6) * 0.9) * smoothstep(0.0, 0.25, staerke);
	float s = smoothstep(0.7, 1.35, r) * schaden;
	COLOR = vec4(mix(vec3(0.78, 0.88, 0.97), vec3(0.28, 0.0, 0.0), s), max(a * 0.72, s * 0.7));
}
