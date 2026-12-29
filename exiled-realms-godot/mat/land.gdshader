shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// The whole land from three pictures: height, how much of ground layers 1-4 (forest, rock, cobbles, earth; the rest is meadow), and tint.
// Every square uses the same flat mesh, lifted here. The far version sinks out of sight close to the camera.
uniform sampler2D hm : filter_nearest, repeat_disable; uniform sampler2D wm : filter_linear_mipmap, repeat_disable; uniform sampler2D tm : filter_linear_mipmap, repeat_disable; uniform float far_land = 0.0; uniform vec2 org = vec2(384.0, 512.0); global uniform vec3 eye; global uniform float dusk;
uniform sampler2D a0 : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D a1 : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D a2 : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D a3 : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D a4 : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D n0 : repeat_enable, filter_linear_mipmap; uniform sampler2D n1 : repeat_enable, filter_linear_mipmap; uniform sampler2D n2 : repeat_enable, filter_linear_mipmap; uniform sampler2D n3 : repeat_enable, filter_linear_mipmap; uniform sampler2D n4 : repeat_enable, filter_linear_mipmap;
uniform float frost = 0.0; // 1: nothing green grows here
uniform sampler2D stain : repeat_enable, filter_linear_mipmap;
varying vec2 p;
float ht(ivec2 c) { return texelFetch(hm, clamp(c, ivec2(0), ivec2(767)), 0).r; }
void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX.x, 0.0, VERTEX.z, 1.0)).xz; ivec2 c = ivec2(round(p + org)); int o = far_land > .5 ? 3 : 1;
	NORMAL = normalize(vec3(ht(c - ivec2(o, 0)) - ht(c + ivec2(o, 0)), 2.0 * float(o), ht(c - ivec2(0, o)) - ht(c + ivec2(0, o))));
	VERTEX.y = ht(c) + VERTEX.y; if (far_land > .5) VERTEX.y -= .4 + 9.0 * (1.0 - smoothstep(130.0, 168.0, distance(p, eye.xz)));
}
void fragment() {
	vec2 mu = (p + org + .5) / 768.0; vec4 w = texture(wm, mu); vec3 tint = texture(tm, mu).rgb; float w0 = clamp(1.0 - w.x - w.y - w.z - w.w, 0.0, 1.0); vec2 dx = dFdx(p), dy = dFdy(p); vec3 c = vec3(0.0); vec4 n = vec4(0.0); float s = 0.0; float far = smoothstep(12.0, 55.0, length(VERTEX));
	vec3 m = texture(stain, p * .031).rgb; float f = texture(stain, p * .23 + .3).b; mat2 R = mat2(vec2(.8, .6), vec2(-.6, .8));
	// close pictures repeat, so a turned and larger copy takes over with distance
	if (w0 > .01) { const float k = .36; vec4 a = mix(textureGrad(a0, p * k, dx * k, dy * k), texture(a0, R * p * .083), .30 + .55 * far); float q = w0 * w0 * (a.a + .15); c += a.rgb * mix(vec3(.80, .95, .72), vec3(1.10, 1.06, .92), m.r) * q; n += textureGrad(n0, p * k, dx * k, dy * k) * q; s += q; }
	if (w.x > .01) { const float k = .40; vec4 a = mix(textureGrad(a1, p * k, dx * k, dy * k), texture(a1, R * p * .11), .22 + .5 * far); float q = w.x * w.x * (a.a + .15); vec3 e = mix(a.rgb, a.rgb * vec3(.55, .95, .45) + vec3(.004, .012, .002), smoothstep(.45, .68, m.b)); c += e * q; n += textureGrad(n1, p * k, dx * k, dy * k) * q; s += q; }
	if (w.y > .01) { const float k = .10; vec4 a = mix(textureGrad(a2, p * k, dx * k, dy * k), textureGrad(a2, p * .31, dx * .31, dy * .31), .4 * (1.0 - far)); float q = w.y * w.y * (a.a + .15); c += mix(a.rgb, a.rgb * vec3(.62, .82, .42), (1.0 - frost) * smoothstep(.48, .70, m.r) * .7) * q; n += textureGrad(n2, p * k, dx * k, dy * k) * q; s += q; }
	if (w.z > .01) { const float k = .40; vec4 a = textureGrad(a3, p * k, dx * k, dy * k); float q = w.z * w.z * (a.a + .15); vec3 e = a.rgb * mix(.74, 1.14, m.b); e = mix(e, vec3(.052, .066, .022), smoothstep(.55, .25, a.a) * smoothstep(.45, .66, m.r) * .75); c += e * q; n += textureGrad(n3, p * k, dx * k, dy * k) * q; s += q; }
	if (w.w > .01) { const float k = .42; vec4 a = mix(textureGrad(a4, p * k, dx * k, dy * k), texture(a4, R * p * .13), .25 + .4 * far); float q = w.w * w.w * (a.a + .15); c += a.rgb * mix(.78, 1.12, m.g) * q; n += textureGrad(n4, p * k, dx * k, dy * k) * q; s += q; }
	s = max(s, .0001); c /= s; n /= s; vec2 t = (n.xy * 2.0 - 1.0) * mix(1.35, .6, far); vec3 g = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; g = normalize(g + vec3(t.x, 0.0, -t.y) * .8);
	NORMAL = normalize((VIEW_MATRIX * vec4(g, 0.0)).xyz); ALBEDO = c * tint * mix(.82, 1.16, f) * (1.0 - .34 * min(dusk, 1.0) * clamp(1.0 - w.z * 1.4, 0.0, 1.0)); ROUGHNESS = clamp(n.a, .3, 1.0); SPECULAR = .3;
}
