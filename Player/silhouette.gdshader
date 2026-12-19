shader_type canvas_item;

// Hero silhouette: whiteness grows with collected essences (black -> white),
// rim tints the outer edge with the current level colour, flash brightens on hit.
uniform float whiteness : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim_color : source_color = vec4(0.6, 0.5, 1.0, 1.0);
uniform float rim_amount : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float dark = step(lum, 0.42) * c.a;
	float w_curve = whiteness >= 0.99 ? 1.0 : pow(whiteness, 2.4) * 0.45;
	c.rgb = mix(c.rgb, vec3(0.97, 0.97, 1.0), w_curve * dark);

	vec2 px = TEXTURE_PIXEL_SIZE;
	float a_l = texture(TEXTURE, UV + vec2(-px.x, 0.0)).a;
	float a_r = texture(TEXTURE, UV + vec2(px.x, 0.0)).a;
	float a_u = texture(TEXTURE, UV + vec2(0.0, -px.y)).a;
	float a_d = texture(TEXTURE, UV + vec2(0.0, px.y)).a;
	float edge = (1.0 - min(min(a_l, a_r), min(a_u, a_d))) * c.a;
	c.rgb = mix(c.rgb, rim_color.rgb, edge * rim_amount);
	c.rgb = mix(c.rgb, vec3(1.0), flash * c.a);
	COLOR = c;
}
