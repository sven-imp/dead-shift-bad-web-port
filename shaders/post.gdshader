// Lens vignette, film grain and, when badly hurt, drained colour and fringing.
shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float hurt : hint_range(0.0, 1.0) = 0.0;
uniform float blur_radius : hint_range(0.0, 16.0) = 6.0;

void fragment() {
	vec2 from_center = SCREEN_UV - 0.5;
	float r2 = dot(from_center, from_center);
	vec2 shift = from_center * r2 * (0.006 + hurt * 0.03);
	// Heavy blur: wide 5x5 tap kernel over the whole frame.
	vec2 px = SCREEN_PIXEL_SIZE * blur_radius;
	vec3 blurred = vec3(0.0);
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			blurred += texture(screen, SCREEN_UV + vec2(float(x), float(y)) * px).rgb;
		}
	}
	blurred /= 25.0;
	// Keep the lens fringing, but on the blurred image.
	vec3 col = blurred;
	col.r = mix(col.r, texture(screen, SCREEN_UV + shift).r, 0.15);
	col.b = mix(col.b, texture(screen, SCREEN_UV - shift).b, 0.15);
	col = mix(col, vec3(dot(col, vec3(0.299, 0.587, 0.114))), hurt * 0.75);
	col *= 1.0 - smoothstep(0.12, 0.62, r2) * 0.35;
	float grain = fract(sin(dot(FRAGCOORD.xy + fract(TIME) * 91.7, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	COLOR = vec4(col + grain * 0.028, 1.0);
}
