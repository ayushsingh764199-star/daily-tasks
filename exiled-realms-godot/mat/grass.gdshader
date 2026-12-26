shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// Plants from one painted sheet. INSTANCE colour = tint, its alpha = which plant (0-7). UV2.x = 1 for the fine blades close to the hero.
uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
global uniform float wind;
global uniform vec3 hero; global uniform float dusk;
varying float h; varying float fine; varying flat float kind;
void vertex() {
	kind = floor(COLOR.a * 8.0 + .01); fine = UV2.x; h = 1.0 - UV.y; if (fine > .5 && kind > 1.5 && kind != 5.0) VERTEX = vec3(0.0);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float g = sin(TIME * .55 + w.x * .06 + w.z * .045); float s = (sin(TIME * 1.5 + w.x * .35 + w.z * .27) + .5 * sin(TIME * 3.3 + w.x * 1.7) + 1.6 * max(g, 0.0)) * .11 * wind * h * h;
	vec2 d = w.xz - hero.xz; float k = 1.0 - smoothstep(.25, .95, length(d)); vec2 p = normalize(d + .001) * k * .26 * h; vec3 o = vec3(s + p.x, -k * .20 * h, s * .6 + p.y);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * o; NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), .8));
	UV = (UV * .992 + .004 + vec2(mod(kind, 4.0), floor(kind / 4.0))) * vec2(.25, .5);
}
void fragment() {
	vec3 c;
	if (fine > .5) c = mix(vec3(.030, .062, .010), kind > 4.5 ? vec3(.30, .24, .11) : vec3(.17, .22, .06), h * h) * COLOR.rgb * 1.6;
	else { vec4 t = texture(sheet, UV); ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = .36; c = t.rgb * COLOR.rgb * 1.18; }
	c = mix(vec3(dot(c, vec3(.3, .6, .1))), c, .82) * vec3(1.03, .97, .95); c *= mix(.45, 1.12, smoothstep(0.0, .7, h)); c = max(mix(c, vec3(dot(c, vec3(.3, .6, .1))) * vec3(.50, .62, .70), clamp(dusk, 0.0, 1.0) * .40) * (1.0 - .22 * dusk), vec3(0.0)); ALBEDO = c; ROUGHNESS = .95; AO = mix(.40, 1.0, h); BACKLIGHT = c * .55 * h * (1.0 - .45 * min(dusk, 1.0)); if (!FRONT_FACING) NORMAL = -NORMAL;
}
