shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float sway = .05;
uniform float bend = 1.0;
global uniform float wind; global uniform float dusk; global uniform vec3 eye; global uniform float crown;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float s = sin(TIME * 1.4 + w.x * .35 + w.z * .27) + .5 * sin(TIME * 3.1 + w.x * 1.3 + w.y * 1.7);
	VERTEX.xz += s * sway * wind * bend; VERTEX.y += .3 * s * sway * wind; if (distance(MODEL_MATRIX[3].xz, eye.xz) > crown) VERTEX = vec3(0.0);
}
void fragment() {
	float n = length(VERTEX); if (n < 3.2 && fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.9898, 78.233))) * 43758.5453) > smoothstep(1.4, 3.2, n)) discard; // twigs in front of the camera melt away
	vec4 t = texture(tex, UV); ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = .42; ALPHA_ANTIALIASING_EDGE = .3; ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(tex, 0));
	vec3 c = COLOR.rgb * COLOR.rgb * t.rgb; c = mix(c, vec3(dot(c, vec3(.3, .6, .1))) * vec3(.5, .6, .72), min(dusk, 1.0) * .45) * (1.0 - .38 * min(dusk, 1.0)); ALBEDO = c * 1.25; AO = COLOR.a; AO_LIGHT_AFFECT = .5; ROUGHNESS = .9; if (!FRONT_FACING) NORMAL = -NORMAL;
	BACKLIGHT = c * 1.1 * COLOR.a;
}
