shader_type spatial;
uniform sampler2D fasern : repeat_enable, filter_linear_mipmap;
uniform vec2 mass;
void fragment() {
	vec2 p = (UV-0.5)*mass;
	vec2 rahmen = mass*0.5-abs(p);
	float d = min(rahmen.x,rahmen.y);
	float w = max(fwidth(d),0.001);
	float rand = 1.-smoothstep(0.008,0.008+w,abs(d-0.112));
	rand += 1.-smoothstep(0.019,0.019+w,abs(d-0.056));
	vec2 z = abs(fract(p*vec2(1.6,2.4))-0.5);
	float raute = 1.-smoothstep(0.038,0.038+w*3.,abs(z.x+z.y-0.42));
	float gewebe = texture(fasern,p*vec2(0.54,1.77)).r;
	vec3 c = mix(vec3(0.019,0.041,0.054),vec3(0.047,0.115,0.12),raute);
	c = mix(c,vec3(0.51,0.23,0.073),min(1.,rand));
	ALBEDO = c*(0.62+0.74*gewebe)*smoothstep(-0.02,0.018,d);
	ROUGHNESS = 0.96;
}
