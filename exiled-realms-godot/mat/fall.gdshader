shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// Falling water. UV.y counts metres downwards, UV.x metres across. Cut out, not blended, so that it stays cheap on a phone.
uniform vec3 tint : source_color = vec3(.62, .80, .84); uniform float speed = 3.4;
float hs(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hs(i), hs(i + vec2(1.0, 0.0)), f.x), mix(hs(i + vec2(0.0, 1.0)), hs(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { VERTEX += NORMAL * .10 * sin(TIME * 5.0 + UV.y * 1.7 + UV.x * 2.3); }
void fragment() {
	float t = TIME * speed; float a = vn(vec2(UV.x * 3.2, UV.y * .55 - t * .55)); float b = vn(vec2(UV.x * 9.0 + 4.0, UV.y * 1.1 - t * 1.15)); float c = vn(vec2(UV.x * 21.0, UV.y * 2.2 - t * 2.3)); float f = a * .45 + b * .35 + c * .20;
	float edge = COLOR.r; ALPHA = f + edge * .75 - .28; ALPHA_SCISSOR_THRESHOLD = .38;
	ALBEDO = mix(tint * .62, vec3(.95, .98, 1.0), smoothstep(.38, .72, f)); EMISSION = ALBEDO * .10; ROUGHNESS = .9; BACKLIGHT = vec3(.35);
}
