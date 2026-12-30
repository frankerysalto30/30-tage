shader_type spatial;
// Raue, angefrorene Flasche mit geprägten Ringen und einem umlaufenden Etikett.
uniform bool papier = false;
uniform bool whisky = false;
varying vec3 p;
void vertex(){ p = VERTEX; }
void fragment(){
	float y = p.y;
	float a = max(fwidth(y),0.0001);
	float rand = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	vec3 grund = whisky ? vec3(0.184,0.055,0.013) : vec3(0.19,0.41,0.57);
	float rille = cos(y*433.)*(1.-smoothstep(0.155,0.16,y))*smoothstep(0.01,0.014,y);
	if (papier) {
		float v = whisky ? (y-0.04)/0.086 : (y-0.085)/0.051;
		float x = atan(p.z,p.x);
		float kamm = 0.51+0.12*sin(5.*x)+0.085*abs(sin(11.*x));
		float weich = a*26.;
		vec3 farbe = whisky ? vec3(0.19,0.028,0.019) : vec3(0.012,0.131,0.202);
		ALBEDO = mix(farbe,vec3(0.86,0.9,0.83),smoothstep(kamm-weich,kamm+weich,v));
		float streifen = 1.-smoothstep(0.02,0.02+weich,abs(v-0.16));
		ALBEDO = mix(ALBEDO,vec3(0.95,0.48,0.12),streifen);
		ROUGHNESS = 0.66;
	} else {
		ALBEDO = mix(grund,vec3(0.64,0.78,0.84),rand*0.68);
		if (!whisky) ALBEDO *= 0.92+0.14*rille;
		float hals = whisky ? 0.26 : 0.215;
		if (y > hals-0.0004) {
			float loch = 1.-smoothstep(0.009,0.012,length(p.xz));
			ALBEDO = mix(ALBEDO,vec3(0.008,0.017,0.023),loch);
		}
		ROUGHNESS = 0.2+0.19*rand;
		SPECULAR = 0.74;
	}
}
