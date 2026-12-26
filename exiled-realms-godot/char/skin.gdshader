shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
// Skin, eyes, brows and hair, one picture per person.
uniform sampler2D face : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float flash = 0.0;
global uniform float fill;
uniform vec4 talk = vec4(0.0, -1.0, 0.0, 0.0); // which way is down for the chin, and how far the mouth is open
uniform vec2 lips = vec2(0.0, .15); // height and depth of the line between the lips
varying vec4 pr; varying vec3 bp; varying float gape;
void vertex() {
	pr = CUSTOM0; bp = CUSTOM1.xyz; gape = 0.0;
	if (talk.w > .001) {
		float y = bp.y - lips.x, x = abs(bp.x);
		float mid = 1.0 - smoothstep(.016, .030, x); // between the corners of the mouth
		float near = step(abs(y), .028) * step(x, .042) * step(.05, bp.z), cut = UV.x > .8 ? .35 * near : step(.3985, UV.x) * (1.0 - smoothstep(.004, .012, y)), soft = 1.0 - smoothstep(-.035, .012, y);
		float w = mix(soft, cut, mid) * smoothstep(-.115, -.05, y) * smoothstep(lips.y - .16, lips.y - .05, bp.z) * (1.0 - .45 * smoothstep(.02, .06, x));
		w *= mix(1.0, 1.0 - pow(min(x / .030, 1.0), 2.0) * .8, mid);
		VERTEX += talk.xyz * w * talk.w; gape = UV.x > .8 ? near : 0.0; gape *= smoothstep(.0, .2, talk.w * 60.0);
	}
}
void fragment() {
	vec4 t = texture(face, UV); vec3 c = t.rgb; float skin = step(.9, pr.w);
	if (pr.w > .1 && skin < .5) { ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = .38; }
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL; float ao = COLOR.a;
	vec3 deep = c * vec3(1.0, .72, .62); c = mix(deep * .8, c, smoothstep(.3, .95, ao)); // shade goes warm, not grey
	float slit = talk.w > .001 ? max(gape, (1.0 - smoothstep(.0018, .0036, abs(UV.x - .3992))) * step(abs(UV.y - .5027), .02) * smoothstep(0.0, .004, talk.w)) : 0.0; c *= 1.0 - .94 * slit;
	ALBEDO = c * mix(vec3(1.0), vec3(1.02, .95, .92), skin); AO = ao; AO_LIGHT_AFFECT = .5; ROUGHNESS = pr.x; SPECULAR = mix(.35, .42, skin); METALLIC = 0.0;
	BACKLIGHT = c * vec3(.55, .16, .09) * skin * .5 + c * .15 * (1.0 - skin);
	float fr = clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0); EMISSION = c * fill * ao * (.45 + .55 * fr) + vec3(1.0, .55, .3) * flash;
}
