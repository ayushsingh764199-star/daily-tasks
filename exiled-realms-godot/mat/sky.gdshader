shader_type sky;
uniform vec3 top : source_color = vec3(.2, .46, .75);
uniform vec3 mid : source_color = vec3(.65, .78, .9);
uniform vec3 low : source_color = vec3(1.0, .87, .7);
uniform vec3 sun_c : source_color = vec3(1.0, .83, .6);
uniform vec3 cloud : source_color = vec3(1.0);
uniform float clouds = .6; uniform float stars = 0.0; uniform float moon = 0.0; uniform float disc = 1.0;
uniform vec3 moon_dir = vec3(.02, .33, -.94);
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + 1.0), f.x), f.y); }
float F(vec2 p) { float s = 0.0, a = .5; for (int i = 0; i < 5; i++) { s += a * n(p); p = p * 2.03 + 7.1; a *= .5; } return s; }
void sky() {
	vec3 v = EYEDIR; float y = max(v.y, 0.0); vec3 k = mix(low, mid, smoothstep(0.0, .22, y)); k = mix(k, top, smoothstep(.15, .85, y));
	vec3 s = LIGHT0_ENABLED ? LIGHT0_DIRECTION : vec3(0.0, 1.0, 0.0); float q = max(dot(v, s), 0.0); k += sun_c * (pow(q, 6.0) * .16 + pow(q, 60.0) * .35) * disc; if (!AT_CUBEMAP_PASS) k += sun_c * smoothstep(.9991, .9996, q) * 7.0 * disc;
	if (stars > 0.0 && !AT_CUBEMAP_PASS) { vec2 g = v.xz / (abs(v.y) + .25) * 70.0; vec2 i = floor(g); float r = h(i); float e = length(fract(g) - .5 - .3 * (vec2(h(i + 3.0), h(i + 7.0)) - .5)); k += stars * step(.93, r) * smoothstep(.10, 0.0, e) * (.6 + .4 * sin(TIME * 2.0 + r * 90.0)) * smoothstep(.02, .3, v.y) * 1.6; }
	if (moon > 0.0) { vec3 m = normalize(moon_dir); float r = acos(clamp(dot(v, m), -1.0, 1.0)) / .085; vec3 a = normalize(cross(vec3(0, 1, 0), m)); vec2 u = vec2(dot(v, a), dot(v, cross(m, a))) * 26.0; float t = F(u * 1.3 + 3.0); vec3 c = vec3(1.0, 1.05, 1.13) * (.42 + 1.0 * smoothstep(.30, .62, t)) * max(0.0, 1.0 - .25 * r * r); k = mix(k, c * 1.5, smoothstep(1.0, .97, r) * moon); k += vec3(.55, .68, .92) * pow(max(0.0, 1.0 - r / 5.0), 3.0) * .5 * moon; }
	vec2 p = v.xz / (v.y + .14) * .9; vec2 dr = vec2(TIME * .006); float f = smoothstep(.62 - .32 * clouds, .98 - .2 * clouds, F(p + dr)) * smoothstep(0.0, .16, v.y);
	if (f > .001) { float f2 = smoothstep(.62 - .32 * clouds, 1.05 - .2 * clouds, F(p + dr + normalize(s.xz + .001) * .10)); float lit = clamp(1.05 - f2 * .95 + .35 * (f - f2), 0.0, 1.0); vec3 c = mix(cloud * .55, mix(cloud, sun_c, .45), lit) + sun_c * pow(q, 5.0) * .5 * (1.0 - f * .6) * disc; k = mix(k, c, f * .92); }
	COLOR = k;
}
