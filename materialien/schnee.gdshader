shader_type spatial;
// Schnee draussen: Windrippeln, grosse Unregelmaessigkeiten, Glitzern in der Naehe und Schneefahnen, die ueber den Boden ziehen
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normale : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 grund : source_color = vec3(0.93, 0.96, 1.0);
uniform vec3 leuchtfarbe : source_color = vec3(0.50, 0.58, 0.68);
uniform float leuchten = 0.42;
uniform float wind = 1.0;      // 0 = Stille, 1 = Sturm
uniform float tag = 1.0;       // Tageslicht
varying vec3 welt;

float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float rausch(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
// Hoehe der Windrippeln: quer zum Wind lange, scharfe Kaemme
float hoehe(vec2 p) {
	float w = rausch(p * 0.35) * 2.2;
	float a = rausch(vec2(p.x * 1.5 + w, p.y * 0.55 + w * 0.6)); float b = rausch(vec2(p.x * 3.8 - w, p.y * 1.4));
	return (1.0 - abs(a * 2.0 - 1.0)) * 0.085 + b * 0.022 + rausch(p * 0.16) * 0.22;
}
void vertex() { welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = welt.xz; float weg = length(VERTEX);
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float e = 0.06 + weg * 0.004; float h = hoehe(p); float nah = 1.0 - smoothstep(14.0, 60.0, weg);
	vec2 g = vec2(hoehe(p + vec2(e, 0.0)) - h, hoehe(p + vec2(0.0, e)) - h) / e * mix(0.35, 1.0, nah);
	vec3 t = texture(normale, p * 0.4).xyz * 2.0 - 1.0; vec3 t2 = texture(normale, p.yx * 0.093 + 0.37).xyz * 2.0 - 1.0;
	vec3 nn = normalize(n + vec3(-g.x + t.x * 0.35 * nah + t2.x * 0.5, 0.0, -g.y - t.y * 0.35 * nah - t2.y * 0.5));
	float mulde = clamp(h * 3.2, 0.0, 1.0);
	vec3 c = grund * mix(texture(farbe, p * 0.4).rgb, texture(farbe, p.yx * 0.057).rgb, 0.45);
	c *= mix(vec3(0.66, 0.74, 0.88), vec3(1.0), mulde);
	// Fahnen aus losem Schnee, die der Wind mitnimmt
	float z = TIME * 3.4; float wo = rausch(p * 0.11 + vec2(-TIME * 0.22, 0.0));
	float s = rausch(vec2(p.x * 0.42 - z * 0.75, p.y * 2.3 + rausch(p * 0.5 - vec2(z * 0.3, 0.0)) * 2.4)) * 0.65 + rausch(vec2(p.x * 1.1 - z * 1.6, p.y * 5.5)) * 0.35;
	float fahne = smoothstep(0.52, 0.86, s) * smoothstep(0.30, 0.75, wo) * clamp(wind, 0.0, 1.4) * (1.0 - smoothstep(25.0, 70.0, weg));
	nn = normalize(mix(nn, vec3(0.0, 1.0, 0.0), fahne * 0.6));
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	ALBEDO = mix(c, vec3(0.98), fahne * 0.7);
	ROUGHNESS = 0.92; SPECULAR = 0.25;
	EMISSION = leuchtfarbe * leuchten * mix(0.55, 1.15, mulde) * (1.0 + fahne * 0.45) * mix(0.8, 1.1, clamp(nn.y - g.x * 0.8, 0.0, 1.2));
	// Weiches Umgebungslicht unter der abgestellten Maschine, auch ohne Schattenkarte.
	vec2 rel = p - vec2(-3.,-31.);
	vec2 jet = vec2(dot(rel,vec2(0.9703,-0.2419)),dot(rel,vec2(0.2419,0.9703)));
	float rumpf = length(vec2(max(0.,abs(jet.x)-12.),jet.y));
	float fluegel = length(vec2(jet.x-0.31*abs(jet.y)+1.4,max(0.,abs(jet.y)-12.)));
	float schatten = max(1.-smoothstep(0.4,6.1,rumpf),0.77*(1.-smoothstep(0.3,5.4,fluegel)));
	schatten *= (1.-smoothstep(0.1,1.3,abs(welt.y)))*(1.-0.42*fahne);
	ALBEDO *= mix(vec3(1.),vec3(0.44,0.54,0.71),schatten);
	EMISSION *= 1.-0.55*schatten;
	// Glitzern: einzelne Kristalle, die nur aus einer Richtung aufblitzen
	if (weg < 11.0) {
		vec2 k = floor(p * 70.0); float r = h2(k); vec3 blick = normalize(CAMERA_POSITION_WORLD - welt);
		float blitz = step(0.985, r) * pow(max(0.0, sin(dot(blick.xz, vec2(31.0, 47.0)) + r * 900.0)), 24.0);
		EMISSION += vec3(0.85, 0.93, 1.0) * blitz * (1.0 - weg / 11.0) * (1.0 - length(fract(p * 70.0) - 0.5) * 1.6) * 2.2 * (0.12 + tag);
	}
}
