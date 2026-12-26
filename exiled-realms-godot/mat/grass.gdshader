shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
global uniform float wind;
global uniform vec3 hero;
varying float h;
void vertex() {
	h = UV.y; vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float s = (sin(TIME * 1.5 + w.x * .35 + w.z * .27) + .5 * sin(TIME * 3.3 + w.x * 1.7)) * .10 * wind * h * h;
	vec2 d = w.xz - hero.xz; float k = 1.0 - smoothstep(.25, .85, length(d)); vec2 p = normalize(d + .001) * k * .22 * h; vec3 o = vec3(s + p.x, -k * .16 * h, s * .6 + p.y);
	VERTEX += (inverse(mat3(MODEL_MATRIX)) * o); NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), .75));
}
void fragment() {
	vec3 c = COLOR.rgb * 2.1; c *= mix(.55, 1.2, h); ALBEDO = c; ROUGHNESS = .95; AO = mix(.45, 1.0, h); BACKLIGHT = c * .9 * h; if (!FRONT_FACING) NORMAL = -NORMAL;
}
