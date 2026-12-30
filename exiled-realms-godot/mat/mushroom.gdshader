shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_schlick_ggx;
// A mushroom's cap. UV.x goes round it, UV.y from the middle of the top (0) to the rim (1) and on underneath to the stem (2). The vertex colour is the shade; its alpha picks the hue on grown ones.
uniform vec3 hue_a : source_color = vec3(.42, .22, .80); uniform vec3 hue_b : source_color = vec3(.12, .62, .74); uniform vec3 gill : source_color = vec3(1.0, .56, .24); uniform float warm = 0.0; uniform float mixed = 0.0; uniform float power = 1.0; varying vec3 w;
float hs(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hs(i), hs(i + vec2(1.0, 0.0)), f.x), mix(hs(i + vec2(0.0, 1.0)), hs(i + vec2(1.0, 1.0)), f.x), f.y); }
void fragment() {
	vec3 c = mix(hue_a, hue_b, mixed > .5 ? COLOR.a : 0.0); c = mix(c, vec3(dot(c, vec3(.3, .5, .2))), .22); float s = COLOR.r; float v = UV.y; float beat = .90 + .10 * sin(TIME * .8 + floor(w.x * .1) + w.z * .15);
	float n = vn(vec2(UV.x * 26.0, v * 9.0)) * .6 + vn(vec2(UV.x * 90.0, v * 26.0)) * .4; // skin, not plastic
	if (v <= 1.001) {
		vec2 q = vec2(UV.x * 14.0, v * 5.0); vec2 id = floor(q); vec2 f = fract(q) - .5 - .28 * (vec2(hs(id), hs(id + 7.3)) - .5); float r = .14 + .18 * hs(id + 3.1); float spot = (1.0 - smoothstep(r * .5, r, length(f * vec2(max(v, .15) * 1.25, 1.0)) + (n - .5) * .16)) * step(.56, hs(id + 11.7)) * step(.12, v) * step(v, .9);
		vec3 top = mix(c * .26, c * .66 + .03, smoothstep(.05, 1.0, v)) * (.62 + .66 * n); top = mix(top, vec3(.50, .46, .56) * (.7 + .5 * n), spot * .75);
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0); ALBEDO = top * s; EMISSION = (c * (.035 + .20 * smoothstep(.70, 1.0, v)) + c * rim * .16) * (.7 + .6 * n) * s * power * beat;
	} else {
		float a = UV.x * 150.0; float k = clamp(fwidth(a) * 1.4, 0.0, 1.0); float g = mix(smoothstep(.12, .62, abs(fract(a) * 2.0 - 1.0)), .56, k); float in_ = v - 1.0; vec3 l = mix(c, gill, mixed > .5 ? step(COLOR.a, .15) : warm);
		ALBEDO = l * (.35 + .30 * g); EMISSION = mix(l, vec3(1.0), .12) * (.30 + .42 * g) * (.42 + .85 * in_) * (.45 + .55 * s) * power * beat;
	}
	ROUGHNESS = .62; SPECULAR = .30; BACKLIGHT = c * .25;
}
