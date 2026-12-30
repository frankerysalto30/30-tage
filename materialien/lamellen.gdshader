shader_type spatial;
// Geölte Esche mit vertieften Fugen, abgegriffenem Sockel und Messingprofil.
uniform sampler2D holz : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fleck : repeat_enable, filter_linear_mipmap;
uniform vec3 ton : source_color = vec3(0.63,0.38,0.24);
uniform float breite = 0.079;
uniform float hoehe = 1.0;
uniform float ursprung = 0.0;
varying vec3 p;
varying vec3 seite;
void vertex(){ p = VERTEX; seite = abs(NORMAL); }
void fragment(){
	float x = seite.x > 0.5 ? p.z : p.x;
	float u = x/breite;
	float w = fwidth(u);
	float d = abs(fract(u)-0.5);
	float nah = 1.-smoothstep(0.18,0.6,w);
	float kerbe = (1.-smoothstep(0.036,0.11+w,d))*nah;
	float kante = (1.-smoothstep(0.,0.07+w,abs(d-0.13)))*nah;
	vec2 uv = vec2(p.y,x)*vec2(0.47,1.3);
	vec3 maser = texture(holz,uv).rgb;
	float r = texture(fleck,uv*vec2(0.6,2.1)).r;
	float y = p.y/hoehe + ursprung;
	float metall = max(1.-smoothstep(0.074,0.08,y),smoothstep(0.93,0.936,y));
	vec3 c = ton * (0.32+maser*1.35)*(0.86+r*0.26);
	c *= 1.-0.84*kerbe+0.29*kante;
	ALBEDO = mix(c,vec3(0.33,0.174,0.065)*(0.6+r*0.64),metall);
	ROUGHNESS = mix(0.48+0.21*r,0.34,metall);
	METALLIC = metall*0.74;
}
