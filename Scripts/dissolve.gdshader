shader_type canvas_item;

// Pixel dissolve used by Transition: 2x2 screen pixel blocks switch on in random order.
uniform float progress : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float n = fract(sin(dot(floor(FRAGCOORD.xy / 2.0), vec2(12.9898, 78.233))) * 43758.5453);
	COLOR = vec4(COLOR.rgb, COLOR.a * step(n, progress));
}
