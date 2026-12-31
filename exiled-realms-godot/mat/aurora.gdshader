shader_type spatial;
// Curtains of light over the Frozen Sea. As long as one note is held, they hold still as well.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float bright = .4;
uniform float alive = 0.;
void fragment() {
	float t = TIME * mix(.02, .22, alive);
	float k = COLOR.r * 6.;
	float x = UV.x * 9. + k;
	float w = sin(x * 1.3 + t * 2.) * .5 + sin(x * 2.9 - t * 1.3 + k) * .3 + sin(x * 6.1 + t * 3.) * .2;
	float ray = .55 + .45 * sin(UV.x * 210. + w * 6. + t * 4.) * sin(UV.x * 77. - t * 3. + k);
	float v = UV.y;
	float low = smoothstep(0., .10 + .05 * w, v - .04 * w);
	float up = pow(1. - v, 1.7);
	float a = low * up * ray * smoothstep(-.35, .7, w) * smoothstep(0., .12, UV.x) * smoothstep(1., .88, UV.x);
	vec3 c = mix(vec3(.16, 1., .55), vec3(.30, .55, 1.), clamp(v * 1.5 + COLOR.r * .3, 0., 1.));
	c = mix(c, vec3(.85, .25, .75), smoothstep(.45, 1., v) * .7);
	ALBEDO = c * a * bright * .62;
}
