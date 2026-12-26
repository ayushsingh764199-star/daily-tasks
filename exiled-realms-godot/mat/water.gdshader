shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D n1 : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 deep : source_color = vec3(.06, .20, .22);
uniform vec3 shallow : source_color = vec3(.30, .48, .40);
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz; vec3 a = texture(n1, p * .11 + TIME * .012).xyz, b = texture(n1, p * .23 - TIME * .017).xyz; NORMAL_MAP = (a + b) * .5; NORMAL_MAP_DEPTH = .35;
	float d = length(p - vec2(34.0, 20.0)); float e = smoothstep(12.5, 5.0, d); ALBEDO = mix(shallow, deep, e); ROUGHNESS = .06; METALLIC = 0.0; SPECULAR = .6; ALPHA = mix(.35, .93, e);
}
