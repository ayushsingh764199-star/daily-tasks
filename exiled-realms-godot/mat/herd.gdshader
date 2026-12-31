shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
// Many animals from one light mesh. INSTANCE_CUSTOM.x: where it is in its step, .y: how fast it walks (0 = stands).
uniform float tall = 2.0;
float s(float v) { return pow(v, 2.2); }
void vertex() {
	float w = INSTANCE_CUSTOM.y; float p = TIME * 5.2 * w + INSTANCE_CUSTOM.x * 6.283; float leg = clamp(1.0 - VERTEX.y / (tall * .30), 0.0, 1.0);
	float side = sign(VERTEX.x) * sign(VERTEX.z + .02);
	VERTEX.z += sin(p + (side > 0.0 ? 0.0 : 3.1416)) * leg * .24 * tall * .5 * w; VERTEX.y += abs(sin(p)) * .03 * w;
	float neck = clamp((VERTEX.y - tall * .5) / (tall * .5), 0.0, 1.0); VERTEX.x += sin(TIME * .5 + INSTANCE_CUSTOM.x * 40.0) * neck * neck * .05 * tall; VERTEX.z += sin(p * 2.0) * neck * .04 * tall * w;
}
void fragment() { ALBEDO = pow(COLOR.rgb, vec3(1.45)); ROUGHNESS = .9; }
