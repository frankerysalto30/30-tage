shader_type spatial;
// Steinboden mit Naesse und hereingewehtem Schnee
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normale : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
uniform sampler2D schnee : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 loch = vec3(4.0, 0.0, -9.0);
uniform float verwehung = 0.0;
varying vec3 welt;
void vertex() { welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = welt.xz / 2.4;
	vec3 r = texture(rauschen, welt.xz / 9.0).rgb;
	float fein = texture(rauschen, welt.xz / 1.7).b;
	vec3 o = texture(orm, uv).rgb;
	float d = length((welt.xz - loch.xz) * vec2(0.8, 1.0));
	float fenster = (1.0 - smoothstep(0.0, 4.5, welt.z + 9.0));
	float sn = smoothstep(0.42, 0.62, r.r * 0.55 + fein * 0.35 + (1.0 - smoothstep(0.8, 6.0, d)) * (0.55 + verwehung) + fenster * 0.22 - 0.18);
	float nass = smoothstep(0.50, 0.62, r.g * 0.8 + fenster * 0.2 + (1.0 - smoothstep(2.0, 9.0, d)) * 0.18);
	float dreck = smoothstep(0.45, 0.75, r.r);
	vec3 c = texture(farbe, uv).rgb;
	c *= mix(1.0, 0.72, dreck) * mix(1.0, 0.6, nass);
	// Eingelassene Markierung um das Gepäckband, ohne zusätzliche Flächen.
	vec2 lokal = welt.xz - vec2(-0.6, 0.6);
	float rand = length(vec2(max(abs(lokal.x) - 3.5, 0.0), lokal.y)) - 2.14;
	float aa = max(fwidth(rand), 0.002);
	float linie = 1.0 - smoothstep(0.045-aa, 0.045+aa, abs(rand-0.42));
	float strich = 1.0 - smoothstep(0.013-aa, 0.013+aa, abs(rand-0.57));
	float halle = 1.0 - step(0.2, abs(welt.y));
	float abrieb = smoothstep(0.17, 0.56, fein + 0.22*r.r);
	c *= mix(1.0, 0.42+0.58*smoothstep(-0.04, 0.34, rand), halle);
	c = mix(c, vec3(0.68,0.34,0.055), max(linie,strich)*abrieb*halle);
	// Lokale Kontaktverschattung am Fuß der vier Säulen und des Bandes.
	vec2 pfosten = abs(vec2(abs(welt.x)-8.5, abs(welt.z+0.3)-4.9)) - vec2(0.37);
	float fuss = length(max(pfosten,vec2(0.0)));
	float kontakt = (1.0 - smoothstep(0.0,0.42,fuss)) * halle;
	float randlicht = (1.0 - smoothstep(-0.2,0.17,rand)) * halle;
	kontakt = max(kontakt,randlicht * 0.68);
	c *= 1.0 - kontakt * 0.36;
	float rauh = mix(clamp(o.g + dreck * 0.22 + 0.08, 0.0, 1.0), 0.06, nass);
	ALBEDO = mix(c, texture(schnee, welt.xz / 1.5).rgb, sn);
	ROUGHNESS = mix(max(rauh, 0.16 + 0.18 * smoothstep(8.0, 30.0, length(VERTEX))), 0.85, sn);
	SPECULAR = 0.5;
	AO = o.r * (1.0 - kontakt * 0.65);
	NORMAL_MAP = texture(normale, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.8, 0.15, max(nass, sn));
}
