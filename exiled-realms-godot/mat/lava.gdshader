shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled;
// Slow lava: a dark crust that drifts, with light in the cracks. The alpha of the tint picture says where it lies.
uniform sampler2D n1 : repeat_enable, filter_linear_mipmap; uniform sampler2D st : repeat_enable, filter_linear_mipmap; uniform sampler2D tm : filter_linear, repeat_disable; uniform vec2 org = vec2(384.0, 512.0); uniform float falls = 0.0; global uniform float dusk; varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz; float d = 1.0; if (falls < .5) { d = texture(tm, (p + org + .5) / 768.0).a; if (d < .01) discard; } else { p = vec2(UV.x, UV.y * .45 + TIME * .55); }
	vec2 q = p + (texture(st, p * .021 + TIME * .0016).rg - .5) * 5.0; float a = texture(st, q * .061 + vec2(TIME * .0045, 0.0)).b, b = texture(st, q * .163 - vec2(TIME * .006, TIME * .003)).r;
	float c = abs(a - .5) * 2.0 + abs(b - .5) * .7; float hot = 1.0 - smoothstep(.06, .40, c); hot = max(hot, (1.0 - smoothstep(.05, .75, d)) * .85); hot = mix(hot, .35 + .6 * hot, falls);
	vec3 n = texture(n1, q * .16).xyz; NORMAL_MAP = n; NORMAL_MAP_DEPTH = .9 * (1.0 - hot);
	vec3 glow = mix(vec3(.55, .035, .004), vec3(1.0, .34, .03), smoothstep(.15, .7, hot)); glow = mix(glow, vec3(1.0, .55, .12), smoothstep(.8, 1.0, hot));
	ALBEDO = mix(vec3(.045, .036, .036), vec3(.3, .08, .02), hot); EMISSION = glow * hot * (1.05 + .25 * sin(TIME * .8 + p.x * .2 + p.y * .13)); ROUGHNESS = mix(.82, .5, hot); SPECULAR = .3;
}
