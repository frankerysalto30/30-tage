shader_type spatial;
uniform sampler2D farbe : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D normale : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D orm : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D rauschen : filter_linear_mipmap,repeat_enable;
varying vec3 welt;
varying vec3 achse;
void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	achse = abs(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec2 flaeche = achse.y > 0.5 ? welt.xz : vec2(achse.x > 0.5 ? welt.z : welt.x, -welt.y);
	vec2 uv = flaeche / 3.0;
	vec3 korn = texture(rauschen, flaeche * vec2(0.44,0.055)).rgb;
	vec3 grund = texture(farbe,uv).rgb;
	vec3 material = texture(orm,uv).rgb;
	float senkrecht = 1.0-step(0.5,achse.y);
	float hoehe = max(0.,welt.y);
	float schmutz = (1.-smoothstep(0.04,0.98,hoehe))*senkrecht;
	float wasser = smoothstep(0.47,0.72,korn.r)*senkrecht;
	float sockel = (1.-smoothstep(0.85,0.87,hoehe))*senkrecht;
	vec2 platte = vec2(1.6,1.2);
	vec2 fugen = abs(fract(flaeche/platte + 0.5)-0.5)*platte;
	vec2 breite = max(fwidth(flaeche),vec2(0.001));
	vec2 strich = (1.0-smoothstep(vec2(0.),breite+vec2(0.009),fugen))*min(vec2(1.),0.015/breite);
	float naht = max(strich.x,strich.y)*senkrecht;
	float schatten = 1.-schmutz*0.52-wasser*0.13;
	vec3 lack = mix(vec3(0.72,0.73,0.69),vec3(0.13,0.24,0.26),sockel);
	ALBEDO = grund*lack*schatten*(1.-naht*0.6);
	AO = material.r*schatten;
	NORMAL_MAP = texture(normale,uv).rgb;
	NORMAL_MAP_DEPTH = 0.38;
	ROUGHNESS = clamp(material.g+0.12-wasser*0.16,0.47,1.);
}
