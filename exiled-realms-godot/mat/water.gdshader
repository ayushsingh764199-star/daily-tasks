shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled;
// All still water lies at one height. The alpha of the tint picture says how deep it is.
uniform sampler2D n1 : hint_normal, repeat_enable, filter_linear_mipmap; uniform sampler2D tm : filter_linear, repeat_disable;
uniform vec2 org = vec2(384.0, 512.0); uniform vec3 deep : source_color = vec3(.045, .17, .20); uniform vec3 shallow : source_color = vec3(.30, .46, .38);
global uniform float wind; varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz; vec3 a = texture(n1, p * .11 + TIME * .012).xyz, b = texture(n1, p * .23 - TIME * .017).xyz; NORMAL_MAP = (a + b) * .5; NORMAL_MAP_DEPTH = .35;
	float d = texture(tm, (p + org + .5) / 768.0).a; if (d < .01) discard; float e = smoothstep(.05, .85, d); float foam = smoothstep(.12, .02, d) * smoothstep(.45, .62, a.x * .6 + b.y * .4 + .06 * sin(TIME * 1.2 + d * 60.0));
	ALBEDO = mix(mix(shallow, deep, e), vec3(.8, .84, .82), foam * .6); ROUGHNESS = mix(.05, .6, foam); METALLIC = 0.0; SPECULAR = .6; ALPHA = mix(.28, .94, e) * smoothstep(.0, .05, d) + foam * .25;
	if (!FRONT_FACING) { NORMAL = -NORMAL; ALBEDO = vec3(.35, .62, .62); EMISSION = vec3(.10, .22, .22) * (.6 + .8 * smoothstep(.45, .75, a.x * .5 + b.y * .5)); ALPHA = .55; } // the surface seen from below
}
