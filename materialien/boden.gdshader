shader_type spatial;
// Steinboden mit Naesse und hereingewehtem Schnee
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normale : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
uniform sampler2D schnee : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 loch = vec3(4.0, 0.0, -9.0);
uniform float verwehung = 0.0;
global uniform float tageslicht;
varying vec3 welt;
void vertex() { welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = welt.xz / 2.4;
	vec3 r = texture(rauschen, welt.xz / 9.0).rgb;
	float fein = texture(rauschen, welt.xz / 1.7).b;
	vec3 o = texture(orm, uv).rgb;
	float d = length((welt.xz - loch.xz) * vec2(0.8, 1.0));
	float fenster = (1.0 - smoothstep(0.0, 4.5, welt.z + 9.0));
	float sn = smoothstep(0.42, 0.62, r.r * 0.55 + fein * 0.35 + (1.0 - smoothstep(0.8, 6.0, d)) * (0.55 + verwehung) + fenster * 0.22 - 0.18);
	float nass = smoothstep(0.50, 0.62, r.g * 0.8 + fenster * 0.2 + (1.0 - smoothstep(2.0, 9.0, d)) * 0.18);
	float dreck = smoothstep(0.45, 0.75, r.r);
	vec3 c = texture(farbe, uv).rgb;
	c *= mix(1.0, 0.72, dreck) * mix(1.0, 0.6, nass);
	// Eingelassene Markierung um das Gepäckband, ohne zusätzliche Flächen.
	vec2 lokal = welt.xz - vec2(-0.6, 0.6);
	float rand = length(vec2(max(abs(lokal.x) - 3.5, 0.0), lokal.y)) - 2.14;
	float aa = max(fwidth(rand), 0.002);
	float linie = 1.0 - smoothstep(0.045-aa, 0.045+aa, abs(rand-0.42));
	float strich = 1.0 - smoothstep(0.013-aa, 0.013+aa, abs(rand-0.57));
	float halle = 1.0 - step(0.2, abs(welt.y));
	float abrieb = smoothstep(0.17, 0.56, fein + 0.22*r.r);
	c *= mix(1.0, 0.42+0.58*smoothstep(-0.04, 0.34, rand), halle);
	c = mix(c, vec3(0.68,0.34,0.055), max(linie,strich)*abrieb*halle);
	// Steinintarsien und abgetretene Haltelinien vor den Schaltern.
	vec2 pos = welt.xz;
	vec2 pixel = max(fwidth(pos),vec2(0.001));
	float schalter = 1.-smoothstep(9.49,9.52,abs(pos.x+4.5));
	float vorplatz = schalter*(1.-smoothstep(2.03,2.06,abs(pos.y-28.68)));
	float spur = abs(fract((pos.x+4.5)/2.7+0.5)-0.5)*2.7;
	float gelb = 1.-smoothstep(0.034,0.034+pixel.y,abs(pos.y-26.85));
	gelb *= 1.-smoothstep(0.79,0.805+pixel.x,spur);
	float gate = abs(abs(pos.x-27.)-5.5);
	float insel = (1.-smoothstep(2.32,2.35,gate))*(1.-smoothstep(1.91,1.94,abs(pos.y+7.)));
	float linse = 1.-smoothstep(0.03,0.03+pixel.y,abs(pos.y+5.23));
	c *= mix(vec3(1.),vec3(0.33,0.39,0.45),halle*max(vorplatz,insel));
	c = mix(c,vec3(0.83,0.46,0.113),vorplatz*gelb*abrieb*halle);
	c = mix(c,vec3(0.14,0.54,0.51),insel*linse*abrieb*halle);
	// Lokale Kontaktverschattung am Fuß der vier Säulen und des Bandes.
	vec2 pfosten = abs(vec2(abs(welt.x)-8.5, abs(welt.z+0.3)-4.9)) - vec2(0.37);
	float fuss = length(max(pfosten,vec2(0.0)));
	float kontakt = (1.0 - smoothstep(0.0,0.42,fuss)) * halle;
	float randlicht = (1.0 - smoothstep(-0.2,0.17,rand)) * halle;
	kontakt = max(kontakt,randlicht * 0.68);
	c *= 1.0 - kontakt * 0.36;
	// Licht aus den 2,6 m breiten Fensterfeldern der Gepäckhalle.
	float saal = halle*(1.-smoothstep(12.5,13.,abs(welt.x)))*(1.-smoothstep(8.5,9.,abs(welt.z)));
	float tiefe = welt.z+9.;
	float strebe = abs(fract((welt.x-tiefe*0.41)/2.6+0.5)-0.5)*2.6;
	float weich = 0.095 + 0.048*max(0.,tiefe);
	float feld = smoothstep(0.,weich,strebe)*(1.-smoothstep(5.5,10.5,tiefe));
	float licht = feld*(1.-0.65*(1.-smoothstep(0.,0.55,abs(tiefe-5.8))));
	// Die Lichtfelder spiegeln sich nur bei passendem Blickwinkel im Schmelzwasser.
	vec3 blick = normalize(CAMERA_POSITION_WORLD-welt);
	float weg = tiefe/max(0.01,blick.z);
	vec2 spiegel = vec2(welt.x-weg*blick.x,weg*blick.y) + (r.rg-0.5)*0.15 + (fein-0.5)*0.095;
	float rahmen = abs(fract(spiegel.x/2.6+0.5)-0.5)*2.6;
	float glas = smoothstep(0.01,0.18,rahmen)*smoothstep(0.0,0.2,abs(spiegel.y-3.1));
	glas *= (1.-smoothstep(4.65,5.25,spiegel.y))*(1.-smoothstep(12.5,13.,abs(spiegel.x)))*smoothstep(0.05,0.18,blick.z);
	float feuchte = smoothstep(0.29,0.72,r.g*0.65+fein*0.28+0.18*fenster);
	EMISSION = vec3(0.46,0.74,0.98)*tageslicht*saal*(0.085*licht*c+glas*feuchte*0.105)*(1.-kontakt)*(1.-sn);
	c *= mix(1.,0.73+0.34*licht,saal*tageslicht);
	float rauh = mix(clamp(o.g + dreck * 0.22 + 0.08, 0.0, 1.0), 0.19, max(nass,feuchte*saal*0.76));
	ALBEDO = mix(c, texture(schnee, welt.xz / 1.5).rgb, sn);
	ROUGHNESS = mix(max(rauh, 0.16 + 0.18 * smoothstep(8.0, 30.0, length(VERTEX))), 0.85, sn);
	SPECULAR = 0.5;
	AO = o.r * (1.0 - kontakt * 0.65);
	NORMAL_MAP = texture(normale, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.52, 0.15, max(nass, sn));
}
