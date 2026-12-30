shader_type spatial;
uniform sampler2D stoff : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D muster : repeat_enable, filter_linear_mipmap;
uniform vec3 farbe : source_color;
varying vec3 p;
void vertex(){p = VERTEX;}
void fragment(){
	vec2 uv = vec2(p.x,p.y-p.z);
	float abstand = abs(fract(p.x/0.58)-0.5)*0.58;
	float w = fwidth(p.x);
	float naht = (1.-smoothstep(0.001,0.004+w,abs(abstand-0.072)))*(1.-smoothstep(0.007,0.024,w));
	float keder = smoothstep(0.235,0.247,abstand);
	float r = texture(muster,uv*0.88).b;
	float saum = smoothstep(0.835,0.842,p.y);
	vec3 c = farbe*(0.66+texture(stoff,uv*1.6).rgb*1.4);
	c *= 0.85+r*0.37;
	c = mix(c,vec3(0.022,0.033,0.044),saum*0.65+keder*0.3);
	ALBEDO = mix(c,vec3(0.49,0.37,0.19),naht*0.75);
	ROUGHNESS = 0.53+r*0.29;
	RIM = 0.22;
	RIM_TINT = 0.75;
}
