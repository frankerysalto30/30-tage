shader_type spatial;
uniform sampler2D beton : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D flecken : repeat_enable, filter_linear_mipmap;
uniform bool hangar = false;
varying vec3 welt;
void vertex(){ welt = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float linie(float d, float b, float w) {
	return 1.-smoothstep(b-w,b+w,abs(d));
}
void fragment(){
	vec2 p = welt.xz;
	vec2 uv = p*0.215;
	vec2 w = max(fwidth(p),vec2(0.002));
	vec3 r = texture(flecken,p*0.069).rgb;
	float korn = texture(flecken,p*1.12).b;
	vec2 fuge = abs(fract((p+0.8)/4.3)-0.5)*4.3;
	float naht = max(linie(fuge.x,0.013,w.x),linie(fuge.y,0.013,w.y));
	vec3 c = texture(beton,uv).rgb * vec3(0.51,0.62,0.69)*(0.69+0.49*r.r);
	c *= 1.-0.51*naht;
	float lack = smoothstep(0.24,0.51,korn*0.67+r.g*0.33);
	float oel = smoothstep(0.56,0.79,r.b*0.7+r.g*0.19+korn*0.11);
	vec3 gold = vec3(0.79,0.376,0.055);
	if (hangar){
		vec2 m = p+vec2(39.,31.);
		vec2 d = abs(m)-vec2(7.5,9.45);
		float box = max(d.x,d.y);
		float rahmen = linie(box,0.065,max(w.x,w.y));
		float mitte = linie(m.y,0.067,w.y)*(1.-smoothstep(5.,5.05,m.x));
		float stopp = linie(m.x+4.4,0.075,w.x)*(1.-smoothstep(1.05,1.08,abs(m.y)));
		float streifen = linie(m.x+11.5,0.38,w.x)*(1.-smoothstep(9.55,9.6,abs(m.y)));
		float phase = abs(fract((m.x+m.y)*0.82)-0.5);
		c = mix(c,vec3(0.025),streifen*lack);
		float schraffur = linie(phase,0.25,min(0.24,w.x+w.y));
		c = mix(c,gold,max(max(mitte,stopp),max(rahmen,streifen*schraffur))*lack);
		vec2 spur = vec2(abs(abs(m.y)-1.48),max(m.x-0.8,0.));
		c *= 1.-0.42*linie(length(spur),0.173,0.078)*r.g;
		c *= 0.6+0.4*smoothstep(0.,0.92,13.-max(abs(m.x),abs(m.y)));
	} else {
		float x = p.x+37.1;
		float bay = abs(fract(x/5.4+0.5)-0.5)*5.4;
		float regal = (1.-smoothstep(5.5,6.6,abs(p.y-24.675)))*(1.-smoothstep(6.7,7.2,abs(x)));
		c *= 1.-0.58*(1.-smoothstep(0.28,1.17,bay))*regal;
		c = mix(c,gold,linie(bay-0.83,0.039,w.x)*regal*lack);
		float reifen = abs(length((p-vec2(-36.0,12.4))*vec2(0.78,1.))-5.);
		c *= 1.-0.47*linie(reifen-0.64,0.116,0.068)*r.r;
	}
	ALBEDO = c*(1.-0.32*oel);
	ROUGHNESS = mix(0.82,0.34,oel);
	NORMAL_MAP = texture(relief,uv).rgb;
	NORMAL_MAP_DEPTH = 0.39;
}
