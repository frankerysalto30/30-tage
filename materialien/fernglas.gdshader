shader_type canvas_item;
// Zwei runde Ausschnitte, der Rest ist schwarz. seite = Breite geteilt durch Hoehe
uniform float seite = 1.78;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(seite, 1.0);
	float d = min(length(p - vec2(0.25, 0.0)), length(p + vec2(0.25, 0.0)));
	float rand = smoothstep(0.34, 0.415, d);
	COLOR = vec4(0.0, 0.0, 0.0, max(rand * rand, step(0.415, d)));
}
