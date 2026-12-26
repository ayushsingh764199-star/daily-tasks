shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
// Skin, eyes, brows and hair, one picture per person.
uniform sampler2D face : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float flash = 0.0;
global uniform float fill;
varying vec4 pr; varying vec3 bp;
void vertex() { pr = CUSTOM0; bp = CUSTOM1.xyz; }
void fragment() {
	vec4 t = texture(face, UV); vec3 c = t.rgb; float skin = step(.9, pr.w);
	if (pr.w > .1 && skin < .5) { ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = .38; }
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL; float ao = COLOR.a;
	vec3 deep = c * vec3(1.0, .72, .62); c = mix(deep * .8, c, smoothstep(.3, .95, ao)); // shade goes warm, not grey
	ALBEDO = c * mix(vec3(1.0), vec3(1.02, .95, .92), skin); AO = ao; AO_LIGHT_AFFECT = .5; ROUGHNESS = pr.x; SPECULAR = mix(.35, .42, skin); METALLIC = 0.0;
	BACKLIGHT = c * vec3(.55, .16, .09) * skin * .5 + c * .15 * (1.0 - skin);
	float fr = clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0); EMISSION = c * fill * ao * (.45 + .55 * fr) + vec3(1.0, .55, .3) * flash;
}
