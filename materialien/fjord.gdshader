shader_type spatial;
// Hinterleuchteter Siebdruck an der Ostwand. Höhenzüge und Wasser teilen die Horizontlinie.
uniform float strom = 1.0;
uniform sampler2D papier : repeat_enable, filter_linear_mipmap;
float kamm(float x, float art) {
	return 0.13 * sin(x * 13.0 + art) + 0.055 * sin(x * 42.0 + art * 3.0) + 0.018 * sin(x * 109.0 + 1.7 * art);
}
void fragment() {
	vec2 p = vec2(UV.x,1.0-UV.y);
	float see = 0.285;
	vec3 korn = texture(papier, UV * vec2(3.2,0.85)).rgb;
	float wasser = 1.0 - smoothstep(see - 0.005,see,p.y);
	float h = abs(p.y-see) + wasser * (texture(papier,UV*vec2(4.,44.)).r-0.5)*0.07;
	float sonne = length((p-vec2(0.73,0.59))*vec2(3.6,1.0));
	vec3 c = mix(vec3(0.92,0.43,0.17),vec3(0.023,0.102,0.16),smoothstep(0.08,0.68,h));
	c = mix(c,vec3(1.,0.78,0.34),1.-smoothstep(0.168,0.172,sonne));
	float w = max(fwidth(p.y),0.002);
	for(int i=0;i<3;i++){
		float n = float(i);
		float rand = 0.31-0.115*n+kamm(p.x,2.4+n*1.6)+0.085*(korn.r-0.5);
		vec3 fels = mix(vec3(0.115,0.265,0.32),vec3(0.003,0.022,0.038),n*0.5);
		float schnee = smoothstep(0.30+n*0.04,0.36+n*0.04,h+korn.b*0.09+0.03*sin(p.x*92.0));
		fels = mix(fels,vec3(0.78,0.79,0.69),schnee);
		c = mix(c,fels,1.-smoothstep(rand-w,rand+w,h));
	}
	c = mix(c,c*0.52+vec3(0.018,0.076,0.095),wasser);
	c *= 0.85 + korn.g * 0.22;
	ALBEDO = c;
	EMISSION = c * strom * 1.35;
	ROUGHNESS = 0.78;
}
