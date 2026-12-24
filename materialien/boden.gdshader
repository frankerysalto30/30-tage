shader_type spatial;
// Steinboden mit Naesse und hereingewehtem Schnee
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normale : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
uniform sampler2D schnee : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 loch = vec3(4.0, 0.0, -9.0);
varying vec3 welt;
void vertex() { welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = welt.xz / 2.4;
	vec3 r = texture(rauschen, welt.xz / 9.0).rgb;
	float fein = texture(rauschen, welt.xz / 1.7).b;
	vec3 o = texture(orm, uv).rgb;
	float d = length((welt.xz - loch.xz) * vec2(0.8, 1.0));
	float fenster = smoothstep(4.5, 0.0, welt.z + 9.0);
	float sn = smoothstep(0.42, 0.62, r.r * 0.55 + fein * 0.35 + smoothstep(6.0, 0.8, d) * 0.55 + fenster * 0.22 - 0.18);
	float nass = smoothstep(0.50, 0.62, r.g * 0.8 + fenster * 0.2 + smoothstep(9.0, 2.0, d) * 0.18);
	float dreck = smoothstep(0.45, 0.75, r.r);
	vec3 c = texture(farbe, uv).rgb;
	c *= mix(1.0, 0.72, dreck) * mix(1.0, 0.6, nass);
	float rauh = mix(clamp(o.g + dreck * 0.22 + 0.08, 0.0, 1.0), 0.06, nass);
	ALBEDO = mix(c, texture(schnee, welt.xz / 1.5).rgb, sn);
	ROUGHNESS = mix(rauh, 0.85, sn);
	SPECULAR = 0.5;
	AO = o.r;
	NORMAL_MAP = texture(normale, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.8, 0.15, max(nass, sn));
}
