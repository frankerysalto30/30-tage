shader_type spatial;
render_mode cull_back, diffuse_burley;
// Fell aus Schalen: dieselbe Haut mehrmals, jede etwas weiter aussen, nur die Haarspitzen bleiben stehen.
// UV und UV2.x tragen die Ruhelage, COLOR das Fellbild, COLOR.a die Haarlaenge (siehe werkzeuge/hund_erzeugen.py)
uniform float schale : hint_range(0.0, 1.0) = 0.0;
uniform float laenge = 0.034;
varying vec3 ruhe;
varying float lang;
float zufall(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float weich(vec3 p) { vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(zufall(i), zufall(i + vec3(1, 0, 0)), f.x), mix(zufall(i + vec3(0, 1, 0)), zufall(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(zufall(i + vec3(0, 0, 1)), zufall(i + vec3(1, 0, 1)), f.x), mix(zufall(i + vec3(0, 1, 1)), zufall(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() {
	ruhe = vec3(UV.x, UV.y, UV2.x); lang = COLOR.a;
	// nach aussen, dabei nach hinten und unten gekaemmt
	vec3 kamm = vec3(0.0, -0.45, 0.9); kamm -= NORMAL * dot(kamm, NORMAL);
	VERTEX += (NORMAL * schale * 0.8 + kamm * schale * schale * 0.75) * laenge * lang;
}
void fragment() {
	vec3 p = ruhe * vec3(1.0, 0.55, 0.8); vec3 z = p * 470.0; vec3 i = floor(z); float h = zufall(i + 7.0); vec3 m = fract(z) - 0.5;
	float bueschel = weich(ruhe * 46.0); float hoch = h * (0.45 + 0.75 * bueschel);
	if (schale > 0.0 && (hoch < schale * 0.86 || length(m) > 0.72 * (1.0 - schale * 0.75))) discard;
	vec3 f = COLOR.rgb * (0.84 + 0.26 * h) * (0.72 + 0.5 * bueschel);
	ALBEDO = f * mix(0.30, 1.12, clamp(schale * 1.4 + (1.0 - lang) * 0.55, 0.0, 1.0));
	ROUGHNESS = 0.82; SPECULAR = 0.25; AO = mix(0.45, 1.0, clamp(schale + (1.0 - lang) * 0.6, 0.0, 1.0));
	BACKLIGHT = f * 0.12;
}
