shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Tree trunks: the wall material, folded away far from the camera, where a painted picture of the tree takes over. Also: a photo material plus rain streaks, stains and moss, so no two walls look the same. COLOR = baked shade.
uniform sampler2D albedo : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D bump : hint_normal, repeat_enable, filter_linear_mipmap; uniform sampler2D orm : repeat_enable, filter_linear_mipmap; uniform sampler2D stain : repeat_enable, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0); uniform float grime = .5; uniform float moss = .3; uniform float deep = 1.2;
global uniform vec3 eye; global uniform float crown; varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); if (distance(MODEL_MATRIX[3].xz, eye.xz) > crown) VERTEX = vec3(0.0); }
void fragment() {
	vec4 a = texture(albedo, UV); vec3 o = texture(orm, UV).rgb; float side = wp.x + wp.z; vec3 b = texture(stain, vec2(side * .061, wp.y * .083)).rgb; float r = texture(stain, vec2(side * .31, wp.y * .10)).g; float d = texture(stain, UV * .9 + .4).b;
	float up = clamp(wn.y, 0.0, 1.0); vec3 c = a.rgb * tint.rgb; c *= mix(1.0, mix(.62, 1.18, b.r), grime); c *= mix(1.0, mix(.72, 1.10, r), grime * (1.0 - up)); c *= mix(1.0, mix(.80, 1.14, d), .7);
	float g = moss * smoothstep(.44, .72, b.r * .55 + d * .45 + (1.0 - o.r) * .22 + up * .10); c = mix(c, vec3(.050, .078, .018) * (.6 + a.g * 1.4), g);
	ALBEDO = c * COLOR.rgb; NORMAL_MAP = texture(bump, UV).rgb; NORMAL_MAP_DEPTH = deep; ROUGHNESS = mix(o.g, .95, g); AO = o.r; AO_LIGHT_AFFECT = .4; SPECULAR = .35;
}
