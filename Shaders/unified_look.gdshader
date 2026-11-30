shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float levels : hint_range(2.0, 16.0) = 6.0;
uniform float saturation : hint_range(0.0, 1.0) = 0.65;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	
	float luma = dot(col, vec3(0.229, 0.587, 0.114));
	col = mix(vec3(luma), col, saturation);
	
	col = floor(col * levels + 0.5) / levels;
	
	vec2 uv = SCREEN_UV - 0.5;
	float vig = 1.0 - dot(uv, uv) * vignette_strength * 2.0;
	
	COLOR = vec4(col * vig, 1.0);
}