shader_type sky;
// Fjord hinter dem Vorfeld. Die Richtung auf dem Einheitskreis schließt ohne Naht.
uniform float sturm = 0.0;
uniform float abend = 0.0;
uniform sampler2D struktur : repeat_enable, filter_linear_mipmap;

float n(vec2 p) { return textureLod(struktur,p,3.0).r; }
float grat(vec2 p) {
	return 0.038 + 0.077*sin(7.*p.x+4.*p.y)*cos(3.*p.y) +
		0.105*n(p*0.53) + 0.051*n(p*1.9) + 0.017*n(p*6.4) + 0.102*abs(sin(14.*p.x-8.*p.y));
}
void sky() {
	vec3 d = EYEDIR;
	float h = max(0.,d.y);
	vec3 luft = mix(vec3(0.67,0.79,0.91),vec3(0.99,0.55,0.29),abend);
	vec3 blau = mix(vec3(0.046,0.18,0.39),vec3(0.072,0.101,0.22),abend);
	vec3 c = mix(luft,blau,smoothstep(0.,0.66,pow(h,0.69)));
	vec2 q = d.xz / (h+0.125);
	vec2 uv = q*vec2(0.063,0.119);
	float decke = n(uv)*0.58+n(uv*2.35)*0.3+n(uv*6.)*0.12;
	float wolke = smoothstep(0.39,0.65,decke+sturm*0.28);
	vec3 grau = mix(vec3(0.95,0.96,1.),vec3(0.26,0.37,0.51),smoothstep(0.42,0.76,decke));
	c = mix(c,grau*mix(vec3(1.),luft,abend),wolke);
	c = mix(c,vec3(0.13,0.194,0.283)*(1.26-decke*0.76),sturm*0.87);
	if (h < 0.47 && !AT_CUBEMAP_PASS) {
		vec2 p = normalize(d.xz);
		float k = grat(p);
		float dist = k-h;
		vec2 hang = p + vec2(p.y,-p.x)*(k-h)*0.44;
		float steil = grat(hang + vec2(p.y,-p.x)*0.008)-grat(hang);
		float falte = n(hang*3.1 + h*vec2(0.7,-1.3));
		float eis = smoothstep(0.47,0.62, h*1.12+steil*5.+falte*0.60-dist*1.25);
		vec3 fels = mix(vec3(0.095,0.17,0.26),vec3(0.71,0.83,0.96),eis);
		fels *= clamp(0.68+steil*14.+falte*0.52,0.4,1.3);
		vec3 dunst = mix(luft,vec3(0.215,0.32,0.459),sturm);
		float nah = 0.032+0.115*n(p*0.81)+0.038*n(p*2.32);
		fels = mix(fels,vec3(0.067,0.129,0.197)+falte*0.064,1.-smoothstep(nah-0.002,nah+0.002,h));
		c = mix(c,fels,smoothstep(-0.002,0.002,max(k,nah)-h));
		c = mix(c,dunst,1.-smoothstep(-0.02,0.36,h)*(1.-sturm*0.985*(1.-smoothstep(0.31,0.465,h))));
	}
	COLOR = c;
}
