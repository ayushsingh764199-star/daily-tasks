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
void vertex() { pr = CUSTOM0; bp = CUSTOM1.xyz; bn = NORMAL; }
void fragment() {
	vec3 a = abs(normalize(bn)); vec2 uv = a.x > a.y && a.x > a.z ? bp.zy : a.y > a.z ? bp.xz : bp.xy;
	vec3 d = texture(detail, uv * 3.2).xyz; float g = d.x + d.y - 1.0;
	vec3 c = min(pow(lin(COLOR.rgb) * tint.rgb, vec3(.80)) * 1.35 + .010, vec3(.92)); c *= 1.0 + g * .22 * (1.0 - pr.w) * (1.0 - pr.z);
	ALBEDO = c; AO = COLOR.a; AO_LIGHT_AFFECT = .45;
	ROUGHNESS = clamp(pr.x + g * .10, .12, 1.0); METALLIC = pr.y; SPECULAR = .45;
	EMISSION = c * pr.z * pr.z * glow + vec3(1.0, .55, .3) * flash;
	BACKLIGHT = c * vec3(1.0, .5, .4) * pr.w * .35;
	EMISSION += (c + .006) * fill * COLOR.a * (.35 + .65 * clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0));
	float f = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	vec3 up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	EMISSION += rim_color * f * rim_power * COLOR.a * clamp(up.y * .5 + .55, 0.0, 1.0) * .30;
}
