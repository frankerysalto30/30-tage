shader_type spatial;
// Lackierung der abgestellten Maschine in lokalen Modellkoordinaten.
uniform sampler2D flecken : repeat_enable, filter_linear_mipmap;
uniform bool heck = false;
varying vec3 p;
void vertex(){ p = VERTEX; }
void fragment(){
	vec3 blau = vec3(0.012,0.074,0.112);
	vec3 gold = vec3(0.94,0.31,0.041);
	vec3 weiss = vec3(0.74,0.79,0.83);
	float y = p.y-0.037*pow(max(p.x-8.,0.),2.);
	float a = max(fwidth(y),0.008);
	vec3 lack = mix(blau,weiss,smoothstep(2.94-a,2.94+a,y));
	lack = mix(lack,gold,1.-smoothstep(0.064,0.064+a,abs(y-3.13)));
	if (heck) {
		vec2 q = vec2(p.x-0.54*(p.y-5.5)-13.85,p.y-7.9);
		float spitze = max(1.02-abs(q.x+0.5)*1.48,0.57-abs(q.x-0.46)*1.44);
		lack = mix(blau,weiss,1.-smoothstep(spitze-a,spitze+a,q.y));
		lack = mix(lack,blau,1.-smoothstep(spitze-0.64-a,spitze-0.64+a,q.y));
		lack = mix(lack,gold,1.-smoothstep(0.395,0.395+a,length(q-vec2(0.42,0.88))));
		lack = mix(lack,gold,smoothstep(10.47-a,10.47+a,p.y));
	}
	vec2 uv = vec2(p.x+p.z*0.52,p.y+p.z*0.28);
	float naht = abs(fract(uv.x*0.75)-0.5);
	float schmutz = texture(flecken,uv*vec2(0.77,0.13)).r;
	lack *= 0.81+0.21*schmutz-0.19*(1.-smoothstep(0.,0.022,naht))*(1.-smoothstep(0.02,0.09,fwidth(uv.x)));
	ALBEDO = lack;
	ROUGHNESS = 0.52+0.28*schmutz;
	METALLIC = 0.19;
}
