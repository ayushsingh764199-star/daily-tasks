shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Five ground layers. COLOR.rgb = tint, CUSTOM0 = how much of layers 1-4 (forest, rock, cobbles, earth); the rest is meadow.
uniform sampler2D a0 : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D a1 : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D a2 : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D a3 : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D a4 : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D n0 : repeat_enable, filter_linear_mipmap; uniform sampler2D n1 : repeat_enable, filter_linear_mipmap; uniform sampler2D n2 : repeat_enable, filter_linear_mipmap; uniform sampler2D n3 : repeat_enable, filter_linear_mipmap; uniform sampler2D n4 : repeat_enable, filter_linear_mipmap;
varying vec2 p; varying vec4 w; varying vec3 tint;
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; w = CUSTOM0; tint = COLOR.rgb; }
void fragment() {
	float w0 = clamp(1.0 - w.x - w.y - w.z - w.w, 0.0, 1.0); vec2 dx = dFdx(p), dy = dFdy(p); vec3 c = vec3(0.0); vec4 n = vec4(0.0); float s = 0.0;
	if (w0 > .01) { const float k = .16; vec4 a = textureGrad(a0, p * k, dx * k, dy * k); float q = w0 * w0 * (a.a + .15); c += a.rgb * q; n += textureGrad(n0, p * k, dx * k, dy * k) * q; s += q; }
	if (w.x > .01) { const float k = .15; vec4 a = textureGrad(a1, p * k, dx * k, dy * k); float q = w.x * w.x * (a.a + .15); c += a.rgb * q; n += textureGrad(n1, p * k, dx * k, dy * k) * q; s += q; }
	if (w.y > .01) { const float k = .07; vec4 a = textureGrad(a2, p * k, dx * k, dy * k); float q = w.y * w.y * (a.a + .15); c += a.rgb * q; n += textureGrad(n2, p * k, dx * k, dy * k) * q; s += q; }
	if (w.z > .01) { const float k = .32; vec4 a = textureGrad(a3, p * k, dx * k, dy * k); float q = w.z * w.z * (a.a + .15); c += a.rgb * q; n += textureGrad(n3, p * k, dx * k, dy * k) * q; s += q; }
	if (w.w > .01) { const float k = .22; vec4 a = textureGrad(a4, p * k, dx * k, dy * k); float q = w.w * w.w * (a.a + .15); c += a.rgb * q; n += textureGrad(n4, p * k, dx * k, dy * k) * q; s += q; }
	s = max(s, .0001); c /= s; n /= s; vec2 t = (n.xy * 2.0 - 1.0) * 1.2; vec3 g = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; g = normalize(g + vec3(t.x, 0.0, -t.y) * .8);
	NORMAL = normalize((VIEW_MATRIX * vec4(g, 0.0)).xyz); ALBEDO = c * tint; ROUGHNESS = clamp(n.a, .3, 1.0); SPECULAR = .3;
}
