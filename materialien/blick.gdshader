shader_type spatial;
// Beide Augen einer Figur verwenden dieselbe Lidbewegung.
uniform vec3 haut : source_color;
uniform vec3 farbe : source_color;
uniform float lid = 0.0;
uniform float iris = 0.0;
uniform vec4 ebene = vec4(0.0,1.0,0.0,0.0);
varying float hoehe;
void vertex() { hoehe = dot(vec4(VERTEX,1.0), ebene); }
void fragment() {
	float zu = lid >= 0.999 ? 1.0 : (lid <= 0.001 ? 0.0 : smoothstep(0.0, 0.003, hoehe - (1.702 - 0.038*lid)));
	ALBEDO = mix(farbe, haut*0.85, zu);
	ROUGHNESS = mix(0.28 - 0.09*iris, 0.83, zu);
	SPECULAR = mix(0.5, 0.24, zu);
}
