shader_type spatial;
// Lackierung der Zweimotorigen in Modellkoordinaten, auch während des Starts.
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform bool leitwerk = false;
varying vec3 p;
void vertex(){p = VERTEX;}
void fragment(){
	vec3 petrol = vec3(0.012,0.077,0.097);
	vec3 orange = vec3(0.93,0.193,0.028);
	vec3 elfenbein = vec3(0.8,0.78,0.69);
	float y = p.y-0.037*pow(max(0.,-p.z-0.65),2.);
	float w = max(fwidth(y),0.007);
	vec3 c = mix(petrol,elfenbein,smoothstep(1.43-w,1.43+w,y));
	c = mix(c,orange,1.-smoothstep(0.079,0.079+w,abs(y-1.64)));
	float spitze = abs(p.x);
	if (spitze > 3.4) {
		c = mix(elfenbein,orange,smoothstep(7.5,7.53,spitze));
		c = mix(c,petrol,1.-smoothstep(0.053,0.078,abs(spitze-7.31)));
	}
	if (leitwerk) {
		c = mix(petrol,orange,smoothstep(3.96,4.0,p.y));
		vec2 q = vec2(p.z+4.96+0.38*(p.y-3.57),p.y-3.57);
		float berg = max(0.28-abs(q.x-0.09)*1.13,0.11-abs(q.x+0.23)*1.19);
		float streifen = smoothstep(berg-0.15,berg-0.12,q.y)*(1.-smoothstep(berg,berg+0.03,q.y));
		c = mix(c,elfenbein,streifen);
	}
	vec2 uv = vec2(p.z+p.x*0.36,p.y+p.x*0.5);
	float fleck = texture(patina,uv*vec2(0.19,0.65)).r;
	float naht = abs(fract((p.z+0.02)*1.46)-0.5);
	c *= 0.79+0.22*fleck-0.19*(1.-smoothstep(0.,0.019,naht))*(1.-smoothstep(0.012,0.058,fwidth(p.z)));
	ALBEDO = c;
	METALLIC = 0.14;
	ROUGHNESS = 0.46+0.34*fleck;
}
