shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Painted and sculpted characters. COLOR.a holds baked soft shadow; CUSTOM0 = roughness, metal, glow, skin/cloth softness.
uniform sampler2D detail : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 rim_color : source_color = vec3(1.0, .9, .78);
uniform float rim_power = .9;
uniform float flash = 0.0;
uniform float glow = 3.0;
global uniform float fill;
varying vec4 pr; varying vec3 bp; varying vec3 bn;
vec3 lin(vec3 c) { return mix(pow((c + .055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(.04045))); }
vec3 bump(vec3 n, vec3 v, vec2 uv, vec2 t) { vec3 a = dFdx(v), b = dFdy(v); vec2 c = dFdx(uv), d = dFdy(uv); vec3 q = cross(b, n), r = cross(n, a); vec3 T = q * c.x + r * d.x, B = q * c.y + r * d.y; float m = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-12)); return normalize(n + (T * t.x + B * t.y) * m); }
void vertex() { pr = CUSTOM0; bp = CUSTOM1.xyz; bn = NORMAL; }
void fragment() {
	vec3 a = abs(normalize(bn)); vec2 uv = a.x > a.y && a.x > a.z ? bp.zy : a.y > a.z ? bp.xz : bp.xy;
	vec2 d = texture(detail, uv * 3.2).xy * 2.0 - 1.0; vec2 e = texture(detail, uv * 1.1 + .37).xy * 2.0 - 1.0; float g = (d.x + d.y) * .5; float worn = smoothstep(-.25, .35, e.x + e.y + g);
	float far = clamp(length(VERTEX) * .10, 0.0, 1.0); float hard = (1.0 - pr.z);
	vec3 c = lin(COLOR.rgb) * tint.rgb * 1.2 + .004; c *= 1.0 + g * .5 * (1.0 - pr.w) * hard; c = mix(c, c * mix(.62, 1.22, worn), pr.y * hard + .25 * (1.0 - pr.w) * hard);
	NORMAL = bump(normalize(NORMAL), VERTEX, uv, (d * .55 + e * .30) * (1.0 - pr.w * .7) * hard * (1.0 - far));
	ALBEDO = c; AO = COLOR.a; AO_LIGHT_AFFECT = .5;
	ROUGHNESS = mix(clamp(pr.x + g * .15, .45, 1.0), mix(.62, .36, worn), pr.y * hard); METALLIC = pr.y * .85; SPECULAR = .35;
	EMISSION = c * pr.z * pr.z * glow + vec3(1.0, .55, .3) * flash;
	BACKLIGHT = c * vec3(1.0, .5, .4) * pr.w * .35;
	float fr = clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0); EMISSION += (c + .004) * fill * COLOR.a * (.35 + .65 * fr); float f = pow(1.0 - fr, 3.0);
	vec3 up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	EMISSION += rim_color * f * rim_power * COLOR.a * clamp(up.y * .5 + .55, 0.0, 1.0) * .10;
}
