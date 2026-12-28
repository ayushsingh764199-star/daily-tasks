shader_type spatial;
render_mode specular_schlick_ggx, cull_back;
// Crystal: light that comes from inside, brighter at the edges and tips. The vertex colour is the inner shade; its alpha picks the hue on grown clusters.
uniform vec3 hue_a : source_color = vec3(.50, .28, .95); uniform vec3 hue_b : source_color = vec3(.20, .62, .95); uniform float mixed = 0.0; uniform float power = 1.0; varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = mix(hue_a, hue_b, mixed > .5 ? COLOR.a : 0.0); float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2); float vein = .5 + .5 * sin(w.y * 3.1 + w.x * 1.7 + sin(w.z * 2.3) * 2.0);
	float s = COLOR.r * COLOR.r; ALBEDO = c * (.30 + .35 * s); EMISSION = (c * (.16 + .42 * s + .22 * vein * s) + mix(c, vec3(1.0), .45) * f * .42) * power * (1.0 + .10 * sin(TIME * .7 + w.x * .4 + w.z * .3));
	ROUGHNESS = .12; METALLIC = 0.0; SPECULAR = .75;
}
