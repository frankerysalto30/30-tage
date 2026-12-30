shader_type spatial;
uniform sampler2D lack : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D schmutz : repeat_enable, filter_linear_mipmap;
uniform bool tor = false;
varying vec3 p;
varying vec3 achse;
void vertex(){
	p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if (tor) p.z = VERTEX.z;
	achse = abs(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 uv = vec2(achse.x>0.5?p.z:p.x,p.y);
	float w = max(0.001,fwidth(uv.x));
	float falz = abs(fract(uv.x*3.1)-0.5);
	float rippe = (1.-smoothstep(0.05,0.125+w*3.,falz))*(1.-smoothstep(0.07,0.18,w));
	float rost = texture(schmutz,uv*vec2(0.5,0.054)).r;
	vec3 korn = texture(lack,uv*0.23).rgb;
	vec3 oben = tor ? vec3(0.086,0.195,0.233) : vec3(0.36,0.43,0.46);
	vec3 c = mix(vec3(0.023,0.061,0.079),oben,smoothstep(1.76,1.79,p.y));
	c = mix(c,vec3(0.91,0.236,0.035),1.-smoothstep(0.092,0.11,abs(p.y-1.67)));
	c *= (0.32+korn*1.15)*(0.65+0.49*rost)*(1.-rippe*0.59);
	c *= (0.41+0.59*smoothstep(0.,0.8,p.y))*(1.-0.52*smoothstep(6.2,9.1,p.y));
	ALBEDO = c;
	ROUGHNESS = 0.43+rost*0.41;
	METALLIC = 0.23;
}
