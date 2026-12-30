shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
void fragment() {
	vec2 uv = abs(UV * 2.0 - 1.0);
	float d = length(max(uv-vec2(0.21),vec2(0.0)));
	float deckung = 1.0-smoothstep(0.025,0.78,d);
	ALBEDO = vec3(0.003,0.006,0.012);
	ALPHA = deckung * 0.57;
}
