shader_type spatial;
render_mode cull_disabled;
// Rasterdecke 60 x 60 cm, einzelne Platten fehlen
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normale : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
uniform vec3 loch = vec3(4.0, 0.0, -9.0);
varying vec3 welt;
void vertex() { welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 uv = welt.xz / 0.6; vec2 z = floor(uv); vec2 f = fract(uv);
	float w = h(z);
	float grenze = 0.035 + 0.35 * (1.0 - smoothstep(1.0, 6.0, length(welt.xz - loch.xz)));
	// Ableitungen vor dem Plattenwechsel. Keine falsche Mip-Stufe an der Kante.
	vec2 dx = dFdx(uv);
	vec2 dy = dFdy(uv);
	float fern = smoothstep(0.06, 0.18, max(length(dx), length(dy)));
	if (w < grenze && min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) > 0.02) discard;
	vec2 g = f;
	if (h(z + 7.0) <= 0.5) {g = f.yx; dx = dx.yx; dy = dy.yx;}
	if (h(z + 3.0) > 0.5) {g.x = 1.0 - g.x; dx.x *= -1.0; dy.x *= -1.0;}
	ALBEDO = textureGrad(farbe, g, dx, dy).rgb * (0.80 + 0.2 * h(z + 11.0)) * mix(0.7, 1.0, texture(rauschen, welt.xz / 11.0).r);
	float fl = smoothstep(0.60, 0.74, texture(rauschen, welt.xz / 7.0).r); // Wasserflecken
	ALBEDO *= mix(vec3(1.0), vec3(0.66, 0.54, 0.38), fl);
	NORMAL_MAP = textureGrad(normale, g, dx, dy).rgb;
	NORMAL_MAP_DEPTH = mix(0.85, 0.12, fern);
	float rand = min(min(f.x,1.0-f.x),min(f.y,1.0-f.y));
	float kante = 1.0-smoothstep(0.0,0.018+length(dx)+length(dy),rand);
	ALBEDO *= (1.0-0.42*kante*(1.0-fern))*vec3(0.64,0.72,0.78);
	ROUGHNESS = 0.92;
}
