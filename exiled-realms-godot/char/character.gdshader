shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
// Clothes, armour and creatures. COLOR.a holds baked soft shadow; CUSTOM0 = roughness, metal, glow, softness; CUSTOM1 = rest position + material layer.
// cloth: 0 linen, 1 wool, 2 leather, 3 steel, 4 mail, 5 fur, 6 bone, 7 bark. RG = surface tilt, B = light and dark, A = roughness.
uniform sampler2DArray cloth : repeat_enable, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 rim_color : source_color = vec3(1.0, .9, .78);
uniform float rim_power = .9;
uniform vec4 edge = vec4(0.0); // light round the outline, so that people and enemies stand out: colour, strength
uniform float flash = 0.0;
uniform float glow = 3.0;
global uniform float fill;
uniform vec4 talk = vec4(0.0, -1.0, 0.0, 0.0); // the Grave God's jaw: down, and how far
uniform float suited = 0.0; // pieces of armour: the tier of helm, chest, gloves, legs and boots, as a colour and a number
uniform vec4 suit[5];
uniform vec4 cut = vec4(1.4, .95, .33, 0.0); // neck, hips, top of the boots
uniform vec3 arm0 = vec3(.3, 1.1, 0.0); uniform vec3 arm1 = vec3(.4, .8, .1); // elbow, finger tips
uniform vec4 lips = vec4(0.0); // height, depth, height of the chin, half width
varying vec4 pr; varying vec3 bp; varying vec3 bn; varying flat float layer;
const float SIZE[8] = {3.6, 3.0, 2.2, 1.6, 5.5, 2.6, 1.5, 1.2};
const float DEEP[8] = {.42, .36, .55, .60, .95, .95, .80, .95};
vec3 lin(vec3 c) { return mix(pow((c + .055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(.04045))); }
vec3 bump(vec3 n, vec3 v, vec2 uv, vec2 t) { vec3 a = dFdx(v), b = dFdy(v); vec2 c = dFdx(uv), d = dFdy(uv); vec3 q = cross(b, n), r = cross(n, a); vec3 T = q * c.x + r * d.x, B = q * c.y + r * d.y; float m = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-12)); return normalize(n + (T * t.x + B * t.y) * m); }
void vertex() { pr = CUSTOM0; bp = CUSTOM1.xyz; bn = NORMAL; layer = CUSTOM1.w;
	if (talk.w > .001 && lips.w > 0.0) VERTEX += talk.xyz * talk.w * (1.0 - smoothstep(lips.x - .02, lips.x + .01, bp.y)) * smoothstep(lips.z - .08, lips.z, bp.y) * smoothstep(lips.y - .25, lips.y - .12, bp.z) * (1.0 - smoothstep(lips.w * .8, lips.w * 1.2, abs(bp.x)));
}
void fragment() {
	vec3 a = abs(normalize(bn)); vec2 uv = a.x > a.y && a.x > a.z ? bp.zy : a.y > a.z ? bp.xz : bp.xy; int L = int(layer + .5);
	vec4 d = texture(cloth, vec3(uv * SIZE[L], float(L))); vec4 e = texture(cloth, vec3(uv * SIZE[L] * .31 + .37, float(L)));
	float far = clamp(length(VERTEX) * .06, 0.0, 1.0); float hard = 1.0 - pr.z; float worn = smoothstep(.25, .8, e.b + (d.b - .5) * .6);
	vec3 c = (OUTPUT_IS_SRGB ? COLOR.rgb : lin(COLOR.rgb)) * tint.rgb + .002; c *= mix(1.0, 1.0 + (d.b - .5) * DEEP[L], hard); c *= 1.0 + (e.b - .5) * .25;
	// dirt creeps up from the ground
	c = mix(c, c * .45 + vec3(.012, .009, .006), smoothstep(.55, .0, bp.y) * .55 * hard * smoothstep(.3, .75, 1.0 - e.b + .2));
	NORMAL = bump(normalize(NORMAL), VERTEX, uv, (d.rg * 2.0 - 1.0) * (.35 + DEEP[L] * .6) * hard * (1.0 - far));
	vec3 rune = vec3(0.0);
	if (suited > .5) {
		vec3 q = vec3(abs(bp.x), bp.yz); vec3 u = arm1 - arm0; float k = clamp(dot(q - arm0, u) / dot(u, u), 0.0, 1.0); int s = bp.y > cut.x ? 0 : k > .18 && length(q - arm0 - u * k) < .095 ? 2 : bp.y < cut.z ? 4 : bp.y < cut.y ? 3 : 1;
		vec4 t = suit[s];
		if (t.w > .5) { float m = clamp(pr.y * 1.4, 0.0, 1.0) * hard; float l = dot(c, vec3(.3, .59, .11)); float w = (t.w - 1.0) / 5.0;
			c = mix(c, t.rgb * (l * 1.6 + .02), m * (.12 + .30 * w)); c = mix(c, c * (t.rgb * 1.0 + .12), (1.0 - m) * hard * (.04 + .16 * w));
			float a_ = atan(bp.x, bp.z); float g = abs(fract(bp.y * 9.0 + .22 * sin(a_ * 5.0)) - .5) * 2.0; float h = abs(fract(bp.y * 9.0 + .22 * sin(a_ * 5.0 + 2.1)) - .5) * 2.0;
			rune = t.rgb * (1.0 - smoothstep(.0, .055, min(g, h))) * m * max(0.0, w - .35) * 1.5 * (1.0 - far); }
	}
	ALBEDO = c; AO = COLOR.a; AO_LIGHT_AFFECT = .55;
	ROUGHNESS = mix(clamp(pr.x * (.55 + d.a * .6), .3, 1.0), mix(.62, .34, worn), pr.y * hard); METALLIC = pr.y * .85; SPECULAR = .3;
	EMISSION = rune + c * pr.z * pr.z * glow + vec3(1.0, .55, .3) * flash;
	float fr = clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0); EMISSION += (c + .004) * fill * COLOR.a * (.35 + .65 * fr); float f = pow(1.0 - fr, 3.0);
	vec3 up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	EMISSION += rim_color * f * rim_power * COLOR.a * clamp(up.y * .5 + .55, 0.0, 1.0) * mix(.05, .10, pr.y);
	EMISSION += (edge.rgb * (pow(1.0 - fr, 2.4) * .55 * clamp(up.y * .4 + .7, .3, 1.0)) + c * .30) * edge.a * (.35 + .65 * COLOR.a);
}
