shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// A painted picture of a tree that always turns to the camera. Close by, the real tree stands in its place. INSTANCE_CUSTOM: which tree, its shade.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
global uniform vec3 eye; global uniform float crown; global uniform float dusk; varying vec3 tint; uniform float glow = 0.0;
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[1].xyz); vec3 d = normalize(vec3(eye.x - c.x, 0.0, eye.z - c.z) + vec3(.0001)); vec3 r = vec3(d.z, 0.0, -d.x); float side = INSTANCE_CUSTOM.y > .5 ? -1.0 : 1.0;
	vec3 p = c + (r * VERTEX.x + vec3(0.0, VERTEX.y, 0.0)) * s * INSTANCE_CUSTOM.z; if (distance(c.xz, eye.xz) < crown - 1.0) p = c;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz; NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * normalize(d * .45 + r * VERTEX.x * .0 + r * (UV.x - .5) * 1.3 + vec3(0.0, .35 + .6 * (1.0 - UV.y), 0.0)));
	if (side < 0.0) UV.x = 1.0 - UV.x; float k = floor(INSTANCE_CUSTOM.x + .5); UV = (UV * .984 + .008 + vec2(mod(k, 4.0), floor(k / 4.0))) * vec2(.25, .5); tint = vec3(.86 + .28 * INSTANCE_CUSTOM.w);
}
void fragment() { vec4 t = texture(tex, UV); ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = .38; vec3 c = t.rgb * tint; c = mix(c, vec3(dot(c, vec3(.3, .6, .1))) * vec3(.5, .6, .72), min(dusk, 1.0) * .45) * (1.0 - .38 * min(dusk, 1.0)); ALBEDO = c; ROUGHNESS = .95; BACKLIGHT = c * .5; EMISSION = t.rgb * glow; if (!FRONT_FACING) NORMAL = -NORMAL; }
